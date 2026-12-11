#!/usr/bin/env bash
# lanzar-fase.sh — el LANZADOR: limpia el panel del generador y le entrega
# la orden de atender la fase <id>. No lleva contexto: el generador lee todo del repositorio.
# Uso:  bash orquestacion/lanzar-fase.sh <id> [normal|retomar]
#   normal  (defecto): el generador escribe el prompt, limpia al ejecutor y se lo entrega.
#   retomar: la fase YA está en marcha en el panel del ejecutor (p. ej. el humano atendió un
#            diálogo de permiso tras un freno); el generador NO limpia ni entrega prompt: solo
#            atiende lo que queda y registra. Así el registro no tiene huecos.
# Origen: guiones de orquestación por paneles del método, tal como se usaban al fundar este repositorio.
set -eu
N="${1:?id de fase, p. ej. F1}"; MODO="${2:-normal}"
case "$MODO" in normal|retomar) ;; *) echo "modo inválido: $MODO (normal|retomar)"; exit 2;; esac
cd "$(dirname "$0")/.."; . orquestacion/config.sh
PANEL_GEN="$(herdr agent get "$AGENTE_GENERADOR" | grep -o '"pane_id":"[^"]*"' | head -1 | cut -d'"' -f4)"
[ -n "$PANEL_GEN" ] || { echo "no encuentro el agente '$AGENTE_GENERADOR' en Herdr"; exit 1; }
[ -f "$PLAN" ] || { echo "no existe el plan $PLAN"; exit 1; }
bash orquestacion/fases.sh lista | grep -qx "$N" || { echo "la fase $N no está en la tabla §5.0 de $PLAN"; exit 1; }

MIN="$(bash orquestacion/fases.sh minutos "$N" || true)"; MIN="${MIN:-$MINUTOS_POR_DEFECTO}"
LIMITE=$(( MIN * FACTOR_HOLGURA ))
PRE="$(bash orquestacion/fases.sh precondicion "$N")"
PREARCH="orquestacion/precondiciones/$N.md"
PRETEXTO="Ninguna precondición humana declara el plan para esta fase."
if [ -n "$PRE" ] && [ "$PRE" != "—" ] && ! printf '%s' "$PRE" | grep -qi "no bloquea"; then
  [ -f "$PREARCH" ] || { echo "FRENO: la fase $N tiene precondición humana «$PRE» y no existe $PREARCH"; exit 5; }
  PRETEXTO="El plan declara la precondición humana «$PRE». El humano la cumplió y dejó la evidencia en \`$PREARCH\`; copia su contenido ÍNTEGRO en el prompt de la fase, en el lugar que la ficha indique (el plan, §2.6, dice qué hace la fase con ella). Contenido:
$(cat "$PREARCH")"
elif [ -f "$PREARCH" ]; then
  # El plan no declara precondición, pero el humano dejó un ajuste tras un freno: se entrega igual.
  PRETEXTO="El plan no declara precondición humana para esta fase, pero el humano dejó un ajuste escrito en \`$PREARCH\`. Aplícalo como ajuste declarado de la fase (el humano lo escribió tras un freno) y copia su contenido ÍNTEGRO en el prompt de la fase. Contenido:
$(cat "$PREARCH")"
fi
mkdir -p "$TMP"
# Temporales por fase:
# este guion, que es código y no modelo, deja la carpeta vacía; el ejecutor y sus subagentes solo crean copias
# dentro con `mktemp -d` y nunca borran. En modo normal se vacía entera; en retomar se conserva.
case "$TEMPORALES" in /tmp/?*) ;; *) echo "TEMPORALES fuera de /tmp: $TEMPORALES"; exit 1;; esac
case "$TEMPORALES" in *..*|*/|"$TMP"|"$TMP"/*) echo "TEMPORALES inválida: $TEMPORALES"; exit 1;; esac
[ "$MODO" = normal ] && rm -rf -- "$TEMPORALES"
mkdir -p "$TEMPORALES/$N"
MODOTXT="NORMAL — escribes el prompt, limpias al ejecutor y se lo entregas."
[ "$MODO" = retomar ] && MODOTXT="RETOMAR — la fase ya está en marcha en el panel del ejecutor; no limpias ni entregas prompt: atiendes lo que queda y registras (ver punto 4)."
python3 - "$N" "$LIMITE" "$PRETEXTO" "$PREARCH" "$MODOTXT" <<'PY'
import os, sys, datetime
n, limite, pretexto, prearch, modotxt = sys.argv[1:6]
cfg = {}
for linea in open("orquestacion/config.sh", encoding="utf-8"):
    if "=" in linea and not linea.lstrip().startswith("#"):
        k, v = linea.split("=", 1); cfg[k.strip()] = os.path.expandvars(v.strip().split("#")[0].strip().strip('"'))
for k in ("PLAN","NOVEDADES","ANALISIS","REGISTRO_PREFIJO","TMP","TEMPORALES"):
    cfg[k] = cfg[k].replace("${TEMA}", cfg["TEMA"]).replace("${VERSION}", cfg["VERSION"])
for k in ("AGENTE_GENERADOR","AGENTE_EJECUTOR"):
    cfg[k] = cfg[k].replace("${PREFIJO}", cfg.get("PREFIJO", ""))
s = open("orquestacion/ORDEN-GENERADOR.md", encoding="utf-8").read()
rep = {"{{N}}": n, "{{LIMITE}}": limite, "{{INICIO}}": datetime.datetime.now().strftime("%Y-%m-%d %H:%M:%S"),
       "{{PLAN}}": cfg["PLAN"], "{{NOVEDADES}}": cfg["NOVEDADES"], "{{ANALISIS}}": cfg["ANALISIS"],
       "{{PLANTILLA}}": cfg["PLANTILLA"], "{{TEMA}}": cfg["TEMA"], "{{VERSION}}": cfg["VERSION"],
       "{{REGISTRO}}": f'{cfg["REGISTRO_PREFIJO"]}-{n}-generador.md', "{{TMP}}": cfg["TMP"],
       "{{EJECUTOR}}": cfg["AGENTE_EJECUTOR"], "{{RAMA}}": cfg["RAMA"], "{{TEMPORALES}}": f'{cfg["TEMPORALES"]}/{n}', "{{PRECONDICION}}": pretexto, "{{MODO}}": modotxt,
       "{{ESFUERZO}}": cfg.get("ESFUERZO_EJECUTOR", "high")}
for k, v in rep.items(): s = s.replace(k, v)
import re
resto = sorted(set(re.findall(r"\{\{[A-Z]+\}\}", s)))
if resto: sys.exit(f"marcadores sin sustituir en la orden: {resto}")
open(f'{cfg["TMP"]}/orden-{n}.md', "w", encoding="utf-8").write(s)
PY
echo "modo $MODO · lanzando $N: riesgo $(bash orquestacion/fases.sh riesgo "$N"), límite ${LIMITE} min (${MIN} × ${FACTOR_HOLGURA}), panel $PANEL_GEN"
herdr pane run "$PANEL_GEN" "/clear"
sleep 4
herdr agent prompt "$AGENTE_GENERADOR" "$(cat "$TMP/orden-$N.md")" --wait --timeout 20000 >/dev/null 2>&1 || true
echo "orden entregada; el generador está trabajando. Para observar: herdr agent read $AGENTE_GENERADOR --lines 60"
