#!/usr/bin/env bash
# Hook Stop: verificación determinista al cerrar el turno.
#   Corre la orden COMANDO_SUITE de orquestacion/proyecto.sh (la suite entera del proyecto) y exige que salga 0.
#   Sin código todavía (ninguna ruta de RUTAS_DE_CODIGO tiene archivos) no hay nada que verificar: sale 0.
#   Con código y sin COMANDO_SUITE, el cierre NO está en verde: un proyecto con código y sin pruebas no pasa.
# Anti-bucle: si stop_hook_active, reporta lo que falle y sale 0.
# Caché: si las rutas de código están byte a byte como en el último cierre verde, no repite la verificación. La huella es la
#   ruta y el contenido de cada archivo, versionado o nuevo no ignorado: un commit que no cambia contenido no la cambia. Un
#   cierre rojo nunca se guarda, y la caché se guarda solo si la huella no cambió mientras se verificaba.
# Candado: una sola verificación a la vez por repositorio; quien espera vuelve a mirar la caché.
# Modo a mano: `bash .claude/hooks/verificar-cierre.sh --guardar <archivo>` corre la suite siempre (sin mirar la caché),
#   muestra y guarda su salida en <archivo>, sale 0 solo en verde y, en verde, deja la caché: el cierre de turno siguiente
#   no la repite sobre el mismo código. Es la forma de correr la suite para la evidencia de una fase.
export PATH=/usr/local/bin:/usr/bin:/bin:$PATH
export PYTHONDONTWRITEBYTECODE=1
GUARDAR=""
if [ "${1:-}" = "--guardar" ]; then
  GUARDAR="${2:?uso: verificar-cierre.sh --guardar <archivo>}"
  case "$GUARDAR" in /*) ;; *) GUARDAR="$PWD/$GUARDAR" ;; esac
fi
RAIZ="${CLAUDE_PROJECT_DIR:-$(pwd)}"
cd "$RAIZ" 2>/dev/null || { echo "verificar-cierre: NO SE PUDO VERIFICAR — no se pudo entrar a $RAIZ." >&2; exit 2; }
if [ -n "$GUARDAR" ]; then ENTRADA="{}"; else ENTRADA=$(cat); fi
[ -f orquestacion/proyecto.sh ] || { echo "verificar-cierre: falta orquestacion/proyecto.sh; el hook no puede saber qué verificar." >&2; exit 2; }
# shellcheck disable=SC1091
. orquestacion/proyecto.sh || { echo "verificar-cierre: orquestacion/proyecto.sh no se pudo leer." >&2; exit 2; }
ACTIVO=false
if command -v python3 >/dev/null 2>&1; then
  ACTIVO=$(printf '%s' "$ENTRADA" | python3 -c 'import sys, json; print(str(json.load(sys.stdin).get("stop_hook_active", False)).lower())' 2>/dev/null || echo false)
fi

# ¿Hay código? Cuenta los archivos, versionados o nuevos no ignorados, bajo RUTAS_DE_CODIGO.
hay_codigo() {
  [ -n "${RUTAS_DE_CODIGO:-}" ] || return 1
  git rev-parse --is-inside-work-tree >/dev/null 2>&1 || return 1
  # shellcheck disable=SC2086
  [ -n "$( { git ls-files -- $RUTAS_DE_CODIGO; git ls-files --others --exclude-standard -- $RUTAS_DE_CODIGO; } 2>/dev/null | head -1)" ]
}
if ! hay_codigo; then
  [ -n "$GUARDAR" ] && mkdir -p "$(dirname "$GUARDAR")" && echo "verificar-cierre: no hay código bajo RUTAS_DE_CODIGO; no hay suite que correr." | tee "$GUARDAR"
  exit 0
fi

salir_rojo() {
  { echo "verificar-cierre: el cierre de turno NO está en verde:"; printf '%s\n' "$1"
    echo "Corrige y vuelve a cerrar. Los hooks no se rodean: si crees que el hook está mal, reporta y detente."; } >&2
  [ -n "$GUARDAR" ] && exit 1
  [ "$ACTIVO" = "true" ] && exit 0
  exit 2
}

[ -n "${COMANDO_SUITE:-}" ] || salir_rojo "[pruebas] hay código bajo «$RUTAS_DE_CODIGO» y orquestacion/proyecto.sh no define COMANDO_SUITE. La escribe el humano."

huella() {
  # shellcheck disable=SC2086
  git ls-files -z --cached --others --exclude-standard -- $RUTAS_DE_CODIGO 2>/dev/null | xargs -0 -r sha256sum 2>/dev/null \
    | sha256sum | cut -d' ' -f1
}
BASE="/tmp/verificar-cierre-$(printf '%s' "$RAIZ" | sha256sum | cut -c1-12)"
CACHE="$BASE.ok"
HUELLA=$(huella)
[ -z "$GUARDAR" ] && [ -n "$HUELLA" ] && [ -f "$CACHE" ] && [ "$(cat "$CACHE" 2>/dev/null)" = "$HUELLA" ] && exit 0

if command -v flock >/dev/null 2>&1; then
  exec 9>"$BASE.lock"
  flock 9
  HUELLA=$(huella)
  [ -z "$GUARDAR" ] && [ -n "$HUELLA" ] && [ -f "$CACHE" ] && [ "$(cat "$CACHE" 2>/dev/null)" = "$HUELLA" ] && exit 0
fi

TMP=$(mktemp)
trap 'rm -f "$TMP"' EXIT
bash -c "$COMANDO_SUITE" >"$TMP" 2>&1 9>&-; RC=$?
if [ -n "$GUARDAR" ]; then mkdir -p "$(dirname "$GUARDAR")" && cp "$TMP" "$GUARDAR"; cat "$TMP"; fi
if [ "$RC" -ne 0 ]; then
  salir_rojo "[pruebas] la suite no salió 0 ($COMANDO_SUITE). Últimas líneas:
$(tail -40 "$TMP")"
fi
[ -s "$TMP" ] || salir_rojo "[pruebas] la suite salió 0 sin imprimir nada: un chequeo que no arrancó no cuenta como pasado."
[ -n "$HUELLA" ] && [ "$(huella)" = "$HUELLA" ] && printf '%s' "$HUELLA" > "$CACHE"
exit 0
