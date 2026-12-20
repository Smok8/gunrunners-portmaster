# Gunrunners para PortMaster — v1.2 (ES / EN)

Port no oficial de **Gunrunners 0.11.7** para consolas aarch64 con
PortMaster (Knulli / ROCKNIX). Plataformas de saltar y disparar estilo
Duke Nukem II: 49 niveles en 7 episodios, 6 runners intercambiables,
vehículos (tanque, helicóptero, moto flotante, submarino, nave, mech),
jefes, niveles bonus y secretos. Arte vectorial neón y música y sonidos
sintetizados por el propio juego.

Web oficial: https://gunrunners.snonux.foo

> ✅ **v1.2 confirmada en RG40XX H/Knulli el 2026-12-20.**
> Traduce también subtítulos de voz y ayudas en partida, acorta un
> nombre de arma que se solapaba y ataca las caídas de rendimiento
> tras jugar un rato (memoria que solo crecía + worker de música a
> prioridad normal calentando la consola). El log trae líneas
> `perf:` cada 10 s por si hubiera que mirarlo.

## Ediciones

- **ES** (`gunrunners-v1.2-es.zip`): juego entero en español — menús,
  HUD, briefings, consejos, nombres de nivel, subtítulos de las voces
  y ayudas TIP en partida. Las voces grabadas quedan en inglés.
- **EN** (`gunrunners-v1.2-en.zip`): como viene de serie, en inglés,
  con las mismas mejoras de rendimiento que la ES.

Parches desde la v1.1 (descomprimir encima de `ports/`, nunca en
autoinstall): `gunrunners-v1.1-a-v1.2-es-parche.zip` y
`gunrunners-v1.1-a-v1.2-en-parche.zip`. El parche EN también sirve de
vuelta atrás de idioma desde la ES. Los guardados se conservan.
Si vienes de la v1, instala la completa por autoinstall.

## Instalación

Copia el zip de tu edición (`gunrunners-v1.2-es.zip` o `gunrunners-v1.2-en.zip`) a la carpeta `autoinstall` de PortMaster:

- Knulli: `/userdata/roms/ports/autoinstall`
- ROCKNIX: `/roms/ports/autoinstall`

y reinicia o actualiza la lista de juegos. Juego completo incluido, no
hace falta descargar datos aparte. Los guardados quedan en
`ports/gunrunners/conf/saves/` y se conservan al reinstalar encima.

## Controles (etiquetas Nintendo de la RG)

| Botón | Acción |
|---|---|
| Cruceta / stick izquierdo | Mover, menús |
| **A** | Saltar, confirmar en menús |
| **B** | Disparar, volver en menús |
| **Y** | Disparar |
| **X** | Cambiar de runner |
| RB / RT | Disparar |
| LT | Arma siguiente |
| LB | Subir/bajar de vehículo |
| Stick derecho | Apuntar a cualquier ángulo y disparar |
| Select | Mapa |
| Start | Pausa (guardar, cargar, salir), confirmar |
| Select + Start | Salir del port |

Los controles se pueden remapear dentro del juego (AJUSTES → CONTROLES en la ES, SETTINGS → CONTROLS en la EN).
Si prefieres el layout posicional tipo Xbox, crea un archivo vacío
`ports/gunrunners/conf/no-swap-buttons` y relanza.

## Limitaciones conocidas

- Imagen 16:9 lógica (1280×720) con bandas negras arriba y abajo en
  pantalla 4:3: se ve a 640×360. Es el diseño del juego.
- Edición EN en inglés; edición ES traducida por el port (voces grabadas en inglés, subtítulos en español). Algunos carteles del decorado siguen en inglés, son parte del arte.
- Rendimiento: si tras un rato cae, pasa el `log.txt` (líneas `perf:` y `renderer:`). A/B opcionales con archivos vacíos en `conf/`: `no-vsync`, `scale-nearest`, `keep-styled`, `no-fps-log`.
- Sin nube S3: esta build no lleva libcurl, los guardados son locales.
- ROCKNIX sin confirmar en hardware.

## Si falla

Pasa el `log.txt` completo de `ports/gunrunners/`, junto con modelo de
consola y versión de firmware.

## Licencia

Gunrunners es GPL-2.0-or-later (código y datos). Cairo, pixman y
FreeType van enlazados estáticamente con sus licencias en
`gunrunners/licenses/`. Fuente DejaVu Sans con su licencia en `fonts/`.
