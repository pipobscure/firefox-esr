#!/bin/bash
# Give staged copies of the browser frontends Waves' identity, so they can be
# installed next to the stock Sailfish Browser: own D-Bus names, dconf keys,
# data, translations, profile and component directories.
#
#   rename-waves.sh <source dir>...
set -euo pipefail

wavesdir=/usr/lib64/waves
waves_icon=/usr/share/icons/hicolor/172x172/apps/waves.png

rules=(
    -e 's|org\.sailfishos\.browser|fyi.pip.waves|g'
    -e 's|org\.sailfishos/browser|fyi.pip/waves|g'
    -e 's|/apps/sailfish-browser|/apps/waves|g'
    -e 's|/usr/share/sailfish-browser|/usr/share/waves|g'
    -e 's|/usr/share/translations|/usr/share/waves/translations|g'
    -e "s|\\\$\\\$\\[QT_INSTALL_LIBS\\]/mozembedlite|$wavesdir/mozembedlite|g"
    -e "s|/usr/lib64/mozembedlite|$wavesdir/mozembedlite|g"
    -e 's|_MOZEMBED_CACHE_CLEAN_|_WAVES_CACHE_CLEAN_|g'
    # Web apps added to the app grid launch the Waves binary.
    -e 's|/usr/bin/sailfish-browser|/usr/bin/waves|g'
    -e 's|sailfish-browser-%2|waves-%2|g'
)

for dir in "$@"; do
    grep -rlI --exclude-dir=.git -e 'org\.sailfishos\.browser' \
        -e 'org\.sailfishos/browser' -e '/apps/sailfish-browser' \
        -e '/usr/share/sailfish-browser' -e '/usr/share/translations' \
        -e 'mozembedlite' -e '_MOZEMBED_CACHE_CLEAN_' \
        -e '/usr/bin/sailfish-browser' -e 'sailfish-browser-%2' "$dir" |
        xargs -r sed -i "${rules[@]}"
done

# The application and organisation names choose the profile, cache and
# config directories (~/.local/share/fyi.pip/waves, ...) and must match the
# Sailjail section of the desktop file.
for main in "$@"; do
    f=$main/apps/browser/main.cpp
    [ -f "$f" ] || continue
    sed -i -e 's|setApplicationName(QStringLiteral("browser"))|setApplicationName(QStringLiteral("waves"))|' \
           -e 's|setOrganizationName(QStringLiteral("org.sailfishos"))|setOrganizationName(QStringLiteral("fyi.pip"))|' "$f"
    grep -q '"waves"' "$f" && grep -q '"fyi.pip"' "$f" ||
        { echo "rename-waves: application name not found in $f" >&2; exit 1; }
    # The browser's QML and data directory is named after the binary.
    pro=$main/apps/browser/browser.pro
    sed -i 's|^DEPLOYMENT_PATH = /usr/share/\$\$TARGET$|DEPLOYMENT_PATH = /usr/share/waves|' "$pro"
    grep -q '^DEPLOYMENT_PATH = /usr/share/waves$' "$pro" ||
        { echo "rename-waves: DEPLOYMENT_PATH not found in $pro" >&2; exit 1; }
    # Load Waves' own WebView and engine QML modules.
    echo "DEFINES += BROWSER_QML_IMPORT_PATH=\\\"\\\\\\\"$wavesdir/qml\\\\\\\"\\\"" >> "$main/defaults.pri"
    # Waves' own name and icon: window title, covers, download notifications.
    echo "DEFINES += BROWSER_APP_NAME=\\\"\\\\\\\"Waves\\\\\\\"\\\"" >> "$main/defaults.pri"
    echo "DEFINES += BROWSER_APP_ICON=\\\"\\\\\\\"$waves_icon\\\\\\\"\\\"" >> "$main/defaults.pri"
done
