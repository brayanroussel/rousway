#!/bin/bash
# Restaura el ultimo wallpaper guardado por rousway-wallpaper

CONFIG="$HOME/.config/rousway-wallpaper/config.json"

# Si no existe el config, salir
[ ! -f "$CONFIG" ] && exit 0

# Leer la ruta del ultimo wallpaper
WALL=$(python3 -c "import json,sys; print(json.load(open('$CONFIG')).get('last_wallpaper',''))" 2>/dev/null)

# Si no hay wallpaper o no existe el archivo, salir
[ -z "$WALL" ] && exit 0
[ ! -f "$WALL" ] && exit 0

# Matar cualquier swaybg previo
pkill -x swaybg 2>/dev/null
sleep 0.2

# Arrancar swaybg con el wallpaper
exec swaybg -i "$WALL" -m fill
