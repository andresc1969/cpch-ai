#!/usr/bin/env bash
# armar-paneles.sh — arma los dos paneles inferiores del espacio de Herdr en el que se corre y arranca en ellos el ejecutor
# (abajo a la izquierda) y el generador (abajo a la derecha), con su modelo, su esfuerzo, modo automático y Remote Control.
# Lo corre el humano, desde el shell del espacio (el panel de arriba), dentro del repositorio:
#   bash orquestacion/armar-paneles.sh            nombres de orquestacion/config.sh (salen de PREFIJO)
#   bash orquestacion/armar-paneles.sh <prefijo>  nombres <prefijo>-ejecutor y <prefijo>-generador
# Modelo y esfuerzo de cada agente: la variable de entorno si existe; si no, la clave de orquestacion/config.sh; si no, el
#   valor por defecto. Claves: MODELO_GENERADOR (opus), ESFUERZO_GENERADOR (high), MODELO_EJECUTOR (sonnet),
#   ESFUERZO_EJECUTOR (high). Se pasan al lanzar: no cambian los predeterminados de la cuenta.
# Antes de crear nada comprueba que hay herdr, que está en un repositorio git, que el revisor de código y el generador usan un
#   modelo superior al del ejecutor, que los revisores de .claude/agents/ tienen el modelo de config.sh, que ningún agente con esos nombres existe y
#   que corre dentro de un panel de Herdr. Todo error dice qué pasó y qué quedó creado, y sale distinto de 0.
# No crea el espacio de Herdr ni cierra agentes viejos: si un nombre ya existe, se detiene y lo dice.
set -u
H="${HERDR:-herdr}"
fallar() { echo "armar-paneles: $*" >&2; exit 1; }
id_pane() { grep -o '"pane_id":"[^"]*"' | cut -d'"' -f4; }

command -v "$H" >/dev/null 2>&1 || fallar "no encuentro herdr"
RAIZ="$(git rev-parse --show-toplevel 2>/dev/null)" || fallar "no estás dentro de un repositorio git"
CFG="$RAIZ/orquestacion/config.sh"
# config.sh trae solo asignaciones: se carga en un subshell para que valores como "${PREFIJO}-ejecutor" lleguen resueltos.
leer() { [ -f "$CFG" ] && ( unset "$1"; . "$CFG" >/dev/null 2>&1; printf '%s' "${!1:-}" ); }
if [ $# -ge 1 ]; then EJE="$1-ejecutor"; GEN="$1-generador"; else EJE="$(leer AGENTE_EJECUTOR)"; GEN="$(leer AGENTE_GENERADOR)"; fi
[ -n "$EJE" ] && [ -n "$GEN" ] || fallar "sin nombres de agente: pasa un prefijo (bash orquestacion/armar-paneles.sh miproyecto) o define AGENTE_EJECUTOR y AGENTE_GENERADOR o PREFIJO en $CFG"
MG="${MODELO_GENERADOR:-$(leer MODELO_GENERADOR)}";     MG="${MG:-opus}"
EG="${ESFUERZO_GENERADOR:-$(leer ESFUERZO_GENERADOR)}"; EG="${EG:-high}"
ME="${MODELO_EJECUTOR:-$(leer MODELO_EJECUTOR)}";       ME="${ME:-sonnet}"
EE="${ESFUERZO_EJECUTOR:-$(leer ESFUERZO_EJECUTOR)}";   EE="${EE:-high}"
JER="$(leer JERARQUIA_MODELOS)"; MR="$(leer MODELO_REVISOR_DIFF)"
rango() { local i=0 m; for m in $JER; do i=$((i+1)); [ "$m" = "$1" ] && { echo "$i"; return; }; done; echo 0; }
supera() {  # $1 quién revisa, $2 su modelo, $3 a quién revisa, $4 su modelo
  [ "$(rango "$2")" -gt 0 ] || fallar "el modelo «$2» del $1 no está en JERARQUIA_MODELOS de $CFG. No se creó nada."
  [ "$(rango "$4")" -gt 0 ] || fallar "el modelo «$4» del $3 no está en JERARQUIA_MODELOS de $CFG. No se creó nada."
  [ "$(rango "$2")" -gt "$(rango "$4")" ] || fallar "el $1 ($2) tiene que usar un modelo superior al del $3 ($4): cambia uno de los dos en $CFG. No se creó nada."
}
if [ -n "$JER" ]; then
  [ -n "$MR" ] && supera "revisor de código" "$MR" "ejecutor" "$ME"
  supera "generador" "$MG" "ejecutor" "$ME"
fi
if [ -f "$RAIZ/orquestacion/aplicar-config.sh" ]; then
  S="$(bash "$RAIZ/orquestacion/aplicar-config.sh" --comprobar 2>&1)" || fallar "los revisores no coinciden con $CFG:
$S
Corre «bash orquestacion/aplicar-config.sh», commitea y repite. No se creó nada."
fi

LISTA="$("$H" agent list 2>&1)" || fallar "herdr agent list falló: $LISTA"
for n in "$EJE" "$GEN"; do
  printf '%s' "$LISTA" | grep -q "\"name\":\"$n\"" && fallar "ya existe un agente «$n»: cierra su panel (o el espacio viejo) y repite. No se creó nada."
done
P1="$("$H" pane current 2>/dev/null | id_pane | head -1)"
[ -n "$P1" ] || fallar "no estoy en un panel de Herdr. No se creó nada."

partir() {  # $1 panel, $2 dirección → imprime el panel nuevo
  local s; s="$("$H" pane split "$1" --direction "$2" --cwd "$RAIZ" --no-focus 2>&1)" || { echo "pane split $1 $2: $s" >&2; return 1; }
  printf '%s' "$s" | id_pane | grep -vxF "$1" | head -1
}
P2="$(partir "$P1" down)" && [ -n "$P2" ] || fallar "no pude partir $P1 hacia abajo"
P3="$(partir "$P2" right)" && [ -n "$P3" ] || fallar "no pude partir $P2 a la derecha (quedó creado el panel $P2)"

arrancar() {  # $1 nombre, $2 panel, $3 modelo, $4 esfuerzo
  local s rc i
  s="$("$H" agent start "$1" --kind claude --pane "$2" --timeout 120000 -- --model "$3" --effort "$4" --permission-mode auto --remote-control "$1" 2>&1)"; rc=$?
  if [ "$rc" -eq 0 ]; then echo "listo: $1 en $2 ($3, $4, auto, remote control)"; return; fi
  if printf '%s' "$s" | grep -q 'agent_not_ready'; then
    echo "$1: acepta «trust this folder» en el panel $2; espero hasta 10 min…"
    for i in $(seq 120); do
      sleep 5
      "$H" agent get "$1" 2>/dev/null | grep -q '"agent_status":"idle"' && { echo "listo: $1 en $2 ($3, $4, auto, remote control)"; return; }
    done
    fallar "$1 no quedó listo en 10 min"
  fi
  fallar "herdr agent start $1 salió $rc: $s"
}
arrancar "$EJE" "$P2" "$ME" "$EE"
arrancar "$GEN" "$P3" "$MG" "$EG"
