#!/bin/bash
# Gunrunners v1.2 (0.11.7) para PortMaster (aarch64).
# Plataformas jump-n-shoot estilo Duke Nukem II: 49 niveles, 6 runners,
# vehiculos y jefes. Arte vectorial Cairo (solo hornea al arrancar) y
# SDL2 compone; imagen logica 1280x720 con letterbox a 640x360 en 4:3.
# Sin libcurl: la nube S3 queda desactivada, guardados locales en conf/.
# Controles (etiquetas Nintendo RG): cruceta/stick izq. mover, A saltar
# y confirmar, B disparar y volver, Y disparar, X cambiar runner,
# RB/RT disparar, LT arma siguiente, LB vehiculo, stick der. apuntar
# y disparar, Select mapa, Start pausa, Select+Start salir.
# Licencia: GPL-2.0-or-later todo el juego.

XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}

if [ -d "/opt/system/Tools/PortMaster/" ]; then
  controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then
  controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then
  controlfolder="$XDG_DATA_HOME/PortMaster"
else
  controlfolder="/roms/ports/PortMaster"
fi

source $controlfolder/control.txt

[ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"

get_controls

GAMEDIR=/$directory/ports/gunrunners
CONFDIR="$GAMEDIR/conf"
mkdir -p "$CONFDIR/saves"

cd "$GAMEDIR" || exit 1

> "$GAMEDIR/log.txt" && exec > >(tee "$GAMEDIR/log.txt") 2>&1
echo "=== Gunrunners v1.2 ==="
echo "CFW_NAME=$CFW_NAME directory=$directory DISPLAY=${DISPLAY_WIDTH}x${DISPLAY_HEIGHT}"

export HOME="$CONFDIR"
export LANG="es_ES.UTF-8"
export LC_ALL="es_ES.UTF-8"
export LANGUAGE="es"

# Botones cara: el mapping de PortMaster es posicional tipo Xbox y
# las etiquetas RG son Nintendo; intercambiar A<->B y X<->Y para que
# la A marcada salte/confirme. Revertible con conf/no-swap-buttons.
SDL_GAMECONTROLLERCONFIG="${SDL_GAMECONTROLLERCONFIG:-$sdl_controllerconfig}"
if [ -n "$SDL_GAMECONTROLLERCONFIG" ] && [ ! -f "$CONFDIR/no-swap-buttons" ]; then
  SDL_GAMECONTROLLERCONFIG=$(printf '%s\n' "$SDL_GAMECONTROLLERCONFIG" | awk -F, 'BEGIN{OFS=","} {a=b=x=y=""; for(i=1;i<=NF;i++){if($i~/^a:/)a=substr($i,3); else if($i~/^b:/)b=substr($i,3); else if($i~/^x:/)x=substr($i,3); else if($i~/^y:/)y=substr($i,3)} if(a!=""&&b!="")for(i=1;i<=NF;i++){if($i~/^a:/)$i="a:"b; else if($i~/^b:/)$i="b:"a} if(x!=""&&y!="")for(i=1;i<=NF;i++){if($i~/^x:/)$i="x:"y; else if($i~/^y:/)$i="y:"x} print}')
  echo "Botones cara intercambiados A<->B X<->Y (layout Nintendo RG)"
fi
export SDL_GAMECONTROLLERCONFIG
echo "SDL_GAMECONTROLLERCONFIG=$SDL_GAMECONTROLLERCONFIG"

# Graficos SDL2 renderer. En Knulli/H700 no confiar en la deteccion
# libgl (glxinfo ausente -> GBM, pantalla negra en Frogatto): forzar
# SDL_VIDEODRIVER=mali. ROCKNIX/kmsdrm mantiene su modo por defecto.
if [ -f "${controlfolder}/libgl_${CFW_NAME}.txt" ]; then
  source "${controlfolder}/libgl_${CFW_NAME}.txt"
elif [ -f "${controlfolder}/libgl_default.txt" ]; then
  source "${controlfolder}/libgl_default.txt"
fi
if [ "$CFW_NAME" = "knulli" ]; then
  export LIBGL_ES=2
  export LIBGL_FB=2
  export SDL_VIDEODRIVER=mali
  echo "Knulli: forzado LIBGL_FB=2 SDL_VIDEODRIVER=mali"
fi
echo "SDL_VIDEODRIVER=$SDL_VIDEODRIVER LIBGL_FB=$LIBGL_FB LIBGL_ES=$LIBGL_ES"

# Rendimiento v1.2: diagnostico perf en log por defecto.
# Opt-ins A/B (archivo vacio en conf/): no-vsync, scale-nearest,
# keep-styled, no-fps-log. No activar sin motivo: ver README.
[ -f "$CONFDIR/no-vsync" ] && export GR_NO_VSYNC=1
[ -f "$CONFDIR/scale-nearest" ] && export GR_SCALE_NEAREST=1
[ -f "$CONFDIR/keep-styled" ] && export GR_KEEP_STYLED=1
[ -f "$CONFDIR/no-fps-log" ] && export GR_FPS_LOG=0
echo "GR_NO_VSYNC=$GR_NO_VSYNC GR_SCALE_NEAREST=$GR_SCALE_NEAREST GR_KEEP_STYLED=$GR_KEEP_STYLED GR_FPS_LOG=$GR_FPS_LOG"

chmod +x "$GAMEDIR/gunrunners.aarch64"

$GPTOKEYB "gunrunners.aarch64" &
./gunrunners.aarch64 --fullscreen --data-dir "$GAMEDIR" --save-dir "$CONFDIR/saves"
EXIT=$?
echo "Gunrunners exit code: $EXIT"

kill -9 $(pidof gptokeyb) 2>/dev/null
exit $EXIT
