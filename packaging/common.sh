#!/usr/bin/env bash
# Shared by packaging/<os>/build_app_<os>.sh — sourced, never run on its own.
#
# Expects, from the caller's environment:
#   APP_VERSION   the release version, YYYY.M.N (e.g. 2026.9.1)
#   APP_DIR       the jar extracted by `java -Djarmode=tools -jar pholio-<version>.jar extract`:
#                 pholio-<version>.jar (thin, Main-Class + Class-Path in its manifest) next to lib/
#   OUT_DIR       where the finished installer and its .sha256 go
#   JAVA_HOME     a JDK 27 that bundles JavaFX, jmods included (actions/setup-java, zulu, jdk+fx)
#
# Produces build/input (the application jars jpackage copies into the app) and build/runtime (a jlink'ed
# Java runtime holding only the modules the application needs), then leaves jpackage to the OS script.
set -euo pipefail

: "${APP_VERSION:?APP_VERSION is required}"
: "${APP_DIR:?APP_DIR is required}"
: "${OUT_DIR:?OUT_DIR is required}"
: "${JAVA_HOME:?JAVA_HOME is required}"

PACKAGING_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_DIR="build"
INPUT_DIR="${BUILD_DIR}/input"
RUNTIME_DIR="${BUILD_DIR}/runtime"
MAIN_JAR="pholio-${APP_VERSION}.jar"
APP_NAME="Pholio"
APP_VENDOR="Imag-In"
APP_DESCRIPTION="High-volume desktop photo and media library manager"
APP_COPYRIGHT="Copyright © $(date +%Y) ${APP_VENDOR}"

# Git Bash on Windows: JAVA_HOME is a Windows path; turn it into one bash can execute from.
if command -v cygpath >/dev/null 2>&1; then
    JAVA_BIN="$(cygpath -u "${JAVA_HOME}")/bin"
else
    JAVA_BIN="${JAVA_HOME}/bin"
fi

# JVM options baked into the native launcher.
#   --enable-native-access   JavaFX, JNA, ONNX Runtime and the macOS process naming all call native code.
#   EnableDynamicAgentLoading FxThreadAgent self-attaches Byte Buddy at startup.
#   MaxRAMPercentage          Hard heap ceiling, fixed for the JVM's lifetime. The user picks the target below
#                             it in the settings (system.max-heap-percent, 25 % by default), applied live as
#                             ZGC's SoftMaxHeapSize by HeapTarget — keep that preference's max equal to this.
#                             Half the RAM at most: ONNX Runtime allocates outside the Java heap.
JAVA_OPTIONS=(
    "--enable-native-access=ALL-UNNAMED,javafx.graphics"
    "-XX:+EnableDynamicAgentLoading"
    "-XX:+UseZGC"
    "-XX:MaxRAMPercentage=50"
    "-Dspring.jmx.enabled=false"
)

# Where the JVM writes its crash file (hs_err), read back at the next start by CrashReportService
# (Imag-In/pholio-roadmap#207). Started from the Finder or a desktop menu, the working directory is / or the
# installation's, not writable: the file would land in the temporary folder under a name nothing looks for.
# HotSpot only expands %p (and %t) here, jpackage only $APPDIR…: the user's log folder cannot be named, Pholio
# copies the file there. Windows keeps the JVM's own fallback, %TEMP%, which Pholio searches too.
if ! command -v cygpath >/dev/null 2>&1; then
    JAVA_OPTIONS+=("-XX:ErrorFile=/tmp/pholio-hs_err_pid%p.log")
fi

log() { printf '\n[packaging] %s\n' "$*"; }

# ExifTool, which writes the metadata into the files (Imag-In/pholio-roadmap#459, #2). Its version and the SHA-256 of
# its two packages are pinned here: the ones exiftool.org publishes in https://exiftool.org/checksums.txt. To move to
# another version, change the three values together. Downloaded from SourceForge: exiftool.org keeps only the latest
# version, so a pinned one would vanish there at the next release.
EXIFTOOL_VERSION="13.68"
EXIFTOOL_UNIX_SHA256="5924f8d1c12f1ac2327eaa0fc59516506d3ae14fdaf5e691b025a0946c2453ef"    # Image-ExifTool-<version>.tar.gz
EXIFTOOL_WINDOWS_SHA256="5a8826d52ecbf52147ad97326b00b35e00168b83fa068931f11be3984295b7bf" # exiftool-<version>_64.zip
EXIFTOOL_DIR="exiftool"
# Where Pholio finds it (ExifToolInstallation): the launcher expands $APPDIR, the folder holding the input's files.
JAVA_OPTIONS+=('-Dpholio.exiftool.dir=$APPDIR/exiftool')

