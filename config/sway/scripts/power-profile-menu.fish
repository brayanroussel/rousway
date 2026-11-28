#!/usr/bin/env fish
# Selector de perfil de energía para RousWay

set profiles performance balanced power-saver
set current (powerprofilesctl get)

clear
echo "╭──────────────────────────────────────╮"
echo "│   PERFIL DE ENERGÍA ACTUAL: $current"
echo "╰──────────────────────────────────────╯"
echo ""
echo "   [1]  performance   (máximo rendimiento)"
echo "   [2]  balanced      (equilibrado)"
echo "   [3]  power-saver   (ahorro de batería)"
echo ""
read -P "Elige (1-3) o 'q' para salir: " choice

switch $choice
    case 1
        powerprofilesctl set performance
        echo "✅ Perfil cambiado a: performance"
    case 2
        powerprofilesctl set balanced
        echo "✅ Perfil cambiado a: balanced"
    case 3
        powerprofilesctl set power-saver
        echo "✅ Perfil cambiado a: power-saver"
    case q Q ""
        echo "Saliendo..."
    case '*'
        echo "Opción no válida."
end

sleep 1
