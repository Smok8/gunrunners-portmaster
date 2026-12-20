# 🔫 Gunrunners para PortMaster

![Portada de Gunrunners](screenshots/cover.png)

Plataformas *jump-n-shoot* lateral estilo Duke Nukem II, hecho hoy: arte vectorial neón, música y sonidos sintetizados por el propio juego y un ritmo que no da tregua. Port no oficial de **Gunrunners 0.11.7** para consolas aarch64 con PortMaster (Knulli / ROCKNIX), en **dos ediciones completas: español e inglés**.

## 🖼️ Capturas in-game

Capturas reales del port (edición ES salvo la última). En pantalla 4:3 se ve a 640×360 con bandas negras, porque el juego es 16:9 de diseño. Pulsa una miniatura para verla a tamaño completo.

|  |  |  |
| :---: | :---: | :---: |
| <a href="screenshots/screenshot-1.png"><img src="screenshots/screenshot-1.png" width="260" alt="Gameplay ES"></a><br>Gameplay ES | <a href="screenshots/screenshot-2.png"><img src="screenshots/screenshot-2.png" width="260" alt="Menú ES"></a><br>Menú ES | <a href="screenshots/screenshot-3.png"><img src="screenshots/screenshot-3.png" width="260" alt="Briefing ES"></a><br>Briefing ES |
| <a href="screenshots/screenshot-4.png"><img src="screenshots/screenshot-4.png" width="260" alt="Subtítulos y ayudas ES"></a><br>Subtítulos y ayudas ES | <a href="screenshots/screenshot-5.png"><img src="screenshots/screenshot-5.png" width="260" alt="Gameplay EN"></a><br>Gameplay EN |  |

## ✨ Qué trae

- **49 niveles** en 7 episodios, niveles bonus, secretos y jefes
- 6 runners intercambiables en mitad de nivel, más editor para crear los tuyos
- Vehículos (tanque, helicóptero, moto flotante, submarino, nave, mech), armas prototipo por nivel y letras G-U-N escondidas
- 🇪🇸 **Edición ES:** juego entero en español — menús, HUD, briefings, consejos, nombres de nivel, subtítulos de las voces y ayudas en partida (las voces grabadas quedan en inglés)
- 🇬🇧 **Edición EN:** como viene de serie, en inglés, con las mismas mejoras de rendimiento
- Juego completo incluido y libre: no necesitas bajar datos aparte
- Guardados dentro del port (`ports/gunrunners/conf/saves/`), se conservan al cambiar de edición
- ✅ **v1.2 probada en RG40XX H con Knulli** (2026-12-20); ROCKNIX sin confirmar todavía

## 📥 Instalación

1. Descarga de la [release v1.2](https://github.com/Smok8/gunrunners-portmaster/releases/tag/v1.2) el zip de tu edición: `gunrunners-v1.2-es.zip` o `gunrunners-v1.2-en.zip`.
2. Cópialo a la carpeta `autoinstall` de PortMaster (Knulli: `/userdata/roms/ports/autoinstall`, ROCKNIX: `/roms/ports/autoinstall`).
3. Abre PortMaster, espera a que lo instale y lanza **Gunrunners** desde Ports.

¿Ya tienes la v1.1? Hay parche para cada edición, descomprimido encima de `ports/` (nunca en autoinstall). Si vienes de la v1, instala la completa.

## 🎮 Controles

Rótulos físicos Nintendo de la RG40XX H, remapeables en AJUSTES → CONTROLES:

- **Cruceta / stick izquierdo:** moverse y menús
- **A:** saltar / confirmar · **B:** disparar / volver · **Y:** disparar
- **X:** cambiar de runner
- **Stick derecho:** apuntar a cualquier ángulo y disparar
- **RB / RT:** disparar · **LT:** arma siguiente · **LB:** subir/bajar de vehículo
- **Select:** mapa · **Start:** pausa · **Select + Start:** salir

Layout posicional tipo Xbox: crea el archivo vacío `ports/gunrunners/conf/no-swap-buttons` y relanza.

## 📚 Cómo se ha hecho

- [COMO-SE-HIZO.md](COMO-SE-HIZO.md) — historia completa v1→v1.2: compilación, traducción y rendimiento
- [BUILD.md](BUILD.md) y `build/` — scripts reproducibles (dependencias estáticas, cross aarch64, empaquetado)
- [ESTADO.md](ESTADO.md) — estado, hashes y qué queda sin probar
- `traduccion/` — scripts y diccionarios de la traducción ES · `patches/` — parches del port
- [docs/APRENDIZAJE.md](docs/APRENDIZAJE.md) — lecciones para futuros ports

## ⚠️ Limitaciones honestas

- Imagen 16:9 con bandas en 4:3 (640×360): es el diseño del juego.
- Voces grabadas en inglés en la edición ES (subtítulos en español); algunos carteles del decorado siguen en inglés, son parte del arte.
- Sin nube S3 (build sin libcurl): guardados locales.
- ROCKNIX sin confirmar en hardware. Si algo falla, pasa consola, firmware y el `log.txt` de `ports/gunrunners/`.

## 📄 Licencia

Gunrunners es **GPL-2.0-or-later** (código y datos): juego completo libre, compártelo gratis. Cairo, pixman y FreeType van enlazados estáticamente con sus licencias en `licenses/`.

🔗 Web oficial: https://gunrunners.snonux.foo (Android oficial por F-Droid del autor; este repo es solo PortMaster)
📣 Canal del taller: https://t.me/smok008
