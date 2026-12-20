# BUILD

Detalle completo en `COMO-SE-HIZO.md`. Resumen:

- Fuente oficial Gunrunners 0.11.7, commit a60545f1 (https://gunrunners.snonux.foo). Smok autorizó compilar/probar desde el repo oficial.
- Dependencias estáticas Cairo/pixman/FreeType con la receta Android de upstream (sin fontconfig/X11): `build/build-deps.sh`. Sin libcurl. Fuente DejaVu cargada por FreeType (`patches/0001-portmaster-bundled-font.patch`).
- Build aarch64 genérico Cortex-A53, clang+lld, sysroot jammy, `-z now`: `build/build-game.sh` + `build/cross-aarch64.txt`; `build/compat-symbols.c` (hypot/hypotf propios, GLIBC máx 2.34), stub SDL solo para enlazar (`build/sdl-stub.c`, `build/sdl-symbols.txt`) auditando dynsym/PLT a cero.
- Edición ES: `patches/0002-traduccion-es.patch` (diccionario en el renderer) + datos traducidos al empaquetar con `traduccion/` (scripts y JSON). Rendimiento: `patches/0004-rendimiento.patch`.
- Empaquetado: `build/package-v12.sh` genera completas ES/EN y parches; cero symlinks, cover en raíz y carpeta del juego, gameinfo ./gunrunners/cover.png, port.json version 4 con exp:false y players/releasedate/descripción en gameinfo, botones Nintendo revertible con conf/no-swap-buttons.
