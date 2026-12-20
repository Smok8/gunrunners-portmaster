# Cómo se hizo el port de Gunrunners para PortMaster

Documento técnico para reproducir el port. Fecha: 2026-12-20.
Estado: **v1 confirmada en RG40XX H/Knulli el 2026-12-20 (a la primera)**;
v1.1 ES/EN preparada el mismo día, ES pendiente de prueba en consola.

## El juego y la fuente

- Gunrunners 0.11.7, plataformas jump-n-shoot estilo Duke Nukem II.
  Web: https://gunrunners.snonux.foo
- Fuente oficial clonada en `work/source/`, commit
  `a60545f1d00260fab7891cd61e0f7fbe508b1109`
  («Release v0.11.7: refresh Android level data after updates»).
- Licencia GPL-2.0-or-later, código y datos. Juego completo en el zip,
  sin BYOF: `levels/ cutscenes/ fonts/ voices/` (~18 MB, casi todo voces).
- Stack: C++17, SDL2 (ventana, renderer, audio sintetizado, gamepad
  SDL_GameController), Cairo para el arte vectorial. Cairo solo
  rasteriza al arrancar (hornea texturas); luego SDL2 compone.
- Imagen lógica fija 1280×720 con `SDL_RenderSetLogicalSize`: en la RG
  640×480 sale letterbox 640×360 con bandas de 60 px. Es de diseño.
- Sin español de serie: la v1.1 ES lo traduce entero (ver abajo).

## Decisiones del port

- **Sin libcurl** (`GR_NO_CURL`, define que ya trae upstream para el
  build web): la nube S3 queda desactivada, guardados locales. Ahorra
  empaquetar libcurl/mbedTLS y no bloquea el arranque sin red.
- **Sin fontconfig** (`GR_BUNDLED_FONT`, como Android/web): la fuente
  DejaVu Sans Bold incluida se carga con FreeType + `cairo-ft`.
  Parche único al juego, `work/patches/0001-portmaster-bundled-font.patch`:
  bajo `GR_PORTMASTER`, `main()` resuelve el data-dir y llama a
  `loadGameFont(<data>/fonts/DejaVuSans-Bold.ttf)`.
- **Cairo/pixman/FreeType estáticos** con la receta de
  `android/build-deps.sh` de upstream (meson, sin fontconfig/xlib/xcb/
  png/zlib/gl...), en vez de empaquetar el Cairo de jammy con su cadena
  X11/fontconfig. Solo queda dinámico SDL2 del firmware.
  - freetype 2.13.3, pixman 0.44.2, cairo 1.18.4, tarballs oficiales
    verificados por SHA-256 (los de `android/build-deps.sh`).
  - Meson/Ninja vía pip en `work/pylibs` (el host no los traía).
  - Trampa: el wrapper cross heredado añadía `-fuse-ld=lld` también al
    compilar; los checks de meson usan
    `-Werror=unused-command-line-argument` y Cairo «no detectaba»
    `uint64_t`. Wrappers propios en `work/cross-bin/`: `-fuse-ld=lld`
    solo al enlazar.
- **Build sin CMake**: `work/build-game.sh` parsea la lista de fuentes
  de `add_library(gunrunners_core ...)` del CMakeLists upstream
  (229 fuentes con main y touch_controls) y compila directo.
  - aarch64: clang + lld, sysroot Ubuntu jammy (glibc 2.35),
    `-march=armv8-a -mcpu=cortex-a53 -mbranch-protection=none
    -mno-outline-atomics`, `-static-libstdc++ -static-libgcc`,
    `-Wl,-z,now`, alias `__frexpl` propio y `-lm --no-as-needed`
    (lecciones Witch Blast v1.1/v1.2).
  - SDL2: stub SONAME vacío + lld (dynsym/PLT correctos; nunca GNU ld
    con stubs vacíos, lección Witch Blast v1).
  - Trampa: `tr` dentro de una función bash exportada devolvía vacío
    en los hijos de xargs y todos los objetos caían en `.o`; nombres
    de objeto con expansión de parámetros `${f//\//_}`.
- **Launcher** `Gunrunners.sh` patrón Witch Blast/Frogatto: control.txt,
  `get_controls`, log a `gunrunners/log.txt`, HOME en `conf/`,
  intercambio A↔B y X↔Y en el mapping SDL (etiquetas Nintendo,
  revertible con `conf/no-swap-buttons`), en Knulli
  `SDL_VIDEODRIVER=mali` + `LIBGL_FB=2` forzados, gptokeyb para
  Select+Start, y arranque con
  `--fullscreen --data-dir $GAMEDIR --save-dir $CONFDIR/saves`.