prepare_input() {
    log "Preparing jpackage input from ${APP_DIR}"
    rm -rf "${BUILD_DIR}"
    mkdir -p "${INPUT_DIR}" "${OUT_DIR}"
    cp "${APP_DIR}/${MAIN_JAR}" "${INPUT_DIR}/"
    cp -R "${APP_DIR}/lib" "${INPUT_DIR}/lib"
    # The OpenJFX jars were resolved for the machine that built the release (their natives are that OS's
    # only). The runtime below carries the right JavaFX for this OS as modules, which win over the class
    # path anyway — so these jars are dead weight at best. ikonli-javafx and the like are not OpenJFX and stay.
    find "${INPUT_DIR}/lib" -maxdepth 1 -name 'javafx-*.jar' -print -delete
}

# Puts ExifTool in ${INPUT_DIR}/exiftool, which jpackage copies into the application's folder ($APPDIR/exiftool).
# $1: unix (the Perl script and its lib/, run by the system's Perl: macOS, Linux) or windows (exiftool.exe with its
# own Perl, in exiftool_files/). A package whose SHA-256 is not the pinned one stops the build.
fetch_exiftool() {
    local flavour="$1" archive expected url work target="${INPUT_DIR}/${EXIFTOOL_DIR}" actual
    case "${flavour}" in
        unix)    archive="Image-ExifTool-${EXIFTOOL_VERSION}.tar.gz"; expected="${EXIFTOOL_UNIX_SHA256}" ;;
        windows) archive="exiftool-${EXIFTOOL_VERSION}_64.zip";       expected="${EXIFTOOL_WINDOWS_SHA256}" ;;
        *)       echo "fetch_exiftool: unix or windows, not ${flavour}" >&2; exit 1 ;;
    esac
    url="https://sourceforge.net/projects/exiftool/files/${archive}/download"
    work="$(pwd)/${BUILD_DIR}/exiftool-download"
    rm -rf "${work}" "${target}" && mkdir -p "${work}" "${target}"
    log "Downloading ExifTool ${EXIFTOOL_VERSION} (${archive})"
    curl --fail --silent --show-error --location --retry 3 --output "${work}/${archive}" "${url}"
    if command -v sha256sum >/dev/null 2>&1; then
        actual=$(sha256sum "${work}/${archive}" | cut -d' ' -f1)
    else
        actual=$(shasum -a 256 "${work}/${archive}" | cut -d' ' -f1)
    fi
    if [ "${actual}" != "${expected}" ]; then
        echo "ExifTool ${archive}: SHA-256 ${actual}, expected ${expected}" >&2
        exit 1
    fi
    if [ "${flavour}" = unix ]; then
        tar -xzf "${work}/${archive}" -C "${work}"
        local unpacked="${work}/Image-ExifTool-${EXIFTOOL_VERSION}"
        # The script, its modules and its licence (in README): not the tests, the HTML documentation nor the build files.
        cp "${unpacked}/exiftool" "${unpacked}/README" "${target}/"
        cp -R "${unpacked}/lib" "${target}/lib"
        chmod 755 "${target}/exiftool"
    else
        # The JDK's jar tool reads a zip: Git Bash has no unzip of its own everywhere.
        (cd "${work}" && "${JAVA_BIN}/jar" xf "${archive}")
        local unpacked="${work}/exiftool-${EXIFTOOL_VERSION}_64"
        # "(-k)" in its name would make it wait for a key once done: renamed, it runs as a command.
        cp "${unpacked}/exiftool(-k).exe" "${target}/exiftool.exe"
        cp -R "${unpacked}/exiftool_files" "${target}/exiftool_files"
        [ -f "${unpacked}/README.txt" ] && cp "${unpacked}/README.txt" "${target}/"
    fi
    rm -rf "${work}"
    log "ExifTool ${EXIFTOOL_VERSION} in ${target}: $(du -sh "${target}" | cut -f1)"
}

