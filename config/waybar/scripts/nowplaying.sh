#!/usr/bin/env bash
# Muestra el título de lo que se reproduce en cualquier player MPRIS.
# Se desliza (marquee) y desaparece si no hay nada reproduciéndose.

STATE_FILE="/tmp/waybar_nowplaying_offset"
MAX_LEN=40          # caracteres visibles antes de empezar a deslizar
OFFSET_STEP=1       # cuántos caracteres avanza por segundo
SEPARATOR="   •   " # separador al dar la vuelta

# Obtener el player activo y el título
get_title() {
    if ! command -v playerctl >/dev/null 2>&1; then
        echo ""
        return
    fi
    # Título del primer player que esté Playing; si no hay, del primero Paused
    local title
    title=$(playerctl -a metadata --format '{{status}}|{{title}}' 2>/dev/null \
        | awk -F'|' '$1=="Playing"{print $2; exit}')
    if [ -z "$title" ]; then
        title=$(playerctl -a metadata --format '{{status}}|{{title}}' 2>/dev/null \
            | awk -F'|' '$1=="Paused"{print $2; exit}')
    fi
    echo "$title"
}

title=$(get_title)

# Si no hay título → ocultar el módulo por completo
if [ -z "$title" ]; then
    rm -f "$STATE_FILE"
    echo '{"text":""}'
    exit 0
fi

# Si el texto es corto, no hace falta deslizar
if [ "${#title}" -le "$MAX_LEN" ]; then
    rm -f "$STATE_FILE"
    printf '{"text":"%s"}\n' "$title"
    exit 0
fi

# Marquee: leer offset anterior, calcular ventana circular
offset=0
[ -f "$STATE_FILE" ] && offset=$(cat "$STATE_FILE" 2>/dev/null || echo 0)

# Cadena con separador para que el bucle sea continuo
loop="${title}${SEPARATOR}"

# Tomar MAX_LEN caracteres empezando en offset (con wrap)
len=${#loop}
window=""
for ((i=0; i<MAX_LEN; i++)); do
    idx=$(( (offset + i) % len ))
    window+="${loop:$idx:1}"
done

# Siguiente offset
next=$(( (offset + OFFSET_STEP) % len ))
echo "$next" > "$STATE_FILE"

printf '{"text":"%s"}\n' "$window"
