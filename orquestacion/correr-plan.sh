#!/usr/bin/env bash
# correr-plan.sh — encadena las fases <desde>..<hasta> (ids de la tabla §5.0) sin pausa humana.
# Uso:  bash orquestacion/correr-plan.sh F1 F5 [retomar]
#   retomar: la PRIMERA fase del rango ya está en marcha en el panel del ejecutor (tras un freno
#            que el humano resolvió); se lanza su generador en modo retomar y las siguientes en normal.
# Por cada fase: precondición humana cumplida (si el plan la declara) → lanzar-fase.sh → esperar al
# generador → «GENERADOR: <id> cerrada.» sigue; cualquier otra cosa detiene el proceso. Los paneles
# nunca se cierran. Cambios ajenos preexistentes (las marcas R6) se toleran; algo NUEVO sin commitear aborta.
# Cierre: la pantalla del generador es la primera fuente; si el humano la desplazó (Claude Code
# muestra «N new message ↓»), el cierre no se ve. Entonces decide el REGISTRO del generador: su última
# fila «Cierre» o «FRENO» (solo si el registro se escribió durante esta fase).
# El registro se lee por intento (el estado se reinicia en cada «## Intento») y un
# generador `blocked` no se confunde con un freno.
# Origen: guiones de orquestación por paneles del método, tal como se usaban al fundar este repositorio.
set -u
D="${1:?fase desde}"; H="${2:?fase hasta}"; PRIMERA_MODO="${3:-normal}"
cd "$(dirname "$0")/.."; . orquestacion/config.sh
mkdir -p "$TMP"; BITACORA="$TMP/correr-plan.log"
marca() { echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" | tee -a "$BITACORA"; }
LISTA="$(bash orquestacion/fases.sh lista)"
SEL="$(printf '%s\n' "$LISTA" | awk -v d="$D" -v h="$H" '$0==d{on=1} on{print} $0==h{exit}')"
[ -n "$SEL" ] && printf '%s\n' "$SEL" | grep -qx "$H" || { echo "rango inválido: $D..$H no está en la tabla del plan en ese orden"; exit 2; }
BASE="$(git status --short | sort)"
marca "=== correr-plan $D..$H · $(git rev-parse --abbrev-ref HEAD) @ $(git rev-parse --short HEAD) · $(printf '%s\n' "$SEL" | wc -l) fases ==="
[ -n "$BASE" ] && marca "cambios preexistentes tolerados: $(printf '%s\n' "$BASE" | wc -l) entradas"
for N in $SEL; do
  NUEVOS="$(comm -13 <(printf '%s\n' "$BASE") <(git status --short | sort))"
  if [ -n "$NUEVOS" ]; then marca "ABORTO antes de $N: cambios nuevos sin commitear:"; printf '%s\n' "$NUEVOS" | tee -a "$BITACORA"; exit 3; fi
  marca "--- FASE $N: lanzando"
  MODO=normal; [ "$N" = "$D" ] && MODO="$PRIMERA_MODO"
  bash orquestacion/lanzar-fase.sh "$N" "$MODO" 2>&1 | tee -a "$BITACORA"; rc=${PIPESTATUS[0]}
  [ $rc -eq 5 ] && { marca "detenido antes de $N: precondición humana pendiente (ver arriba). Reanudar con: bash orquestacion/correr-plan.sh $N $H"; exit 5; }
  [ $rc -ne 0 ] && { marca "el lanzador falló en $N (rc=$rc)"; exit 1; }
  T0=$(date +%s); sleep 25
  REG="${REGISTRO_PREFIJO}-${N}-generador.md"
  MIN="$(bash orquestacion/fases.sh minutos "$N" || true)"; MIN="${MIN:-$MINUTOS_POR_DEFECTO}"
  # Tope absoluto de 6 h, como la orden (P-5); un salto del reloj sin vueltas del lanzador (equipo suspendido) corre el límite lo mismo (P-4).
  FIN_FASE=$(( $(date +%s) + 21600 )); ULT=$(date +%s)
  RESULTADO=""
  while :; do
    AHORA=$(date +%s); SALTO=$(( AHORA - ULT )); ULT=$AHORA
    if [ "$SALTO" -gt 3900 ]; then FIN_FASE=$(( FIN_FASE + SALTO )); marca "$N: el reloj saltó $(( SALTO / 60 )) min sin vueltas del lanzador (equipo suspendido); el límite de la fase se corre lo mismo (P-4)"; fi
    bash orquestacion/esperar.sh "$AGENTE_GENERADOR" 3000 200 > "$TMP/gen-$N.txt"; rc=$?
    if [ $rc -eq 4 ]; then marca "$N: el generador sigue trabajando"; continue; fi
    if [ $rc -ne 0 ]; then marca "error esperando al generador en $N (rc=$rc)"; cat "$TMP/gen-$N.txt" | tee -a "$BITACORA"; exit 1; fi
    if grep -q "GENERADOR: $N cerrada" "$TMP/gen-$N.txt"; then RESULTADO=cerrada; break; fi
    # Un generador `blocked` espera una respuesta del humano en su panel (diálogo de permiso o pregunta).
    # No es freno: ni la pantalla vieja ni el registro de intentos anteriores deciden nada en este estado.
    if head -1 "$TMP/gen-$N.txt" | grep -qx 'ESTADO=blocked'; then
      if [ "$(date +%s)" -ge "$FIN_FASE" ]; then RESULTADO=silencio; break; fi
      marca "$N: el generador está bloqueado esperando una respuesta tuya en su panel; reviso de nuevo en 60 s"
      sleep 60; continue
    fi
    if grep -v '^\s*$' "$TMP/gen-$N.txt" | tail -60 | grep -q "GENERADOR: FRENO"; then RESULTADO=freno; break; fi
    # La pantalla no muestra ni cierre ni freno (p. ej. el panel está desplazado hacia arriba):
    # manda el registro del generador, si lo escribió durante esta fase.
    if [ -f "$REG" ] && [ "$(stat -c %Y "$REG")" -ge "$T0" ]; then
      EST="$(awk -F'|' '/^## Intento/ {e=""} NF>3 && $3 ~ /[Cc]ierre/ {e="cerrada"} NF>3 && $3 ~ /FRENO/ {e="freno"} END{print (e ? e : "?")}' "$REG")"
      if [ "$EST" = cerrada ]; then marca "$N: cierre confirmado por el registro (la pantalla no lo mostraba)"; RESULTADO=cerrada; break; fi
      if [ "$EST" = freno ]; then RESULTADO=freno; break; fi
    fi
    # El generador está idle sin cerrar ni frenar: puede haber delegado una espera a un shell de
    # fondo (su turno termina y vuelve al recibir el aviso). Se le da tiempo hasta el límite de la
    # fase antes de darlo por detenido.
    if [ "$(date +%s)" -ge "$FIN_FASE" ]; then RESULTADO=silencio; break; fi
    marca "$N: generador idle sin cierre ni freno; reviso de nuevo en 60 s"
    sleep 60
  done
  if [ "$RESULTADO" = cerrada ]; then marca "$N cerrada · $(git log --oneline -1)"; continue; fi
  marca "$N NO cerró limpia ($RESULTADO). Últimas líneas del generador:"; grep -v '^\s*$' "$TMP/gen-$N.txt" | tail -25 | tee -a "$BITACORA"
  SIG="$(printf '%s\n' "$LISTA" | awk -v n="$N" '$0==n{getline; print; exit}')"
  if git log -8 --format=%s | grep -q "^$N:"; then
    marca "OJO: ya hay un commit de $N en git log; si la fase quedó cerrada, reanuda desde la siguiente: bash orquestacion/correr-plan.sh ${SIG:-?} $H"
  else
    marca "proceso detenido en $N; los paneles quedan como están. Reanudar (tras resolver): bash orquestacion/correr-plan.sh $N $H   (o, si la fase está en marcha en el panel: … $N $H retomar)"
  fi
  exit 2
done
marca "=== plan completo: $D..$H ==="
# Evidencia ejecutada (CLAUDE.md, «Entrega»): al cerrar la última fase de la tabla, la aceptación solo se ofrece con la evidencia comprobada.
if [ "$H" = "$(printf '%s\n' "$LISTA" | tail -1)" ]; then
  . orquestacion/proyecto.sh
  if [ -n "${COMANDO_EVIDENCIA:-}" ]; then
    bash -c "$COMANDO_EVIDENCIA" 2>&1 | tee -a "$BITACORA"; rc=${PIPESTATUS[0]}
    if [ "$rc" -ne 0 ]; then marca "LA ACEPTACIÓN NO SE OFRECE: la comprobación de evidencia no salió 0 (rc=$rc; ver arriba)"; exit 6; fi
    marca "la evidencia de los criterios está completa: puedes aceptar"
  else
    marca "ANTES DE ACEPTAR: orquestacion/proyecto.sh no define COMANDO_EVIDENCIA. Comprueba a mano la tabla «criterio → orden → archivo» del plan (§4): cada criterio, con su orden corrida y su archivo en disco."
  fi
fi
