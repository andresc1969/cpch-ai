#!/usr/bin/env bash
# aplicar-config.sh — lleva a cada revisor su modelo y su esfuerzo de orquestacion/config.sh: MODELO_REVISOR_DIFF y
# ESFUERZO_REVISOR_DIFF al revisor de código (revisor-diff); MODELO_REVISOR_PLAN y ESFUERZO_REVISOR_PLAN al de planes (revisor-plan).
# Un subagente declara su modelo en la cabecera de su archivo de .claude/agents/ y no puede leer config.sh: este guion escribe
# ahí las líneas `model:` y `effort:`. Lo corre el humano después de cambiar esas claves, y commitea el resultado.
#   bash orquestacion/aplicar-config.sh              escribe lo que haga falta y dice qué cambió
#   bash orquestacion/aplicar-config.sh --comprobar  no escribe; sale 1 si un revisor no coincide con config.sh
# Sale 1, sin escribir, si el modelo del revisor de código es el mismo que el del ejecutor: esa revisión exige un modelo distinto.
set -u
cd "$(dirname "$0")/.." || exit 1
# shellcheck disable=SC1091
. orquestacion/config.sh || { echo "aplicar-config: no se pudo leer orquestacion/config.sh" >&2; exit 1; }
MODO="${1:-escribir}"
case "$MODO" in escribir|--comprobar) ;; *) echo "uso: aplicar-config.sh [--comprobar]" >&2; exit 2 ;; esac
for k in MODELO_REVISOR_DIFF ESFUERZO_REVISOR_DIFF MODELO_REVISOR_PLAN ESFUERZO_REVISOR_PLAN; do
  [ -n "${!k:-}" ] || { echo "aplicar-config: falta $k en orquestacion/config.sh" >&2; exit 1; }
done
[ "$MODELO_REVISOR_DIFF" != "${MODELO_EJECUTOR:-}" ] \
  || { echo "aplicar-config: MODELO_REVISOR_DIFF y MODELO_EJECUTOR son el mismo ($MODELO_REVISOR_DIFF); la revisión del código exige un modelo distinto del que ejecuta" >&2; exit 1; }
python3 - "$MODO" .claude/agents/revisor-diff.md "$MODELO_REVISOR_DIFF" "$ESFUERZO_REVISOR_DIFF" \
                  .claude/agents/revisor-plan.md "$MODELO_REVISOR_PLAN" "$ESFUERZO_REVISOR_PLAN" <<'PY'
import re, sys
modo, *resto = sys.argv[1:]
pendientes = []
for ruta, modelo, esfuerzo in zip(resto[0::3], resto[1::3], resto[2::3]):
    try:
        texto = open(ruta, encoding="utf-8").read()
    except OSError as e:
        sys.exit(f"aplicar-config: no se pudo leer {ruta}: {e}")
    partes = texto.split("---\n", 2)
    if len(partes) != 3 or partes[0] != "":
        sys.exit(f"aplicar-config: {ruta} no tiene cabecera entre líneas ---")
    nueva = partes[1]
    for clave, valor in (("model", modelo), ("effort", esfuerzo)):
        patron = rf"(?m)^{clave}:.*$"
        if len(re.findall(patron, nueva)) != 1:
            sys.exit(f"aplicar-config: {ruta} no tiene exactamente una línea «{clave}:» en su cabecera")
        nueva = re.sub(patron, lambda _m, c=clave, v=valor: f"{c}: {v}", nueva)
    if nueva == partes[1]:
        print(f"  igual     {ruta} ({modelo}, {esfuerzo})")
    else:
        pendientes.append((ruta, "---\n" + nueva + "---\n" + partes[2], modelo, esfuerzo))
for ruta, contenido, modelo, esfuerzo in pendientes:   # se escribe solo si todos los archivos se pudieron leer
    if modo == "--comprobar":
        print(f"  DISTINTO  {ruta}: config.sh dice {modelo}, {esfuerzo}")
    else:
        open(ruta, "w", encoding="utf-8").write(contenido)
        print(f"  escrito   {ruta} ({modelo}, {esfuerzo})")
if pendientes and modo == "--comprobar":
    sys.exit(1)
if pendientes:
    print("Revisa el cambio con git diff y commitéalo.")
PY
