#!/bin/bash
set -euo pipefail
USUARIO="devops-deploy"
GRUPO="deploy-team"
APP_DIR="/opt/deploy-app"
REPORTE="$HOME/devops-TP02/reporte-permisos.txt"
log() { echo "$1" | tee -a "$REPORTE"; }
ok()  { echo "  [OK]  $1" | tee -a "$REPORTE"; }
fail(){ echo " [FAIL] $1" | tee -a "$REPORTE"; }
> "$REPORTE"
log "============================================"
log "  AUDITORÍA DE PERMISOS — $(date)"
log "============================================"
if id "$USUARIO" &>/dev/null; then ok "Usuario '$USUARIO' existe"; else fail "Usuario '$USUARIO' no encontrado"; fi
check_perm() {
    local ruta="$1"
    local esperado="$2"
    local actual=$(stat -c "%a" "$ruta" 2>/dev/null || echo "error")
    [ "$actual" = "$esperado" ] && ok "$ruta -> $actual" || fail "$ruta -> $actual"
}
check_perm "$APP_DIR/scripts" "750"
check_perm "$APP_DIR/logs" "770"
check_perm "$APP_DIR/config" "750"
if sudo -u "$USUARIO" cat "$APP_DIR/config/app.conf" &>/dev/null; then ok "Puede LEER config"; else fail "No puede leer config"; fi
if sudo -u "$USUARIO" bash -c "echo test >> $APP_DIR/config/app.conf" 2>/dev/null; then fail "Vulnerabilidad: PUEDE escribir config"; else ok "No puede ESCRIBIR config (correcto)"; fi
log "============================================"
