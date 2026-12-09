#!/usr/bin/env bash
# fases.sh — lee la tabla §5.0 del plan. Uso:
#   bash orquestacion/fases.sh lista                → ids en orden (F1 … F14; patrón PATRON_FASE de config.sh)
#   bash orquestacion/fases.sh minutos <id>         → duración declarada (el mayor número de la celda: techo si lo hay)
#   bash orquestacion/fases.sh precondicion <id>    → texto de la columna Precondición ("—" si no hay)
#   bash orquestacion/fases.sh riesgo <id>
# Origen: guiones de orquestación por paneles del método, tal como se usaban al fundar este repositorio.
set -eu
cd "$(dirname "$0")/.."; . orquestacion/config.sh
fila() { awk -F'|' -v f="$1" '{id=$2; gsub(/^ +| +$/,"",id)} id==f && NF>=9 && $4 ~ /MEDIO|ALTO|BAJO/ {print; exit}' "$PLAN"; }
case "${1:?}" in
  lista)        awk -F'|' -v pat="^ ${PATRON_FASE:-B[0-9]+[.][0-9]+} $" 'NF>=9 && $2 ~ pat && $4 ~ /MEDIO|ALTO|BAJO/ {id=$2; gsub(/ /,"",id); print id}' "$PLAN" ;;
  minutos)      fila "$2" | awk -F'|' '{print $5}' | grep -oE '[0-9]+' | sort -n | tail -1 ;;
  precondicion) fila "$2" | awk -F'|' '{p=$7; gsub(/^ +| +$/,"",p); gsub(/\*/,"",p); print p}' ;;
  riesgo)       fila "$2" | awk -F'|' '{r=$4; gsub(/^ +| +$/,"",r); gsub(/\*/,"",r); print r}' ;;
  *) echo "uso: fases.sh lista|minutos|precondicion|riesgo [id]"; exit 2 ;;
esac