# Rebuilds in place the jar of lib/ named $1-*.jar, keeping under its directory $2 only the native libraries of
# $3 (a path relative to $2): the jars below ship those of every platform. Uses only the JDK's own jar tool: Git
# Bash on Windows has no zip.
keep_natives() {
    local name="$1" root="$2" keep="$3" jar work file
    jar=$(find "${INPUT_DIR}/lib" -maxdepth 1 -name "${name}-*.jar" | head -n 1)
    if [ -z "${jar}" ]; then
        log "No ${name} jar to strip"
        return 0
    fi
    jar="$(cd "$(dirname "${jar}")" && pwd)/$(basename "${jar}")"
    work="$(pwd)/${BUILD_DIR}/${name}"
    rm -rf "${work}" && mkdir -p "${work}"
    (cd "${work}" && "${JAVA_BIN}/jar" xf "${jar}")
    [ -d "${work}/${root}/${keep}" ] || { echo "${name} has no ${root}/${keep}" >&2; exit 1; }
    while IFS= read -r file; do
        case "${file}" in
            # Debugging symbols (macOS): 70 MB nothing loads.
            *.dSYM/*) rm -f "${file}" ;;
            "${work}/${root}/${keep}/"*) ;;
            *) rm -f "${file}" ;;
        esac
    done < <(find "${work}/${root}" -type f)
    find "${work}/${root}" -depth -type d -empty -delete
    mv "${work}/META-INF/MANIFEST.MF" "${BUILD_DIR}/${name}.MF"
    rm -f "${jar}"
    "${JAVA_BIN}/jar" --create --file "${jar}" --manifest "${BUILD_DIR}/${name}.MF" -C "${work}" .
    rm -rf "${work}" "${BUILD_DIR}/${name}.MF"
    log "${name} natives reduced to ${keep}: $(du -h "${jar}" | cut -f1)"
}

# ONNX Runtime ships one jar with the native libraries of every platform (~590 MB unpacked, win-x64 alone
# 351 MB). Keeps only $1 — linux-x64, win-x64, osx-aarch64 or osx-x64, the directory names under
# ai/onnxruntime/native/.
strip_onnxruntime_natives() {
    keep_natives onnxruntime ai/onnxruntime/native "$1"
}

# sqlite-jdbc (the Apple Photos import, Imag-In/pholio-roadmap#111) carries 20 native libraries of about 1 MB, for
# every OS and architecture it knows. Keeps only $1 — Linux/x86_64, Windows/x86_64, Mac/aarch64 or Mac/x86_64, the
# directories under org/sqlite/native/.
strip_sqlite_natives() {
    keep_natives sqlite-jdbc org/sqlite/native "$1"
}

# bytedeco's JavaCPP and FFmpeg (video playback, Imag-In/pholio-roadmap#296) put each system's natives in a jar of its
# own, classifier macosx-arm64, macosx-x86_64, windows-x86_64 or linux-x86_64, next to their classes' jar. Keeps $1's
# only: the others weigh 20 to 30 MB each.
keep_bytedeco_natives() {
    local keep="$1" jar kept=0
    for jar in "${INPUT_DIR}"/lib/javacpp-*.jar "${INPUT_DIR}"/lib/ffmpeg-*.jar; do
        [ -e "${jar}" ] || continue
        case "$(basename "${jar}" .jar)" in
            *-"${keep}") kept=$((kept + 1)) ;;
            *-macosx-arm64|*-macosx-x86_64|*-windows-x86_64|*-linux-x86_64)
                rm -f "${jar}"
                log "Dropped $(basename "${jar}")" ;;
        esac
    done
    if [ "${kept}" -eq 0 ] && ls "${INPUT_DIR}"/lib/ffmpeg-*.jar >/dev/null 2>&1; then
        echo "No bytedeco natives for ${keep}" >&2
        exit 1
    fi
}

# Pholio's own jar carries libjpeg-turbo for every system (Imag-In/pholio-roadmap#198), under native/windows-x64,
# native/linux-x64, native/macos-arm64 and native/macos-x64. Rebuilds it without the directories of native/ named $@:
# those of the other systems and architectures. A jar without one of them (a release made before) is left as it is
# for that one.
drop_main_jar_natives() {
    local jar work dir dropped=""
    jar="$(cd "${INPUT_DIR}" && pwd)/${MAIN_JAR}"
    work="$(pwd)/${BUILD_DIR}/main-jar"
    rm -rf "${work}" && mkdir -p "${work}"
    (cd "${work}" && "${JAVA_BIN}/jar" xf "${jar}")
    for dir in "$@"; do
        if [ -d "${work}/native/${dir}" ]; then
            rm -rf "${work}/native/${dir}"
            dropped="${dropped} ${dir}"
        fi
    done
    if [ -n "${dropped}" ]; then
        mv "${work}/META-INF/MANIFEST.MF" "${BUILD_DIR}/main-jar.MF"
        rm -f "${jar}"
        "${JAVA_BIN}/jar" --create --file "${jar}" --manifest "${BUILD_DIR}/main-jar.MF" -C "${work}" .
        rm -f "${BUILD_DIR}/main-jar.MF"
        log "${MAIN_JAR} without native/{${dropped# }}: $(du -h "${jar}" | cut -f1)"
    else
        log "${MAIN_JAR} has none of native/{$*}"
    fi
    rm -rf "${work}"
}

build_runtime() {
    log "Detecting required modules"
    local detected=""
    if detected=$("${JAVA_BIN}/jdeps" \
            --multi-release 27 \
            --ignore-missing-deps \
            --print-module-deps \
            --class-path "${INPUT_DIR}/lib/*" \
            "${INPUT_DIR}/${MAIN_JAR}" 2>/dev/null | tail -n 1); then
        log "jdeps found: ${detected}"
    else
        log "jdeps failed; relying on the explicit module list only"
        detected=""
    fi

    # Always added, whatever jdeps saw: modules reached only reflectively, through services or at
    # runtime by the libraries (Spring, H2, Byte Buddy, JNA), plus JavaFX itself, used from the class path.
    local explicit="java.base,java.desktop,java.logging,java.management,java.naming,java.net.http,java.sql,\
java.instrument,java.scripting,java.xml,jdk.attach,jdk.unsupported,jdk.zipfs,jdk.crypto.ec,jdk.localedata,\
jdk.management,jdk.httpserver,javafx.base,javafx.graphics,javafx.controls,javafx.fxml,javafx.swing"
    local modules="${explicit}"
    [ -n "${detected}" ] && modules="${detected},${explicit}"

    log "Creating runtime image"
    "${JAVA_BIN}/jlink" \
        --no-header-files \
        --no-man-pages \
        --strip-debug \
        --compress=zip-6 \
        --include-locales=en,fr \
        --add-modules "${modules}" \
        --output "${RUNTIME_DIR}"
}

# jpackage options every OS shares; the OS script adds its --type, icon and platform switches.
# JPACKAGE_IMAGE_ARGS holds only what describes the application image itself, for an OS script that builds
# the image first and the installer from it in a second run (macOS); JPACKAGE_ARGS is the one-run set.
common_jpackage_args() {
    local version="$1"
    JPACKAGE_IMAGE_ARGS=(
        --input "${INPUT_DIR}"
        --main-jar "${MAIN_JAR}"
        --runtime-image "${RUNTIME_DIR}"
        --name "${APP_NAME}"
        --app-version "${version}"
        --vendor "${APP_VENDOR}"
        --description "${APP_DESCRIPTION}"
        --copyright "${APP_COPYRIGHT}"
        # Pholio is headless by default and opens its window only with --ui. jpackage bakes these in as the
        # launcher's default arguments, used whenever it gets none — a double-click, the Dock, the Start menu.
        # Any argument given explicitly replaces them, so the installed launcher still runs commands
        # (`Pholio scan <dir>`). An argument, not a -D property: --ui is how the application reads the mode.
        --arguments "--ui"
    )
    local option
    for option in "${JAVA_OPTIONS[@]}"; do
        JPACKAGE_IMAGE_ARGS+=(--java-options "${option}")
    done
    JPACKAGE_ARGS=(
        "${JPACKAGE_IMAGE_ARGS[@]}"
        --dest "${BUILD_DIR}/installer"
    )
}

# JDK AOT cache (Imag-In/pholio-roadmap#216): classes loaded and linked, and method profiles, from one start of the
# application, read back by every later start. Shipped as $APPDIR/pholio.aot, trained on the files as the dmg or the
# deb holds them — the JDK refuses the cache once a jar's date differs, and jpackage gives the copies it packs the
# date of that copy; a user's copy from the dmg, and dpkg, keep them. Not on Windows: an MSI changes them (2 s steps,
# the build machine's local time).
#
# $1 the launcher, $2 its app directory ($APPDIR: the jars and the .cfg), then a command to run the launcher
# under (xvfb-run on Linux), if any. The desktop application starts without a display on an empty home with the
# network out of reach; once its window is built the recording is ended (jcmd: the JVM writes the cache only then or
# on a normal exit), and the launcher's .cfg is given the cache. A failed training warns and ships without it: Pholio
# starts as before, only slower.
train_aot_cache() {
    local launcher="$1" app_dir="$2"; shift 2
    local home="${BUILD_DIR}/aot-home" out="${BUILD_DIR}/aot-training.txt" cache="${app_dir}/pholio.aot"
    local cfg="${app_dir}/${APP_NAME}.cfg" log pid runner waited=0
    home="$(mkdir -p "${home}" && cd "${home}" && pwd)"
    log="${home}/data/logs/pholio.log"
    log "Training the JDK AOT cache"
    JAVA_TOOL_OPTIONS="-XX:AOTCacheOutput=${cache} -Dpholio.home=${home} -Dglass.platform=Headless -Dprism.order=sw \
-Dhttps.proxyHost=127.0.0.1 -Dhttps.proxyPort=9 -Dhttp.proxyHost=127.0.0.1 -Dhttp.proxyPort=9" \
        "$@" "${launcher}" >"${out}" 2>&1 &
    runner=$! # not pgrep: right after the fork the process does not show the launcher's name yet
    until grep -q "Splash screen shown" "${log}" 2>/dev/null; do
        if [ "${waited}" -ge 600 ] || ! kill -0 "${runner}" 2>/dev/null; then
            aot_training_failed "no window after $((waited / 2)) s" "${out}" "${log}"
            return 0
        fi
        sleep 0.5
        waited=$((waited + 1))
    done
    sleep 5 # the first screen after the window
    pid=$(pgrep -n -f "${launcher}")
    # Returns once the cache is assembled (a child JVM writes it).
    "${JAVA_BIN}/jcmd" "${pid}" AOT.end_recording || true
    pkill -f "${launcher}" || true
    wait "${runner}" 2>/dev/null || true # its files closed before the dmg is detached
    if [ ! -s "${cache}" ]; then
        aot_training_failed "no cache written" "${out}" "${log}"
        return 0
    fi
    # Its options go with the launcher's others ([JavaOptions], not the [ArgOptions] after it). Without a display
    # of its own the JVM would otherwise print why it skipped a cache that no longer matches.
    awk -v opts='java-options=-XX:AOTCache=$APPDIR/pholio.aot\njava-options=-Xlog:aot=off\njava-options=-Xlog:cds=off' '
        { lines[NR] = $0 } /^java-options=/ { last = NR }
        END { for (i = 1; i <= NR; i++) { print lines[i]; if (i == last) print opts } }' "${cfg}" > "${cfg}.new"
    mv "${cfg}.new" "${cfg}"
    rm -rf "${home}"
    log "JDK AOT cache: $(du -h "${cache}" | cut -f1)"
}

# $1 why, $2 and $3 the outputs to show; uses train_aot_cache's launcher and cache.
aot_training_failed() {
    echo "::warning::JDK AOT cache not trained ($1): Pholio ships without it"
    tail -n 20 "$2" "$3" 2>/dev/null || true
    pkill -f "${launcher}" || true
    rm -f "${cache}"
}

# Moves the one installer jpackage produced (matching $1) to OUT_DIR as $2, with its .sha256 next to it.
publish_installer() {
    local pattern="$1" target="$2" produced
    produced=$(find "${BUILD_DIR}/installer" -maxdepth 1 -name "${pattern}" | head -n 1)
    [ -n "${produced}" ] || { echo "No installer matching ${pattern} in ${BUILD_DIR}/installer" >&2; ls -la "${BUILD_DIR}/installer" >&2; exit 1; }
    mv "${produced}" "${OUT_DIR}/${target}"
    (cd "${OUT_DIR}" && if command -v sha256sum >/dev/null 2>&1; then sha256sum "${target}"; else shasum -a 256 "${target}"; fi > "${target}.sha256")
    log "Built ${OUT_DIR}/${target}"
}
