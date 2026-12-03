#!/bin/zsh
# Build, install and capture a screenshot: Tools/shoot.sh <name> <lang> [launch args...]
SIM=${SIM:-3FDC4402-B00B-41BE-AEFD-D93D1EF6CB8E}
NAME=$1; LANG_CODE=$2; shift 2
APP=/tmp/bm/dd/Build/Products/Debug-iphonesimulator/Mycologia.app
xcrun simctl terminate $SIM de.wombat26.Mycologia >/dev/null 2>&1
xcrun simctl launch $SIM de.wombat26.Mycologia -AppleLanguages "($LANG_CODE)" -AppleLocale "${LANG_CODE}_DE" "$@" >/dev/null
sleep ${WAIT:-4}
xcrun simctl io $SIM screenshot /tmp/bm/$NAME.png >/dev/null 2>&1
sips -Z 900 /tmp/bm/$NAME.png >/dev/null
echo /tmp/bm/$NAME.png
