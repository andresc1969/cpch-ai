#!/usr/bin/env bash
# esperar.sh — espera a que un agente de Herdr deje de trabajar y devuelve su salida reciente.
#
# Uso:  bash orquestacion/esperar.sh <agente> [segundos_max_esta_llamada=540] [lineas=400]
# Sale con:
#   0  el agente quedó idle/done/blocked  → imprime "ESTADO=<estado>" y luego su salida reciente
#   4  sigue working al vencer el tope de ESTA llamada → imprime "SIGUE-TRABAJANDO" (volver a llamar)
#   1  error de Herdr
#
# Por qué existe: (a) leer justo después de un prompt llega antes del repintado (T1.c, T1.e);
# (b) el Bash de Claude Code tiene tope por llamada, así que la espera larga se hace a trozos.
# Origen: guiones de orquestación por paneles del método, tal como se usaban al fundar este repositorio.
set -u
AG="${1:?agente}"; MAX="${2:-540}"; N="${3:-400}"
fin=$(( $(date +%s) + MAX ))

estado_de() { printf '%s' "$1" | grep -o '"agent_status":"[a-z]*"' | head -1 | cut -d'"' -f4; }
terminado() { case "$1" in idle|done|blocked) return 0;; esac; return 1; }

while :; do
  resto=$(( fin - $(date +%s) ))
  if [ "$resto" -le 0 ]; then echo "SIGUE-TRABAJANDO"; exit 4; fi
  t=$(( resto < 60 ? resto : 60 ))
  salida="$(herdr agent wait "$AG" --timeout $(( t * 1000 )) 2>&1)"
  estado="$(estado_de "$salida")"
  if [ -z "$estado" ]; then
    estado="$(estado_de "$(herdr agent get "$AG" 2>&1)")"
  fi
  if [ -z "$estado" ]; then echo "ERROR: no pude leer el estado de $AG"; printf '%s\n' "$salida"; exit 1; fi
  if terminado "$estado"; then
    echo "ESTADO=$estado"
    herdr agent read "$AG" --source recent-unwrapped --lines "$N"
    exit 0
  fi
done
