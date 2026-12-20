# Gunrunners: caída de rendimiento sostenida (investigación 2026-12-20)

Síntoma (Smok, v1.1 ES, RG40XX H/Knulli): tras un rato jugando el
rendimiento cae y no se recupera. No es un pico: es sostenido.

## Lo que NO es (verificado en código)

- **Texto**: ya hay caché acotada (`Renderer::kTextCacheMax=400`, LRU en
  `beginFrame`); no se rasteriza Cairo por frame. La traducción ES hace
  `lower_bound` + ~35 escaneos `rep()` solo cuando la cadena no está en
  el diccionario (números del HUD): coste constante pequeño, no crece.
- **Partículas/balas/textos flotantes**: vida ≤32 ticks, `remove_if`
  cada tick; no acumulan.
- **Logs a SD**: solo muerte/herida/guía; nada por frame.
- **Renderer software**: se pide `ACCELERATED|PRESENTVSYNC` y solo si
  falla se cae a flags 0. Si fuera software iría mal desde el inicio,
  no tras un rato. (Pero el log no decía qué backend corría: el parche
  añade esa línea.)
- **Doble escalado**: el logical size 1280×720 se rasteriza ya a
  640×360 en la GPU; no hay pase intermedio 1280×720. Sí hay mucho
  overdraw: sky 1280×720 + backFar/backNear 2560×720 + vignette
  1280×720 a pantalla completa cada frame, ~240 tiles, glows aditivos
  y HUD, con filtrado lineal. Fillrate alto para una Mali-G31, pero
  constante, no creciente.

## Causa probable (crecimiento + calor)

1. **Memoria que solo crece durante la sesión** (1 GB compartido con GPU):
   - `Art::styled`: caché sin límite ni expulsión de enemigos estilados
     y piezas de set de cada nivel (372 sitios `baked()` + enemigos).
     Nunca se libera salvo cambio de tema/reset.
   - Runners horneados: caché de 8, cada uno ~25 sprites ×2 caras de
     240×256 ≈ 12 MB → hasta ~100 MB si se prueban varios.
   - Audio: pistas sintetizadas de ~12-15 MB, caché de 10 + 8 preloads
     → hasta ~250 MB según niveles/capas `@`/variantes.
   - Caché de texto: 400 texturas.
   Medido en host (headless, **sin audio**, render software cada 120
   ticks, bot desde nivel 1, 36000 ticks = 10 min de juego, llegó al
   nivel 7): RSS 127 → 206 → 225 → 256 MB por escalones al cambiar de
   nivel. En la RG hay que sumar audio + CFW/ES residentes: presión de
   memoria/zram plausible tras un rato.
2. **Hilos de síntesis compitiendo y calentando**: los 437 SFX se
   prerenderizan en fondo a prioridad baja, pero el worker de música
   (`RenderQueue`) corría a **prioridad normal** renderizando pistas y
   preloads (segundos de CPU cada una en escritorio; mucho más en
   A53). En un H700 sin ventilador eso es calor sostenido → throttling
   que no se recupera mientras se sigue jugando.
3. **Coste base alto**: lógica 15 Hz, render 60 Hz. En host (EPYC),
   render software 1280×720: 300 frames en 3,5-7,5 s según nivel
   (12-25 ms/frame solo CPU+software). En la RG la GPU hace el fill,
   pero la CPU somete cientos de draws con cambios de estado por draw.
   Si un frame pasa de 16,7 ms, el present con vsync puede bloquear
   hasta el siguiente vblank (30 fps clavados) y el acumulador mete
   ticks extra: caída sostenida, no pico.

## Parche `patches/0004-rendimiento.patch`

Se aplica sobre el árbol con 0001+0002 (verificado `git apply` limpio;
no toca traducción ni resolución lógica). Cambios, uno a uno:

1. `src/audio/render_queue.hpp` + `audio.cpp`: el worker de música
   baja su prioridad como ya hacía el de SFX.
2. `src/audio/audio.hpp` (solo `GR_PORTMASTER`): pistas en caché
   10→4 y preloads 8→4 (peor caso ~250→~110 MB). Una pista revisitada
   se re-renderiza en fondo; la que suena sigue.
3. `src/frontend/game.cpp`: al empezar nivel se vacía `Art::styled`
   (nadie guarda referencias entre frames; se rehornea lo del nivel,
   como ya pasa al entrar a un nivel nuevo). Reversible con
   `GR_KEEP_STYLED=1`.
4. `src/assets/art.cpp` (solo `GR_PORTMASTER`): runners en caché 8→3.
5. `src/render/renderer.hpp` (solo `GR_PORTMASTER`): caché de texto
   400/300 → 200/150.
6. `src/game/world.cpp`: tope suave de partículas en `burst()`
   (>512 vivas, las nuevas se recortan a 4 por explosión).
7. Diagnóstico/A-B por env (defecto = comportamiento actual):
   - log de backend del renderer al arrancar (`renderer: opengles2…`);
   - línea `perf: X fps, textCache=N, styled=N` cada 10 s en log.txt
     (`GR_FPS_LOG=0` la apaga);
   - `GR_NO_VSYNC=1`: sin vsync (tearing) para distinguir bloqueo a
     30 fps de frame lento de verdad;
   - `GR_SCALE_NEAREST=1`: downscale nearest en vez de lineal.

Verificación host: compilan los 6 TU tocados con la receta host,
enlaza contra los objetos existentes y el binario parcheado corre la
misma campaña de 36000 ticks: exit 0, RSS máx 237 MB (antes 256) y
líneas `perf:` en la salida. Nivel 1 render 600 frames: mismo tiempo
que sin parche (6,8 s), RSS 87 vs 88 MB. **No empaquetado**: falta
compilar aarch64 y probar en RG.

## Riesgos

- Rehorneado al cambiar de nivel (y al reiniciar por wipeout): posible
  tirón en los primeros frames del nivel, como ya ocurre con piezas
  nuevas. Si molesta, `GR_KEEP_STYLED=1`.
- Menos pistas en caché: una capa/variante de música puede tardar más
  en entrar la primera vez que se pide tras expulsarla.
- Cambiar de runner tras probar >3: rehornea ese runner (tirón en
  menú o al cambiar por muerte).
- `GR_NO_VSYNC`/`GR_SCALE_NEAREST` son solo para A/B; no activar por
  defecto sin ver el resultado en la RG.

## Qué probar en la RG

1. Mismo nivel y zona donde caía, jugar 10-15 min seguidos (varios
   niveles si puede): ¿se mantiene o cae igual?
2. `log.txt`: línea `renderer:` (¿opengles2 o software?) y serie
   `perf:` (fps al principio vs a los 10 min, textCache/styled).
3. Si sigue cayendo: repetir con `GR_NO_VSYNC=1` en el launcher
   (¿sube a ~60 con tearing? entonces era bloqueo vsync) y, aparte,
   con `GR_SCALE_NEAREST=1` (¿mejora? entonces manda el fillrate/
   filtrado y el siguiente paso sería recortar overdraw: vignette/
   capas de fondo, ya con cambio visual).
4. Anotar si la consola está caliente al caer (throttling) y si al
   dejarla enfriar en pausa se recupera.