- Controles resultantes (etiquetas RG): A saltar/confirmar, B disparar/
  volver, Y disparar, X cambiar runner, RB/RT disparar, LT arma
  siguiente, LB vehículo, stick derecho apuntar+disparar, Select mapa,
  Start pausa. Menús: cruceta + A/Start confirmar + B volver (código
  `controls.cpp`: confirm = Start|A, back = B).

## Verificación

- Host x86_64 (misma receta, Cairo compartido): `--headless --autoplay
  --skip-menu --start 1 --frames 600` exit 0; captura real de gameplay
  extraída del `--raw-out` en `captura-gunrunners-gameplay.png`
  (HUD, fuente DejaVu cargada, nivel 1). Menú headless 300 frames exit 0.
  Nota: `--screenshots` no escribe PNG porque Cairo va sin libpng;
  por eso la captura salió del raw BGRA.
- QEMU `qemu-aarch64-static -cpu cortex-a53` con sysroot jammy y stub
  SDL con símbolos (solo para el smoke, no se empaqueta): `--help`
  arranca y sale limpio, sin SIGILL.
- Auditoría ELF aarch64: DT_NEEDED solo libSDL2-2.0.so.0, libm, libc
  y loader; GLIBC máximo 2.34 (hypot/hypotf propios, ver arriba), sin
  GLIBCXX (libstdc++ estática), 94 símbolos SDL en .dynsym, 0 entradas
  PLT a cero, `-z now`.
- Zip: `unzip -t` OK, layout simulado `ports/gunrunners/` con binario,
  niveles, fuente y cover en su sitio, bits ejecutables dentro del zip,
  cero symlinks, `port.json` versión 4, cover `./gunrunners/cover.png`
  en gameinfo. 23 MB, SHA-256 en el post de Telegram.

## Pendiente en hardware

- v1: confirmado en RG40XX H/Knulli (arranca y juega a la primera).
- v1.1 ES: pendiente de prueba en RG (menús/briefing en español).
- ROCKNIX/kmsdrm sin probar.
- Si falla: `log.txt` completo de `ports/gunrunners/`.

## Reproducir

```sh
cd ~/workspace/portmaster-gunrunners/work
./build-deps.sh        # freetype/pixman/cairo estáticos aarch64 + host
./build-game.sh all    # gunrunners.aarch64 + gunrunners.host
```

## v1.1: traducción española y metadatos (2026-12-20)

Dónde vive cada texto, y cómo se tradujo sin romper nada:

- **Archivos de datos** (editar texto, sin código): diálogos de briefing
  `say=`/`voice=` en `cutscenes/*.txt` (150 frases) y consejos `tip=` +
  nombres `name=` en `levels/*.txt` (51 + 94). Se traducen al empaquetar
  con `work/traduccion/aplicar-datos.py` sobre la copia del paquete; el
  fuente clonado queda intacto. 295/295 cadenas, 0 sin traducir.
- **Código** (menús, HUD, avisos, carteles, nombres de episodio/runner/
  arma): ~1.300 cadenas hardcodeadas sin sistema de idiomas. En vez de
  tocar 200 archivos, un solo enganche: `Renderer::text()` y
  `drawTextPrefix()` pasan cada cadena por `translateEs()` (diccionario
  exacto generado en `src/render/i18n_es.hpp` por
  `work/traduccion/generar-i18n.py` desde los JSON de `work/traduccion/`,
  más patrones para textos con números/nombres: EPISODE 3, SCORE,
  BRIEFING 01 - título, etc.). Parche `work/patches/0002-traduccion-es.patch`.
  Si una cadena no está en el diccionario, se dibuja tal cual: no puede
  romper lógica, solo dejar una frase en inglés.
- Las voces (`voices/`) quedan en inglés.
- Verificación ES en host: menú principal, briefing 01 y partida con bot
  en headless, exit 0, capturas con texto español y acentos correctos
  (DejaVu). Auditoría ELF igual que v1: GLIBC máx 2.34, sin GLIBCXX,
  94 símbolos SDL en dynsym, 0 PLT a cero, `-z now`.
- **Metadatos**: la v1 ya llevaba descripción en `port.json`, pero
  faltaba `"exp": false` y al `gameinfo.xml` le faltaban `releasedate`,
  `players` y descripción completa — por eso en PortMaster/ES no salían
  descripción ni fecha. Corregido en ambas ediciones v1.1 (`port.json`
  versión 4 de esquema, nombre del zip según edición).
- **Dos ediciones**: ES (binario con diccionario + datos traducidos) y
  EN (binario y datos de la v1 probada, solo metadatos/launcher nuevos).
  Parches desde v1 para ambas; el parche EN sirve de rollback desde ES.
  Empaquetado con `work/package-v11.sh`.

## v1.2 (preparada, sin empaquetar): subtítulos, hints y solape HUD

