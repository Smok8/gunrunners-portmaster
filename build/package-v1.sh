#!/bin/bash
# Empaqueta gunrunners-v1.zip (layout PortMaster, cero symlinks).
set -e
cd "$(dirname "$0")/.."
rm -rf package
mkdir -p package/gunrunners/conf/saves package/gunrunners/licenses
cp work/Gunrunners.sh package/
cp README.md package/
cp work/cover.png work/screenshot.png package/
cp work/cover.png package/gunrunners/
cp work/gunrunners.aarch64 package/gunrunners/
llvm-strip-23 package/gunrunners/gunrunners.aarch64 2>/dev/null || true
chmod +x package/Gunrunners.sh package/gunrunners/gunrunners.aarch64
cp -r work/source/levels work/source/cutscenes work/source/fonts work/source/voices package/gunrunners/
cp work/source/LICENSE package/gunrunners/licenses/GPL-2.0.txt
cp work/patches/0001-portmaster-bundled-font.patch package/gunrunners/licenses/
cp work/deps-src/cairo-1.18.4/COPYING package/gunrunners/licenses/cairo-COPYING.txt 2>/dev/null || true
cp work/deps-src/pixman-0.44.2/COPYING package/gunrunners/licenses/pixman-COPYING.txt 2>/dev/null || true
cp work/deps-src/freetype-2.13.3/LICENSE.TXT package/gunrunners/licenses/freetype-LICENSE.txt 2>/dev/null || true
touch package/gunrunners/conf/saves/.keep
cat > package/gameinfo.xml <<'XML'
<?xml version="1.0" encoding="utf-8"?>
<gameList>
  <game>
    <path>./Gunrunners.sh</path>
    <name>Gunrunners</name>
    <desc>Gunrunners is a jump-n-shoot platformer like Duke Nukem II: 49 levels, six runners, vehicles and bosses, neon vector art. Complete game, letterboxed 640x360 on 4:3 screens, gamepad controls.</desc>
    <developer>snonux</developer>
    <publisher>snonux</publisher>
    <genre>Platformer</genre>
    <image>./gunrunners/cover.png</image>
  </game>
</gameList>
XML
cat > package/port.json <<'JSON'
{"attr": {"arch": ["aarch64"], "desc": "Gunrunners v1 (20-12-2026), game 0.11.7. Jump-n-shoot platformer like Duke Nukem II: 49 levels in 7 episodes, six runners plus editor, vehicles (tank, helicopter, hoverbike, submarine, spaceship, mech), bosses, bonus levels and secrets. Neon vector art baked with Cairo at startup, SDL2 renderer, synthesized music and sounds. Logical 1280x720 letterboxed to 640x360 on 4:3 screens. Gamepad: d-pad/left stick move, A jump/confirm, B fire/back, Y fire, X swap runner, right stick aim and fire, LB vehicle, LT next weapon, Select map, Start pause. English text. No cloud saves (built without libcurl), local saves in conf/saves. Licence GPL-2.0-or-later, complete free game included.", "genres": ["platformer", "shooter"], "image": {"covers": ["cover.png"], "screenshot": "screenshot.png", "thumbnail": null, "video": null}, "inst": "Ready to run.", "porter": ["Smok"], "reqs": [], "rtr": true, "runtime": null, "title": "Gunrunners"}, "items": ["Gunrunners.sh", "gunrunners"], "items_opt": null, "name": "gunrunners-v1.zip", "version": 4}
JSON
find package -type l | grep . && { echo "SYMLINKS!"; exit 1; } || true
rm -f gunrunners-v1.zip
cd package && zip -qr ../gunrunners-v1.zip Gunrunners.sh README.md cover.png screenshot.png gameinfo.xml port.json gunrunners
cd ..
unzip -t gunrunners-v1.zip | tail -2
sha256sum gunrunners-v1.zip; ls -lh gunrunners-v1.zip
