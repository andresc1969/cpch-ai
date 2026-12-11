#!/usr/bin/env bash
# abrir-sesion.sh — abre Claude Code en la raíz del repositorio para una sesión de análisis o de plan, con el modelo y el
# esfuerzo que orquestacion/config.sh da a ese rol. Lo corre el humano, en la terminal donde va a trabajar:
#   bash orquestacion/abrir-sesion.sh analista        MODELO_ANALISTA y ESFUERZO_ANALISTA
#   bash orquestacion/abrir-sesion.sh planificador    MODELO_PLANIFICADOR y ESFUERZO_PLANIFICADOR
# El planificador tiene que usar un modelo inferior al de su revisor (MODELO_REVISOR_PLAN), según JERARQUIA_MODELOS.
# Una variable de entorno con el mismo nombre manda sobre config.sh. Lo que se escriba después del rol pasa tal cual a claude.
# Solo fija el modelo y el esfuerzo de la sesión, sin cambiar los predeterminados de la cuenta: el rol lo da el prompt que
# pegues, y el modo de permisos es el habitual.
set -u
C="${CLAUDE:-claude}"
fallar() { echo "abrir-sesion: $*" >&2; exit 1; }
cd "$(dirname "$0")/.." || fallar "no pude entrar a la raíz del repositorio"
CFG="orquestacion/config.sh"
[ -f "$CFG" ] || fallar "falta $CFG"
case "${1:-}" in
  analista)     R=ANALISTA ;;
  planificador) R=PLANIFICADOR ;;
  *) echo "uso: bash orquestacion/abrir-sesion.sh analista|planificador [opciones de claude]" >&2; exit 2 ;;
esac
shift
# config.sh trae solo asignaciones: se carga en un subshell y se lee la clave pedida.
leer() { ( unset "$1"; . "$CFG" >/dev/null 2>&1; printf '%s' "${!1:-}" ); }
KM="MODELO_$R"; KE="ESFUERZO_$R"
M="${!KM:-$(leer "$KM")}"; E="${!KE:-$(leer "$KE")}"
[ -n "$M" ] || fallar "falta $KM en $CFG"
[ -n "$E" ] || fallar "falta $KE en $CFG"
if [ "$R" = PLANIFICADOR ]; then
  JER="$(leer JERARQUIA_MODELOS)"; MRP="$(leer MODELO_REVISOR_PLAN)"
  rango() { local i=0 m; for m in $JER; do i=$((i+1)); [ "$m" = "$1" ] && { echo "$i"; return; }; done; echo 0; }
  if [ -n "$JER" ] && [ -n "$MRP" ]; then
    [ "$(rango "$M")" -gt 0 ] || fallar "el modelo «$M» del planificador no está en JERARQUIA_MODELOS de $CFG"
    [ "$(rango "$MRP")" -gt "$(rango "$M")" ] \
      || fallar "el revisor de planes ($MRP) tiene que usar un modelo superior al del planificador ($M): cambia uno de los dos en $CFG"
  fi
fi
command -v "$C" >/dev/null 2>&1 || fallar "no encuentro claude"
echo "abrir-sesion: $(printf '%s' "$R" | tr '[:upper:]' '[:lower:]') · modelo $M · esfuerzo $E · $(pwd)"
exec "$C" --model "$M" --effort "$E" "$@"