Smok probó v1.1 ES en RG: quedaban en inglés las frases de la banda
negra (subtítulos de voz, `voices/lines.txt`, 282) y las ventanas
amarillas (hints: `@hint` de niveles no traducidos + `drawHints`
envolvía antes de traducir), y PISTOLA DE PULSOS se solapaba con la
munición (el HUD encogía según el nombre inglés). Arreglado en
`work/traduccion/` (out-voces/out-hints/out-extra.json, aplicar-datos
687/687, diccionario 1.468 entradas con patrones compuestos y paso por
segmentos) y en código (`world_hints.cpp` traduce antes de envolver y
dimensiona CONSEJO; `world_draw.cpp` encoge según el nombre traducido;
arma ahora PISTOLA PULSOS). Detalle e inventario de lo que queda
(carteles Cairo diegéticos, letras físicas) en
`work/traduccion/INVENTARIO-RESTANTE.md`. Verificado en host headless
con datos traducidos (captura `work/captura-subtitulo-hint-es.png`).
Pendiente: recompilar aarch64 y empaquetar v1.2; el parche debe incluir
`voices/lines.txt` además de levels/cutscenes.

## v1.2: subtítulos, hints y rendimiento sostenido (2026-12-20)

Smok probó la v1.1 ES en RG: solape solo en un arma, frases en
negro y ventanas amarillas en inglés, y caídas de rendimiento tras
un rato que no mejoraban.

- **Frases en negro** = subtítulos de voz (`voices/lines.txt`, 282
  frases, banda negra `renderSubtitle`). No se tradujeron en v1.1 y
  al ir como `NOMBRE: frase` el diccionario exacto no las cazaba.
- **Ventanas amarillas** = ayudas TIP (`drawHints`): `@ hint` de
  niveles (104 apariciones, 41 únicos) sin traducir en datos, y el
  texto se partía en líneas antes de dibujar, así que ni los hints
  fijos ya traducidos coincidían con el diccionario. Ahora se
  traduce el hint entero antes de envolver.
- Total datos: 687 traducidas, 0 sin traducción. Diccionario:
  1.468 entradas (154 nuevas + patrones compuestos). Quedan en
  inglés carteles horneados en el arte Cairo (diegéticos) y voces
  grabadas; inventario en `work/traduccion/INVENTARIO-RESTANTE.md`.
- **Arma**: `PISTOLA DE PULSOS` → `PISTOLA PULSOS` y el HUD encoge
  según la longitud traducida, no la inglesa.
- **Rendimiento**: no era fuga de partículas/texto (cachés acotadas)
  ni doble escalado. Era memoria que solo crece (arte estilado sin
  límite, runners ~100 MB, pistas sintetizadas hasta ~250 MB en
  1 GB compartido) + worker de música a prioridad normal compitiendo
  y calentando el H700 sin ventilador → throttling sostenido.
  Parche `work/patches/0004-rendimiento.patch`: worker a prioridad
  baja; solo PortMaster: caché pistas 10→4, preloads 8→4, runners
  8→3, texto 400→200; vaciar arte estilado al empezar nivel
  (`conf/keep-styled` lo revierte); tope suave de partículas;
  diagnóstico `perf:` cada 10 s en log y A/B `conf/no-vsync`,
  `conf/scale-nearest`, `conf/no-fps-log`. Informe en
  `work/rendimiento-2026-12-20.md`.
- **EN**: árbol limpio + parches 0001+0004 (`work/source-en`),
  mismos objetos salvo los 3 TU de traducción. ES: 0001+0002+0004.
- Verificación: host bot 36.000 ticks (10 min, hasta nivel 7+)
  exit 0, RSS máx 189 MB headless, subtítulos ES en `--voice-log`;
  captura subtítulo+hint ES en `work/captura-subtitulo-hint-es.png`.
  ELF aarch64 ES/EN: GLIBC máx 2.34, sin GLIBCXX, 94 símbolos SDL,
  0 PLT a cero. Zips `unzip -t` OK, cero symlinks, ejecutables
  dentro, `port.json` v4 con `exp:false`. Parches v1.1→v1.2
  incluyen `voices/lines.txt`.
- SHA-256: ES `d36218104a71e3715dd8b68e7b558e87aed1a6f935d46e9ab3ba9e62c4967417`,
  EN `69f253fa657dd88105a0b198666864d10066efcbda1c548ba470f03c951e9e62`,
  parche ES `ff5774f04b0b36a8967735d4e150ff436d20e1fb060ea3be7eead57b8557e9ec`,
  parche EN `0c5fd9de40f382b65233623cd2b85ffec052e9df6bd454be8344ca908fe2d731`.
- Pendiente RG: subtítulo nivel 1, hint amarillo, PISTOLA PULSOS
  con munición, y 10-15 min seguidos en la zona donde caía
  (líneas `perf:`/`renderer:` del log). ROCKNIX sin probar.
