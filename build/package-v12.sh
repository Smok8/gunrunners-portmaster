#!/bin/bash
# Empaqueta Gunrunners v1.2 ES y EN + parches desde v1. Cero symlinks.
set -e
cd "$(dirname "$0")/.."

make_pkg() {  # $1=es|en
  local lang=$1; local dir=package-$lang
  rm -rf $dir; mkdir -p $dir/gunrunners/conf/saves $dir/gunrunners/licenses
  cp work/Gunrunners.sh $dir/; cp README.md $dir/
  cp work/cover.png work/screenshot.png $dir/; cp work/cover.png $dir/gunrunners/
  if [ "$lang" = es ]; then cp work/gunrunners-v12-es.aarch64 $dir/gunrunners/gunrunners.aarch64; else cp work/gunrunners-v12-en.aarch64 $dir/gunrunners/gunrunners.aarch64; fi
  llvm-strip-23 $dir/gunrunners/gunrunners.aarch64 2>/dev/null || true
  chmod +x $dir/Gunrunners.sh $dir/gunrunners/gunrunners.aarch64
  cp -r work/source/levels work/source/cutscenes work/source/fonts work/source/voices $dir/gunrunners/
  if [ "$lang" = es ]; then python3 work/traduccion/aplicar-datos.py $dir/gunrunners; fi
  cp work/source/LICENSE $dir/gunrunners/licenses/GPL-2.0.txt
  cp work/patches/0001-portmaster-bundled-font.patch $dir/gunrunners/licenses/
  cp work/patches/0002-traduccion-es.patch $dir/gunrunners/licenses/ 2>/dev/null || true
  cp work/patches/0004-rendimiento.patch $dir/gunrunners/licenses/ 2>/dev/null || true
  cp work/deps-src/cairo-1.18.4/COPYING $dir/gunrunners/licenses/cairo-COPYING.txt 2>/dev/null || true
  cp work/deps-src/pixman-0.44.2/COPYING $dir/gunrunners/licenses/pixman-COPYING.txt 2>/dev/null || true
  cp work/deps-src/freetype-2.13.3/LICENSE.TXT $dir/gunrunners/licenses/freetype-LICENSE.txt 2>/dev/null || true
  touch $dir/gunrunners/conf/saves/.keep
  python3 - "$lang" "$dir" <<'PY'
import json,sys
lang,dir=sys.argv[1],sys.argv[2]
es = lang=="es"
desc = ("Gunrunners v1.2 ES (20-12-2026), game 0.11.7, fully translated to Spanish "
 "(menus, HUD, briefings, tips, voice subtitles and hints; recorded voices stay English), "
 "plus sustained-performance fixes for 1 GB handhelds. v1/v1.1 confirmed on RG40XX H/Knulli. " if es else
 "Gunrunners v1.2 EN (20-12-2026), game 0.11.7, English edition with sustained-performance "
 "fixes for 1 GB handhelds. v1/v1.1 confirmed on RG40XX H/Knulli. ")
desc += ("Jump-n-shoot platformer like Duke Nukem II: 49 levels in 7 episodes, six runners "
 "plus editor, vehicles (tank, helicopter, hoverbike, submarine, spaceship, mech), bosses, "
 "bonus levels and secrets. Neon vector art baked with Cairo at startup, SDL2 renderer, "
 "synthesized music and sounds. Logical 1280x720 letterboxed to 640x360 on 4:3 screens. "
 "Gamepad: d-pad/left stick move, A jump/confirm, B fire/back, Y fire, X swap runner, "
 "right stick aim and fire, LB vehicle, LT next weapon, Select map, Start pause. "
 "No cloud saves (built without libcurl), local saves in conf/saves. "
 "Licence GPL-2.0-or-later, complete free game included.")
port={"version":4,"name":f"gunrunners-v1.2-{lang}.zip",
 "items":["Gunrunners.sh","gunrunners"],"items_opt":None,
 "attr":{"title":"Gunrunners","porter":["Smok"],"desc":desc,
  "inst":"Ready to run. Copy the zip to the PortMaster autoinstall folder.",
  "genres":["platformer","shooter"],
  "image":{"covers":["cover.png"],"screenshot":"screenshot.png","thumbnail":None,"video":None},
  "rtr":True,"exp":False,"runtime":None,"reqs":[],"arch":["aarch64"]}}
json.dump(port,open(f"{dir}/port.json","w"),indent=1,ensure_ascii=False)
gdesc = ("Gunrunners es un plataformas de saltar y disparar estilo Duke Nukem II: 49 niveles, "
 "seis runners, vehículos y jefes, arte vectorial neón. Juego completo en español, "
 "con bandas a 640x360 en pantallas 4:3, controles con mando." if es else
 "Gunrunners is a jump-n-shoot platformer like Duke Nukem II: 49 levels, six runners, "
 "vehicles and bosses, neon vector art. Complete game, letterboxed 640x360 on 4:3 screens, "
 "gamepad controls.")
open(f"{dir}/gameinfo.xml","w").write(f'''<?xml version="1.0" encoding="utf-8"?>
<gameList>
  <game>
    <path>./Gunrunners.sh</path>
    <name>Gunrunners</name>
    <desc>{gdesc}</desc>
    <releasedate>20261023T000000</releasedate>
    <developer>snonux</developer>
    <publisher>snonux</publisher>
    <genre>Platformer</genre>
    <players>1</players>
    <image>./gunrunners/cover.png</image>
  </game>
</gameList>
''')
PY
  find $dir -type l | grep . && { echo "SYMLINKS $lang"; exit 1; } || true
  rm -f gunrunners-v1.2-$lang.zip
  (cd $dir && zip -qr ../gunrunners-v1.2-$lang.zip Gunrunners.sh README.md cover.png screenshot.png gameinfo.xml port.json gunrunners)
  unzip -t gunrunners-v1.2-$lang.zip | tail -1
}
make_pkg es
make_pkg en

