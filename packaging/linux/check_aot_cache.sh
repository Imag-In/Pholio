#!/usr/bin/env bash
# Installs the deb as a user would, starts Pholio from it once without a display, and tells how many of the classes
# it loaded came from the JDK AOT cache trained at packaging (Imag-In/pholio-roadmap#216). Below 90 %, the cache
# was refused (a jar's date changed between the training and the install, say): a warning, the deb still ships.
# $1 the deb. Needs sudo and xvfb-run (a GitHub runner).
set -uo pipefail
deb="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
work="$(mktemp -d)"
classes="${work}/classes.txt"
log="${work}/data/logs/pholio.log"
launcher=/opt/pholio/bin/Pholio

# A runner has no menu folder, which a desktop always has: without one the deb's menu entry fails to install.
sudo mkdir -p /usr/share/applications /usr/share/desktop-directories
# A failed configure step (its menu entry, say) leaves the files unpacked: enough to start Pholio from them.
if ! sudo apt-get install -y -q "${deb}" >"${work}/install.txt" 2>&1; then
    echo "::warning::AOT cache check: the deb's install reported an error"
    tail -n 15 "${work}/install.txt"
fi
[ -x "${launcher}" ] || { echo "::warning::AOT cache check: the deb did not install"; exit 0; }
JAVA_TOOL_OPTIONS="-Dpholio.home=${work} -Dglass.platform=Headless -Dprism.order=sw -Xlog:class+load:file=${classes} \
-Dhttps.proxyHost=127.0.0.1 -Dhttps.proxyPort=9 -Dhttp.proxyHost=127.0.0.1 -Dhttp.proxyPort=9" \
    xvfb-run -a "${launcher}" >"${work}/out.txt" 2>&1 &
runner=$!
for _ in $(seq 600); do
    grep -q "Splash screen shown" "${log}" 2>/dev/null && break
    kill -0 "${runner}" 2>/dev/null || break
    sleep 0.5
done
sleep 3
pkill -f "${launcher}" || true
wait "${runner}" 2>/dev/null || true

total=$(grep -c . "${classes}" 2>/dev/null); total=${total:-0}
shared=$(grep -c "shared objects file" "${classes}" 2>/dev/null); shared=${shared:-0}
echo "[packaging] Installed deb: ${shared} of ${total} classes loaded from the JDK AOT cache"
if ! grep -q "Splash screen shown" "${log}" 2>/dev/null; then
    echo "::warning::AOT cache check: Pholio installed from the deb showed no window"
    tail -n 20 "${work}/out.txt" "${log}" 2>/dev/null
elif [ "${total}" -eq 0 ] || [ $((shared * 100 / total)) -lt 90 ]; then
    echo "::warning::AOT cache check: only ${shared} of ${total} classes from the cache, Pholio from the deb starts without it"
fi
rm -rf "${work}"
exit 0
