# Gunrunners ES: inventario de textos que quedaban en inglés (2026-12-20)

Reporte de Smok tras probar v1.1 ES en RG: frases en negro durante el
juego, ventanas amarillas de aviso en inglés, y PISTOLA DE PULSOS pisada
por la munición en el HUD.

## Causas (rutas exactas)

1. **Frases con fondo negro = subtítulos de voz** (`Game::renderSubtitle`,
   `src/frontend/game.cpp:753`, banda `rgba(0,0,0,150)`). El texto sale de
   `voices/lines.txt` (282 frases: eventos, catchphrases y líneas por
   nivel), que `aplicar-datos.py` no cubría (solo cutscenes `say=/voice=`
   y niveles `tip=/name=`). Además se compone `NOMBRE: frase`, así que el
   diccionario exacto tampoco lo cazaba.
2. **Ventanas amarillas = hints** (`World::drawHints`,
   `src/game/world_hints.cpp`, texto amarillo 255,236,120 + barra
   255,214,64 + etiqueta TIP). Dos fallos: (a) los `@ hint text="..."` de
   `levels/*.txt` (104 apariciones, 41 únicos) no se traducían en datos;
   (b) `drawHints` partía el texto en líneas **antes** de dibujar, y cada
   fragmento envuelto no coincide con ninguna entrada del diccionario, así
   que ni los hints hardcodeados ya traducidos (LOCKED..., STUCK?...,
   tubo, hueco bajo, plataforma) salían en español.
3. **Solape del arma**: el HUD (`world_draw.cpp`, panel arma 260 px)
   encogía el nombre según su longitud **inglesa** (PULSE PISTOL, 12 →
   15,6 px) pero dibujaba la traducción (PISTOLA DE PULSOS, 17), que
   llegaba hasta la munición alineada a la derecha.

## Traducido ahora

- `out-voces.json`: 282/282 frases de `voices/lines.txt` (subtítulo ES,
  audio EN; triggers/orden/ids intactos).
- `out-hints.json`: 41/41 `@hint` + 6/6 `@narrate line=` (este último se
  pinta con Cairo directo en `paintSubtitle`, por eso va en datos).
- `out-extra.json`: 154 entradas para el diccionario — textos de nivel que
  se dibujan con `drawText` (deco/billboard/portal/cue/room/card/
  terminal: 87 únicos, no se tocan en datos porque algunos se comparan en
  código, p. ej. `ON AIR`, `NO SIGNAL`), literales de llamada que
  faltaban, tablas (fanfarrias, nombres de vagón del finale, etiquetas de
  props del almacén, guion de Writers, vehículos y sus consejos, líneas
  de trench) y vehículos.
- Patrones compuestos nuevos en `generar-i18n.py` (~60 `rep` + paso por
  segmentos `A - B - C` con sufijo exacto): CHEAT:, THE ENCORE:, vehículos
  (`MONTA MOTO FLOTANTE`), CUE SHEET, STONE KEY x OF y, COLLECT n GEMS,
  PRESS A KEY FOR..., GAME SAVED TO SLOT n, etc.
- Arma: `PULSE PISTOL → PISTOLA PULSOS` y el HUD encoge según la longitud
  **traducida** (arregla también PISTOLA DE BENGALAS/BURBUJAS, MOLINILLO
  DE PIMIENTA, RIFLE DE INTERCAMBIO...).
- `drawHints`: traduce el hint entero antes de envolver y dimensiona el
  hueco de la etiqueta según CONSEJO (antes pisaba la primera línea).
- Corregida clave muerta `A NOTE: \"SHOULD HAVE PICKED NOVA.\"` en
  out-ui1 (barras literales, nunca coincidía).

Datos: `aplicar-datos.py` ahora traduce 687 cadenas, 0 sin traducción
(295 de v1.1 + 282 voces + 104 hints + 6 narrate).
Diccionario: 1.468 entradas.

## Lo que queda en inglés a propósito / clasificado

- **Carteles horneados en arte Cairo** (diegéticos, layout ajustado a
  mano, muchos son marcas/canales): 53 literales directos
  `cairo_show_text/text_path` (ON AIR, STAFF ONLY, NO ENTRY, COOKING,
  WESTERNS, SECURITY, AUDIENCE, CREW, DRESSING ROOMS...) más helpers
  `lettering/text/centredText` en `src/assets/*`, `src/frontend/clips.cpp`
  y painters `world_*_draw.cpp` (DO NOT PRESS, QUIET PLEASE, GREEN ROOM,
  tarjetas BOO!/THROW THINGS!/VOTE NASTY, THE LIVE FINALE...). No pasan
  por `Renderer::text`; traducirlos es editar cada painter y re-ajustar
  anchos. No se ha tocado.
- **Mecánica de juego**: `@word text=WALL/SPIKES/FLOOR/LADDER/SECRET`
  (letras físicas) y `@bridge text="A BRIDGE APPEARS"` (frase que se
  teclea letra a letra; cambiarla cambia el puzle).
- Nombres propios/marcas: GUNRUNNERS, MAXTV, HALCYON, CAM n, CH n,
  BOUNDER, TURBODUDES, nombres de runner.
- `--help` de CLI y mensajes de log/error internos (no se ven en juego).
- Voces grabadas: inglés (subtítulo en español).

## Para empaquetar v1.2 (no hecho aquí)

- Recompilar aarch64 (`work/build-game.sh aarch64`) y regenerar paquete
  ES: `aplicar-datos.py` ya cubre voices/hints/narrate.
- **Ojo parche**: `package-v11.sh` mete en el parche solo
  `levels+cutscenes`; para v1.2 hay que añadir `voices/lines.txt`
  (o `voices/` entero) o los subtítulos seguirán en inglés.
- Parche de código regenerado: `work/patches/0002-traduccion-es.patch`
  (renderer + i18n_es.hpp + world_hints + world_draw). La fuente
  `work/source` queda modificada en el árbol, como en v1.1.