# Parche v1.1 -> v1.2 ES: binario + datos traducidos + metadatos (encima de ports/)
rm -rf patch-es; mkdir -p patch-es/gunrunners
cp package-es/Gunrunners.sh package-es/README.md package-es/gameinfo.xml package-es/port.json patch-es/
cp package-es/gunrunners/gunrunners.aarch64 patch-es/gunrunners/
cp -r package-es/gunrunners/levels package-es/gunrunners/cutscenes patch-es/gunrunners/
mkdir -p patch-es/gunrunners/voices; cp package-es/gunrunners/voices/lines.txt patch-es/gunrunners/voices/
mkdir -p patch-es/gunrunners/licenses; cp package-es/gunrunners/licenses/0002-traduccion-es.patch patch-es/gunrunners/licenses/ 2>/dev/null || true
chmod +x patch-es/Gunrunners.sh patch-es/gunrunners/gunrunners.aarch64
rm -f gunrunners-v1.1-a-v1.2-es-parche.zip
(cd patch-es && zip -qr ../gunrunners-v1.1-a-v1.2-es-parche.zip Gunrunners.sh README.md gameinfo.xml port.json gunrunners)
# Parche v1.1 -> v1.2 EN (rollback de idioma incluido)
rm -rf patch-en; mkdir -p patch-en/gunrunners
cp package-en/Gunrunners.sh package-en/README.md package-en/gameinfo.xml package-en/port.json patch-en/
cp package-en/gunrunners/gunrunners.aarch64 patch-en/gunrunners/
cp -r package-en/gunrunners/levels package-en/gunrunners/cutscenes patch-en/gunrunners/
mkdir -p patch-en/gunrunners/voices; cp package-en/gunrunners/voices/lines.txt patch-en/gunrunners/voices/
chmod +x patch-en/Gunrunners.sh patch-en/gunrunners/gunrunners.aarch64
rm -f gunrunners-v1.1-a-v1.2-en-parche.zip
(cd patch-en && zip -qr ../gunrunners-v1.1-a-v1.2-en-parche.zip Gunrunners.sh README.md gameinfo.xml port.json gunrunners)
sha256sum gunrunners-v1.2-es.zip gunrunners-v1.2-en.zip gunrunners-v1.1-a-v1.2-es-parche.zip gunrunners-v1.1-a-v1.2-en-parche.zip
ls -lh gunrunners-v1.2-*.zip gunrunners-v1-a-*.zip
