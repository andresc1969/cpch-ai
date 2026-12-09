#!/usr/bin/env bash
# Hook PostToolUse (Edit|Write|MultiEdit): verificación dirigida tras cada edición.
# Corre la orden COMANDO_EDICION de orquestacion/proyecto.sh, con la ruta editada (relativa a la raíz) en la variable
# ARCHIVO. Sirve para lo rápido: compilar, revisar tipos o el formato del archivo que se acaba de tocar.
# Sin COMANDO_EDICION no hace nada. Ningún verificador degrada en silencio: si la orden falla, el hook sale 2 con su salida.
export PATH=/usr/local/bin:/usr/bin:/bin:$PATH
RAIZ="${CLAUDE_PROJECT_DIR:-$(pwd)}"

falla_ruidosa() {
  echo "verificar-edicion: NO SE PUDO VERIFICAR — $1. El hook no da verde sin verificar: reporta y detente." >&2
  exit 2
}

[ -f "$RAIZ/orquestacion/proyecto.sh" ] || falla_ruidosa "falta orquestacion/proyecto.sh"
# shellcheck disable=SC1091
. "$RAIZ/orquestacion/proyecto.sh" || falla_ruidosa "orquestacion/proyecto.sh no se pudo leer"
[ -n "${COMANDO_EDICION:-}" ] || exit 0

command -v python3 >/dev/null 2>&1 || falla_ruidosa "no hay python3"
ENTRADA=$(cat)
RUTA=$(printf '%s' "$ENTRADA" | python3 -c 'import sys, json; print((json.load(sys.stdin).get("tool_input") or {}).get("file_path") or "")' 2>/dev/null) \
  || falla_ruidosa "no se pudo leer el evento"
[ -z "$RUTA" ] && exit 0
REL=$(python3 -c 'import os, sys; print(os.path.relpath(os.path.realpath(sys.argv[1]), os.path.realpath(sys.argv[2])))' "$RUTA" "$RAIZ") \
  || falla_ruidosa "no se pudo resolver la ruta $RUTA"
case "$REL" in ../*) exit 0 ;; esac

if ! SAL=$(cd "$RAIZ" && ARCHIVO="$REL" bash -c "$COMANDO_EDICION" 2>&1); then
  { echo "verificar-edicion: la verificación de $REL FALLÓ — cada estado intermedio tiene que quedar sano."; printf '%s\n' "$SAL" | tail -30; } >&2
  exit 2
fi
exit 0
