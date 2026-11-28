#!/usr/bin/env bash
# ──────────────────────────────────────────────
#   RousWay · Selector de distribución de teclado
# ──────────────────────────────────────────────

# Layouts: us (Inglés), latam (Español Latinoamérica)
CONF_FILE="$HOME/.config/sway/keyboard.conf"

# Leer el layout actual del archivo de configuración (o por defecto 'us')
CURRENT=$(grep -oP 'xkb_layout "\K[^"]+' "$CONF_FILE" 2>/dev/null || echo "us")

# Colores ANSI
C_CYAN="\033[38;5;45m"
C_PINK="\033[38;5;211m"
C_DIM="\033[2m"
C_BOLD="\033[1m"
C_RESET="\033[0m"

# Iconos según layout actual
case "$CURRENT" in
    us)      icon_cur="󰌌" ; name_cur="English (US)" ;;
    latam)   icon_cur="󰌌" ; name_cur="Español (Latinoamérica)" ;;
    *)       icon_cur="󰌌" ; name_cur="$CURRENT" ;;
esac

draw() {
    clear
    echo -e "${C_CYAN}╭──────────────────────────────────────────╮${C_RESET}"
    echo -e "${C_CYAN}│${C_RESET}  ${C_BOLD}RousWay · Distribución de teclado${C_RESET}        ${C_CYAN}│${C_RESET}"
    echo -e "${C_CYAN}╰──────────────────────────────────────────╯${C_RESET}"
    echo ""
    echo -e "   Actual: ${C_PINK}${icon_cur}  ${name_cur}${C_RESET}"
    echo ""
    echo -e "   ${C_CYAN}[1]${C_RESET}  󰌌  English (US)"
    echo -e "   ${C_CYAN}[2]${C_RESET}  󰌌  Español (Latinoamérica)"
    echo ""
    echo -e "   ${C_DIM}q / Esc  →  salir${C_RESET}"
    echo ""
    echo -ne "   ${C_BOLD}➜  Elige:${C_RESET} "
}

draw

# Leer un solo carácter (Esc = salir)
IFS= read -rsn1 key

# Detectar Esc (bash: Esc solo = \e)
if [[ "$key" == $'\e' ]]; then
    IFS= read -rsn1 -t 0.05 rest
    if [[ -z "$rest" ]]; then
        echo ""
        echo -e "   ${C_DIM}Saliendo...${C_RESET}"
        sleep 0.3
        exit 0
    fi
    echo ""
    sleep 0.3
    exit 0
fi

echo "$key"

case "$key" in
    1)
        LAYOUT="us"
        NAME="English (US)"
        ;;
    2)
        LAYOUT="latam"
        NAME="Español (Latinoamérica)"
        ;;
    q|Q)
        echo -e "   ${C_DIM}Saliendo...${C_RESET}"
        sleep 0.5
        exit 0
        ;;
    *)
        echo -e "   ${C_PINK}Opción no válida.${C_RESET}"
        sleep 1
        exit 1
        ;;
esac

# 1. Aplicar cambio inmediato en Sway
swaymsg input type:keyboard xkb_layout "$LAYOUT"

# 2. Persistir el cambio creando/sobrescribiendo el archivo de config
#    que Sway incluirá al arrancar.
echo "input type:keyboard {" > "$CONF_FILE"
echo "    xkb_layout $LAYOUT" >> "$CONF_FILE"
echo "}" >> "$CONF_FILE"

echo -e "   ${C_PINK}✅ Layout cambiado a: ${NAME}${C_RESET}"
sleep 1
