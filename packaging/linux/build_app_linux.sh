#!/usr/bin/env bash
# Linux .deb (x64) — see ../common.sh for the inputs. Needs dpkg-deb and fakeroot, both on ubuntu runners.
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../common.sh"

prepare_input
fetch_exiftool unix
strip_onnxruntime_natives linux-x64
strip_sqlite_natives Linux/x86_64
keep_bytedeco_natives linux-x86_64
drop_main_jar_natives windows-x64 macos-arm64 macos-x64
build_runtime
common_jpackage_args "${APP_VERSION}"

log "Running jpackage (deb)"
# fonts-noto-cjk: JavaFX bundles no Chinese or Japanese font and a Linux desktop may have none (Imag-In/pholio-roadmap#235).
# perl: runs the ExifTool the deb carries (Imag-In/pholio-roadmap#459).
"${JAVA_BIN}/jpackage" "${JPACKAGE_ARGS[@]}" \
    --type deb \
    --icon "${PACKAGING_DIR}/linux/pholio.png" \
    --linux-package-name pholio \
    --linux-shortcut \
    --linux-menu-group "Graphics" \
    --linux-app-category graphics \
    --linux-package-deps fonts-noto-cjk,perl

# The JDK AOT cache, trained on the files as the deb holds them: jpackage copied the image into it, and those copies'
# dates are the ones dpkg installs and the JDK checks. Unpacked (dates kept), trained, packed again.
DEB=$(find "${BUILD_DIR}/installer" -maxdepth 1 -name "*.deb" | head -n 1)
DEB_ROOT="${BUILD_DIR}/aot-deb"
dpkg-deb -R "${DEB}" "${DEB_ROOT}"
APP_ROOT=$(dirname "$(dirname "$(find "${DEB_ROOT}" -path "*/bin/${APP_NAME}" -type f | head -n 1)")")
# Imag-In/pholio-roadmap#630: Pholio among the applications of "Open With" for folders, photos and videos, never their default
# one (no mimeapps.list); %f hands the path to the launcher as its only argument (LaunchOptions.openedPath).
DESKTOP_FILE=$(find "${DEB_ROOT}" -name "*.desktop" -type f | head -n 1)
sed -i -E '/^Exec=/{s/ %[fFuU]$//; s/$/ %f/}' "${DESKTOP_FILE}"
grep -q '^MimeType=' "${DESKTOP_FILE}" || echo 'MimeType=inode/directory;image/jpeg;image/png;image/gif;image/bmp;image/webp;image/avif;image/heic;image/heif;image/tiff;image/x-adobe-dng;image/x-canon-cr2;image/x-canon-cr3;image/x-nikon-nef;image/x-sony-arw;image/x-fuji-raf;image/x-olympus-orf;image/x-panasonic-rw2;video/mp4;video/quicktime;video/x-msvideo;video/x-matroska;video/webm;video/3gpp;video/mp2t;' >> "${DESKTOP_FILE}"
# AWT wants a display even when JavaFX has none (xvfb, installed by package.yml).
train_aot_cache "${APP_ROOT}/bin/${APP_NAME}" "${APP_ROOT}/lib/app" xvfb-run -a
(cd "${DEB_ROOT}" && find . -path ./DEBIAN -prune -o -type f -printf '%P\0' | xargs -0 md5sum > DEBIAN/md5sums)
sed -i "s/^Installed-Size: .*/Installed-Size: $(du -sk --exclude=DEBIAN "${DEB_ROOT}" | cut -f1)/" "${DEB_ROOT}/DEBIAN/control"
rm -f "${DEB}"
fakeroot dpkg-deb --build "${DEB_ROOT}" "${DEB}"

publish_installer "*.deb" "pholio-${APP_VERSION}-linux-amd64.deb"
