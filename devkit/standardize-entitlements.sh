#!/bin/sh

cd "$(dirname "$0")"/.. || exit

plutil -convert xml1 JiboTouchVizCC/Resources/Info.plist
plutil -convert xml1 JiboTouchVizPrefs/Resources/Info.plist
