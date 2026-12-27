#!/usr/bin/env bash
# macOS .dmg for the architecture of the machine it runs on (arm64 or x64) — see ../common.sh for the inputs.
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../common.sh"

case "$(uname -m)" in
    arm64)  ARCH="arm64"; ORT_NATIVE="osx-aarch64"; SQLITE_NATIVE="Mac/aarch64"; OTHER_ARCH="macos-x64";   BYTEDECO_NATIVE="macosx-arm64" ;;
    x86_64) ARCH="x64";   ORT_NATIVE="osx-x64";     SQLITE_NATIVE="Mac/x86_64"; OTHER_ARCH="macos-arm64"; BYTEDECO_NATIVE="macosx-x86_64" ;;
    *)      echo "Unsupported macOS architecture: $(uname -m)" >&2; exit 1 ;;
esac

prepare_input
fetch_exiftool unix
strip_onnxruntime_natives "${ORT_NATIVE}"
strip_sqlite_natives "${SQLITE_NATIVE}"
keep_bytedeco_natives "${BYTEDECO_NATIVE}"
drop_main_jar_natives windows-x64 linux-x64 "${OTHER_ARCH}"
build_runtime
common_jpackage_args "${APP_VERSION}"

# Two jpackage runs instead of one, so the launcher can be patched between them. jpackage's macOS launcher
# (like the JDK's own `java`) declares the macOS 13 SDK in its LC_BUILD_VERSION, and macOS 26 runs any
# process whose main executable predates its SDK in compatibility mode: the window keeps the old, smaller
# traffic lights and corner radius, whatever toolbar style JavaFX asks for. Declaring SDK 26 opts the
# window into the current look (traffic lights the size of Finder's). The minimum OS is left untouched.
IMAGE_DIR="${BUILD_DIR}/app-image"
APP_BUNDLE="${IMAGE_DIR}/${APP_NAME}.app"
LAUNCHER="${APP_BUNDLE}/Contents/MacOS/${APP_NAME}"
MACOS_SDK="26.0"

log "Running jpackage (app-image, ${ARCH})"
"${JAVA_BIN}/jpackage" "${JPACKAGE_IMAGE_ARGS[@]}" \
    --type app-image \
    --dest "${IMAGE_DIR}" \
    --icon "${PACKAGING_DIR}/mac/pholio.icns" \
    --mac-package-name "${APP_NAME}" \
    --mac-package-identifier "org.icroco.pholio"

min_os=$(otool -l "${LAUNCHER}" | awk '/LC_BUILD_VERSION/ { found = 1 } found && $1 == "minos" { print $2; exit }')
log "Declaring macOS SDK ${MACOS_SDK} in the launcher (minimum macOS ${min_os})"
xcrun vtool -set-build-version macos "${min_os}" "${MACOS_SDK}" -replace -output "${LAUNCHER}.patched" "${LAUNCHER}"
mv "${LAUNCHER}.patched" "${LAUNCHER}"
# macOS asks the user before an application hears the microphone — the chat's dictation (Imag-In/pholio-roadmap#381) —
# and refuses it, or kills the application, when its Info.plist gives no reason to show. Before the signature: it
# covers the Info.plist.
plutil -replace NSMicrophoneUsageDescription \
    -string "Pholio listens only while you dictate a prompt to its chat. What you say is turned into text on this computer and never sent." \
    "${APP_BUNDLE}/Contents/Info.plist"
# Sending photos to Apple Photos (Imag-In/pholio-roadmap#83) drives the Photos application through AppleScript: macOS
# asks the user first, and shows this reason.
plutil -replace NSAppleEventsUsageDescription \
    -string "Pholio drives Photos only to add the photos you send to it, into the album you choose." \
    "${APP_BUNDLE}/Contents/Info.plist"
# Imag-In/pholio-roadmap#630: Pholio among the applications of "Open With" for folders, photos and videos, and a folder dropped
# on its Dock icon — at rank Alternate, never their default application. The Finder sends the path to the running
# Pholio as an Apple Event (PholioFxApplication: Desktop.setOpenFileHandler).
plutil -replace CFBundleDocumentTypes -json '[
  {"CFBundleTypeName": "Folder", "CFBundleTypeRole": "Viewer", "LSHandlerRank": "Alternate",
   "LSItemContentTypes": ["public.folder"]},
  {"CFBundleTypeName": "Image", "CFBundleTypeRole": "Viewer", "LSHandlerRank": "Alternate",
   "LSItemContentTypes": ["public.image"]},
  {"CFBundleTypeName": "Video", "CFBundleTypeRole": "Viewer", "LSHandlerRank": "Alternate",
   "LSItemContentTypes": ["public.movie"]}
]' "${APP_BUNDLE}/Contents/Info.plist"
# The Finder has no "Open With" for a folder: the Services menu gets « Open in Pholio » for folders, photos and videos,
# sent to Pholio as the message openPaths (MacServicesProvider). NSRequiredContext, even empty, turns the service on by default
# instead of leaving it unchecked in the keyboard settings. Its name follows the system's language, English or French.
plutil -replace NSServices -json '[
  {"NSMenuItem": {"default": "Open in Pholio"}, "NSMessage": "openPaths", "NSPortName": "Pholio",
   "NSRequiredContext": {}, "NSSendFileTypes": ["public.folder", "public.image", "public.movie"]}
]' "${APP_BUNDLE}/Contents/Info.plist"
for lang in en fr; do
    mkdir -p "${APP_BUNDLE}/Contents/Resources/${lang}.lproj"
