#!/usr/bin/env bash
# ROUSWAY · Secure Debian Updater
set -u

RED=$'\e[38;5;203m'
GOLD=$'\e[38;5;214m'
DIM=$'\e[38;5;95m'
BOLD=$'\e[1m'
RST=$'\e[0m'

log()  { printf '%s[*]%s %s\n' "$GOLD" "$RST" "$*"; }
ok()   { printf '%s[+]%s %s\n' "$GOLD" "$RST" "$*"; }
warn() { printf '%s[!]%s %s\n' "$RED" "$RST" "$*"; }

pause() {
    printf '\n%sEnter para cerrar...%s ' "$DIM" "$RST"
    read -r _
}

finish() {
    local code=$?
    trap - EXIT INT TERM
    printf '\n%sROUSWAY%s · Sesión finalizada.\n' "$GOLD" "$RST"
    exit "$code"
}

trap finish EXIT
trap 'exit 130' INT TERM

clear
printf '%s' "$RED"
cat <<'ART'
  ____   ___  _   _ ____  _    _   _   _
 |  _ \ / _ \| | | / ___|| |  | | | | | |
 | |_) | | | | | | \___ \| |  | | | | | |
 |  _ <| |_| | |_| |___) | |__| |_| | | |
 |_| \_\\___/ \___/|____/|_____\___/  |_|
ART
printf '%s' "$RST"
printf '%sSECURE SYSTEM UPDATER%s\n\n' "$GOLD$BOLD" "$RST"

# 1. Sistema compatible
if [ ! -r /etc/os-release ]; then
    warn "No se pudo identificar el sistema."
    pause
    exit 1
fi

. /etc/os-release

if [ "${ID:-}" != "debian" ] || [ "${VERSION_CODENAME:-}" != "trixie" ]; then
    warn "Este actualizador está diseñado exclusivamente para Debian Trixie."
    pause
    exit 1
fi

ok "Debian Trixie detectado."

# 2. Herramientas necesarias
for cmd in sudo apt-get dpkg fuser; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        warn "Falta la herramienta: $cmd"
        pause
        exit 1
    fi
done

# 3. Autenticación
log "Verificando permisos de administrador..."
if ! sudo -v; then
    warn "Autenticación fallida."
    pause
    exit 1
fi

# 4. Bloqueos APT/DPKG
LOCKS=(
    /var/lib/dpkg/lock-frontend
    /var/lib/dpkg/lock
    /var/cache/apt/archives/lock
    /var/lib/apt/lists/lock
)

for lock in "${LOCKS[@]}"; do
    if sudo fuser -s "$lock" 2>/dev/null; then
        warn "Otro proceso está utilizando APT/DPKG."
        warn "Cierra el gestor de paquetes e inténtalo de nuevo."
        pause
        exit 1
    fi
done

# 5. Comprobar estado de DPKG
log "Comprobando integridad de paquetes..."
AUDIT=$(sudo dpkg --audit 2>&1)

if [ -n "$AUDIT" ]; then
    warn "DPKG detectó problemas pendientes:"
    printf '%s\n' "$AUDIT"
    warn "No se realizará ninguna actualización."
    pause
    exit 1
fi

ok "DPKG está limpio."

# 6. Actualizar índices
printf '\n'
log "Sincronizando repositorios..."
if ! sudo apt-get update; then
    warn "Falló la sincronización. No se instalará nada."
    pause
    exit 1
fi

ok "Repositorios sincronizados."

# 7. Simulación
printf '\n'
log "Simulando actualización..."
printf '%s\n\n' "$DIM" "No se modificará ningún paquete en esta etapa." "$RST"

if ! sudo apt-get -s --no-remove \
    -o Dpkg::Options::=--force-confold \
    -o Dpkg::Options::=--force-confdef \
    full-upgrade; then
    warn "La simulación falló o requiere eliminar paquetes."
    warn "Actualización bloqueada por seguridad."
    pause
    exit 1
fi

# 8. Confirmación final
printf '\n%s%s' "$GOLD" "La simulación terminó correctamente."
printf '%s\n' "$RST"
printf '%sNo se permitirá eliminar paquetes.%s\n' "$DIM" "$RST"
printf '\n'

read -r -p "¿Continuar con la actualización? [s/N]: " answer

case "${answer,,}" in
    s|si|sí|y|yes) ;;
    *)
        warn "Actualización cancelada."
        exit 0
        ;;
esac

# 9. Actualización real
printf '\n'
log "Iniciando actualización protegida..."
printf '%s\n' "$DIM" "Revisa el resumen de APT antes de confirmar." "$RST"

sudo apt-get --no-remove \
    -o Dpkg::Options::=--force-confold \
    -o Dpkg::Options::=--force-confdef \
    full-upgrade

RC=$?

printf '\n'
if [ "$RC" -eq 0 ]; then
    ok "Actualización finalizada correctamente."
else
    warn "APT terminó con código: $RC."
    warn "Revisa el estado de los paquetes antes de volver a intentarlo."
fi

pause
exit "$RC"
