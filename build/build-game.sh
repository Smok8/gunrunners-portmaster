#!/bin/bash
# Gunrunners v0.11.7 -> PortMaster aarch64 + host x86_64 test build.
# No CMake: source list parsed from upstream CMakeLists.txt.
# Defines: GR_NO_CURL (cloud S3 off, no libcurl), GR_BUNDLED_FONT
# (Cairo/FreeType TTF, no fontconfig), GR_PORTMASTER (font load patch),
# GR_DATA_DIR="." (launcher passes --data-dir anyway).
# Static cairo/pixman/freetype from build-deps.sh; SDL2 dynamic from CFW
# (aarch64: empty SONAME stub + lld, proper dynsym/PLT; host: stub too,
# only used headless with SDL dummy drivers via a real SDL if present).
set -e
cd "$(dirname "$0")"
SRC=${GR_SRC:-source}
python3 - <<'PY' > sources.txt
import re
import os; cmake=open(os.environ.get('GR_SRC','source')+'/CMakeLists.txt').read()
lib=cmake.split('add_library(gunrunners_core STATIC')[1].split(')')[0]
srcs=re.findall(r'src/[\w/]+\.(?:cpp|c)',lib)
srcs+=['src/main.cpp','src/frontend/touch_controls.cpp']
print('\n'.join(srcs))
PY
echo "$(wc -l < sources.txt) sources"

build_aarch64() {
  local obj=${GR_OBJ:-obj-aarch64}; mkdir -p $obj stubs
  local CXX=$PWD/cross-bin/aarch64-cxx CC=$PWD/cross-bin/aarch64-cc
  local SDLINC=$HOME/workspace/portmaster-witchblast/work/sdl-prefix/include/SDL2
  compile_one() {
    local f=$1; local o=$obj/${f//\//_}; o=${o//./_}.o
    [ -f "$o" ] && [ "$o" -nt "$SRC/$f" ] && return
    local extra=()
    [[ $f == *.c ]] && extra=(-DSTB_VORBIS_NO_PUSHDATA_API -w)
    $CXX -std=c++17 -O2 -w -fPIC \
      -I$SRC/src -isystem $SDLINC -isystem ${SDLINC%/SDL2} -isystem deps-aarch64/include/cairo \
      -isystem deps-aarch64/include/freetype2 -isystem deps-aarch64/include/pixman-1 \
      -DGR_NO_CURL -DGR_BUNDLED_FONT -DGR_PORTMASTER -DGR_DATA_DIR='"."' \
      -D_REENTRANT -DSDL_DISABLE_IMMINTRIN_H "${extra[@]}" -c "$SRC/$f" -o "$o"
  }
  export SRC obj CXX SDLINC
  export -f compile_one
  xargs -a sources.txt -P 4 -n 1 bash -c 'compile_one "$0"'
  # __frexpl alias (static libstdc++ jammy references internal glibc alias)
  # compat-symbols.c propio: __frexpl + hypot/hypotf (GLIBC<=2.34)
  $CC -O2 -w -c compat-symbols.c -o $obj/compat-symbols.o
  $CC -shared -nostdlib -Wl,-soname,libSDL2-2.0.so.0 -o stubs/libSDL2-2.0.so.0 -x c /dev/null
  $CXX -o ${GR_OUT:-gunrunners.aarch64} $obj/*.o \
    -L stubs -Wl,--unresolved-symbols=ignore-in-object-files \
    -static-libstdc++ -static-libgcc \
    deps-aarch64/lib/libcairo.a deps-aarch64/lib/libpixman-1.a deps-aarch64/lib/libfreetype.a \
    -l:libSDL2-2.0.so.0 -Wl,--no-as-needed -lm -lpthread -ldl -Wl,-z,now
  python3 $HOME/workspace/portmaster-witchblast/work/nop-pac-bti.py ${GR_OUT:-gunrunners.aarch64} || true
  echo "built ${GR_OUT:-gunrunners.aarch64}"
}

build_host() {
  local obj=${GR_OBJ_HOST:-obj-host}; mkdir -p $obj
  # SDL2 headers from sdl-prefix (arch-independent); link real SDL2 if the
  # host has it, else stub (headless test then needs the stub replaced).
  local SDLINC=$HOME/workspace/portmaster-witchblast/work/sdl-prefix/include/SDL2
  compile_one_host() {
    local f=$1; local o=$obj/${f//\//_}; o=${o//./_}.o
    [ -f "$o" ] && [ "$o" -nt "$SRC/$f" ] && return
    local extra=()
    [[ $f == *.c ]] && extra=(-DSTB_VORBIS_NO_PUSHDATA_API -w)
    clang --driver-mode=g++ -std=c++17 -O2 -w \
      -I$SRC/src -isystem $SDLINC -isystem ${SDLINC%/SDL2} -isystem deps-host/include/cairo \
      -isystem deps-host/include/freetype2 -isystem deps-host/include/pixman-1 \
      -DGR_NO_CURL -DGR_BUNDLED_FONT -DGR_PORTMASTER -DGR_DATA_DIR='"."' \
      -D_REENTRANT "${extra[@]}" -c "$SRC/$f" -o "$o"
  }
  export SRC obj SDLINC; export -f compile_one_host
  xargs -a sources.txt -P 4 -n 1 bash -c 'compile_one_host "$0"'
  clang --driver-mode=g++ -o ${GR_OUT_HOST:-gunrunners.host} $obj/*.o \
    -L deps-host/lib -Wl,-rpath,$PWD/deps-host/lib -lcairo -lpixman-1 -lfreetype \
    -lSDL2 -lm -lpthread -ldl
  echo "built gunrunners.host"
}

case "${1:-all}" in
  aarch64) build_aarch64;;
  host) build_host;;
  all) build_aarch64; build_host;;
esac