done
printf '"Open in Pholio" = "Open in Pholio";\n' > "${APP_BUNDLE}/Contents/Resources/en.lproj/ServicesMenu.strings"
printf '"Open in Pholio" = "Ouvrir dans Pholio";\n' > "${APP_BUNDLE}/Contents/Resources/fr.lproj/ServicesMenu.strings"
# vtool invalidates the launcher's signature, and an arm64 executable without a valid one is killed on launch.
codesign --force --sign - "${APP_BUNDLE}"

# The window of the mounted image (Imag-In/pholio-roadmap#298): background, volume icon and layout, from
# resources/ (Pholio-background.tiff, Pholio-volume.icns, Pholio-dmg-setup.scpt — see the script's header).
log "Running jpackage (dmg, ${ARCH})"
"${JAVA_BIN}/jpackage" \
    --type dmg \
    --app-image "${APP_BUNDLE}" \
    --dest "${BUILD_DIR}/installer" \
    --name "${APP_NAME}" \
    --app-version "${APP_VERSION}" \
    --vendor "${APP_VENDOR}" \
    --resource-dir "${PACKAGING_DIR}/mac/resources"

# The JDK AOT cache, trained on the application as the dmg holds it: jpackage copied the image into it, and those
# copies' dates are the ones the user's copy keeps and the JDK checks. The dmg is opened writable, the cache and the
# .cfg it changes go into the bundle, which is signed again, then it is compressed back.
DMG=$(find "${BUILD_DIR}/installer" -maxdepth 1 -name "*.dmg" | head -n 1)
DMG_RW="${BUILD_DIR}/aot-rw.dmg"
DMG_MOUNT="$(pwd)/${BUILD_DIR}/aot-mount"
hdiutil convert -quiet "${DMG}" -format UDRW -o "${DMG_RW}"
hdiutil resize -quiet -size "$(( $(du -sm "${DMG_RW}" | cut -f1) + 600 ))m" "${DMG_RW}"
mkdir -p "${DMG_MOUNT}"
hdiutil attach -nobrowse -quiet -mountpoint "${DMG_MOUNT}" "${DMG_RW}"
train_aot_cache "${DMG_MOUNT}/${APP_NAME}.app/Contents/MacOS/${APP_NAME}" "${DMG_MOUNT}/${APP_NAME}.app/Contents/app"
codesign --force --sign - "${DMG_MOUNT}/${APP_NAME}.app"
rm -rf "${DMG_MOUNT}/.fseventsd" # written by macOS while the image was mounted writable
# Spotlight or the JVM just ended may still hold the volume for a moment ("Resource busy").
for attempt in 1 2 3 4 5; do
    hdiutil detach -quiet "${DMG_MOUNT}" && break
    [ "${attempt}" -lt 5 ] || hdiutil detach -force -quiet "${DMG_MOUNT}"
    sleep 3
done
rm -f "${DMG}"
hdiutil convert -quiet "${DMG_RW}" -format UDZO -imagekey zlib-level=9 -o "${DMG}"
rm -f "${DMG_RW}"

# jpackage ignores a failure of the layout script, and the image then opens as a bare folder with no link to
# Applications: refuse it.
DMG_CHECK="${BUILD_DIR}/dmg-check"
mkdir -p "${DMG_CHECK}"
hdiutil attach -nobrowse -readonly -quiet -mountpoint "${DMG_CHECK}" "${BUILD_DIR}"/installer/*.dmg
dmg_laid_out=true
[[ -f "${DMG_CHECK}/.DS_Store" && -L "${DMG_CHECK}/Applications" ]] || dmg_laid_out=false
hdiutil detach -quiet "${DMG_CHECK}"
if [[ "${dmg_laid_out}" != true ]]; then
    echo "The dmg has no Finder layout (Pholio-dmg-setup.scpt failed)" >&2
    exit 1
fi

publish_installer "*.dmg" "pholio-${APP_VERSION}-macos-${ARCH}.dmg"
