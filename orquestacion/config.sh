# config.sh — parámetros de la orquestación del plan en curso. Lo leen los guiones. Lo escribe el humano.
# ⚠️ Solo asignaciones CLAVE="valor": lanzar-fase.sh lo relee con Python, sin ejecutar bash.
# Para cada plan nuevo se cambian TEMA, VERSION y ANALISIS, en la precondición de su primera fase (P-F1).
TEMA="CAMBIAR"
VERSION="V1"
PLAN="implementaciones/Plan-${TEMA}-${VERSION}.md"
NOVEDADES="novedades/novedades-${TEMA}-${VERSION}.md"
ANALISIS="analisis/Analisis-CAMBIAR-V1.md"
PLANTILLA="orquestacion/PLANTILLA-EJECUTOR.md"
REGISTRO_PREFIJO="prompts/ejecuciones/Plan-${TEMA}-${VERSION}"     # + -<fase>-generador.md
FACTOR_HOLGURA=12         # límite de inactividad = duración declarada × factor
MINUTOS_POR_DEFECTO=10
TMP="/tmp/orq-${TEMA}"
TEMPORALES="/tmp/orq-${TEMA}-temporales"     # copias desechables por fase: las crea y vacía lanzar-fase.sh; el modelo nunca borra
AGENTE_GENERADOR="init-generador"     # nombre del agente en Herdr; cámbialo si otro repositorio de la máquina usa el mismo
AGENTE_EJECUTOR="init-ejecutor"
MODELO_GENERADOR="opus"       # modelo y esfuerzo con que armar-paneles.sh arranca cada agente; una variable de entorno con el mismo nombre manda
ESFUERZO_GENERADOR="high"
MODELO_EJECUTOR="sonnet"
ESFUERZO_EJECUTOR="high"
RAMA="main"
PATRON_FASE="F[0-9]+"     # forma de los ids en la tabla §5.0 del plan (fases.sh)
