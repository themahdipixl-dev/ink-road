#!/bin/sh
# Downloads Vazirmatn Regular (SIL OFL) and its license into fonts/. Run once from the project
# root, then commit fonts/. Without the file the game uses a system font (see Loc.font).
set -e
VERSION=v33.003
BASE=https://raw.githubusercontent.com/rastikerdar/vazirmatn/$VERSION
mkdir -p fonts
curl -fL -o fonts/Vazirmatn-Regular.ttf "https://github.com/rastikerdar/vazirmatn/raw/$VERSION/fonts/ttf/Vazirmatn-Regular.ttf"
curl -fL -o fonts/OFL-Vazirmatn.txt "$BASE/OFL.txt"
echo "Done: fonts/Vazirmatn-Regular.ttf"
