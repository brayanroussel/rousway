#!/usr/bin/env bash
# ──────────────────────────────────────────────
#   RousWay · Selector de perfil de energía
# ──────────────────────────────────────────────

current=$(powerprofilesctl get)

# Colores ANSI
C_CYAN="\033[38;5;45m"
C_PINK="\033[38;5;211m"
C_DIM="\033[2m"
C_BOLD="\033[1m"
C_RESET="\033[0m"

# Iconos según perfil actual
case "$current" in
    performance)   icon_cur="󰓅" ;;
    balanced)      icon_cur="󰾅" ;;
    power-saver)   icon_cur="󰌪" ;;
    *)             icon_cur="󰂑" ;;
esac

draw() {
    clear
    echo -e "${C_CYAN}╭──────────────────────────────────────────╮${C_RESET}"
    echo -e "${C_CYAN}│${C_RESET}  ${C_BOLD}RousWay · Perfil de energía${C_RESET}                ${C_CYAN}│${C_RESET}"
    echo -e "${C_CYAN}╰──────────────────────────────────────────╯${C_RESET}"
    echo ""
    echo -e "   Actual: ${C_PINK}${icon_cur}  ${current}${C_RESET}"
    echo ""
    echo -e "   ${C_CYAN}[1]${C_RESET}  󰓅  performance   ${C_DIM}(máximo rendimiento)${C_RESET}"
    echo -e "   ${C_CYAN}[2]${C_RESET}  󰾅  balanced      ${C_DIM}(equilibrado)${C_RESET}"
    echo -e "   ${C_CYAN}[3]${C_RESET}  󰌪  power-saver   ${C_DIM}(ahorro de batería)${C_RESET}"
    echo ""
    echo -e "   ${C_DIM}q / Esc  →  salir${C_RESET}"
    echo ""
    echo -ne "   ${C_BOLD}➜  Elige:${C_RESET} "
}

draw

# Leer un solo carácter (Esc = salir)
IFS= read -rsn1 key

# Detectar Esc (bash: Esc solo = \e, o secuencia \e[ ... para flechas)
if [[ "$key" == $'\e' ]]; then
    # Leer resto de secuencia de escape con timeout corto
    IFS= read -rsn1 -t 0.05 rest
    if [[ -z "$rest" ]]; then
        # Era un Esc solito → salir
        echo ""
        echo -e "   ${C_DIM}Saliendo...${C_RESET}"
        sleep 0.3
        exit 0
    fi
    # Era una flecha u otra tecla especial → ignorar
    echo ""
    sleep 0.3
    exit 0
fi

echo "$key"

case "$key" in
    1)
        powerprofilesctl set performance
        echo -e "   ${C_PINK}✅ Perfil cambiado a: performance${C_RESET}"
        ;;
    2)
        powerprofilesctl set balanced
        echo -e "   ${C_PINK}✅ Perfil cambiado a: balanced${C_RESET}"
        ;;
    3)
        powerprofilesctl set power-saver
        echo -e "   ${C_PINK}✅ Perfil cambiado a: power-saver${C_RESET}"
        ;;
    q|Q)
        echo -e "   ${C_DIM}Saliendo...${C_RESET}"
        ;;
    *)
        echo -e "   ${C_PINK}Opción no válida.${C_RESET}"
        ;;
esac

sleep 1
