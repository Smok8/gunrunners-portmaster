#!/bin/bash
# Static freetype/pixman/cairo (recipe from upstream android/build-deps.sh,
# minus curl/mbedtls) for aarch64 jammy sysroot and for x86_64 host test.
set -e
cd "$(dirname "$0")"
export PATH="$PWD/pylibs/bin:$PATH"
export PYTHONPATH="$PWD/pylibs"
CROSSBIN=$PWD/cross-bin
cat > cross-aarch64.txt <<EOF
[binaries]
c = '$CROSSBIN/aarch64-cc'
cpp = '$CROSSBIN/aarch64-cxx'
ar = 'llvm-ar'
strip = 'llvm-strip'
pkg-config = 'pkg-config'
[built-in options]
c_args = ['-fPIC','-O2','-include','stdint.h']
cpp_args = ['-fPIC','-O2']
default_library = 'static'
[host_machine]
system = 'linux'
cpu_family = 'aarch64'
cpu = 'cortex-a53'
endian = 'little'
EOF
build() { # name crossargs...
  local name=$1; shift
  local prefix=$PWD/deps-$name work=$PWD/deps-build-$name
  export PKG_CONFIG_LIBDIR=$prefix/lib/pkgconfig PKG_CONFIG_PATH=
  local common=(--prefix "$prefix" --libdir lib --buildtype release "$@")
  meson setup --wipe "$work/freetype" deps-src/freetype-2.13.3 "${common[@]}" \
    -Dzlib=disabled -Dbzip2=disabled -Dpng=disabled -Dharfbuzz=disabled -Dbrotli=disabled -Dtests=disabled >/dev/null
  ninja -C "$work/freetype" install >/dev/null
  meson setup --wipe "$work/pixman" deps-src/pixman-0.44.2 "${common[@]}" \
    -Dtests=disabled -Ddemos=disabled -Dgtk=disabled -Dlibpng=disabled -Dopenmp=disabled >/dev/null
  ninja -C "$work/pixman" install >/dev/null
  meson setup --wipe "$work/cairo" deps-src/cairo-1.18.4 "${common[@]}" \
    -Dfreetype=enabled -Dfontconfig=disabled -Dpng=disabled -Dzlib=disabled \
    -Dxlib=disabled -Dxcb=disabled -Dquartz=disabled -Ddwrite=disabled -Dtee=disabled \
    -Dglib=disabled -Dspectre=disabled -Dlzo=disabled -Dsymbol-lookup=disabled -Dtests=disabled >/dev/null
  ninja -C "$work/cairo" install >/dev/null
  echo "deps-$name done"; ls "$prefix/lib"
}
# png/zlib: host has them; aarch64 sysroot may not -> try, fallback handled by caller
build aarch64 --cross-file "$PWD/cross-aarch64.txt"
build host
