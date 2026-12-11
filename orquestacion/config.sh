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
PREFIJO="init"     # prefijo de los agentes de este repositorio en Herdr. Cámbialo en cada repositorio: dos de la misma máquina no pueden compartirlo
AGENTE_GENERADOR="${PREFIJO}-generador"
AGENTE_EJECUTOR="${PREFIJO}-ejecutor"
# Modelo y esfuerzo de cada rol. Analista y planificador: los usa abrir-sesion.sh al abrir su sesión. Generador y ejecutor: los usa
# armar-paneles.sh al arrancarlos. En los cuatro, una variable de entorno con el mismo nombre manda. Revisores (el de código es revisor-diff; el de planes, revisor-plan): aplicar-config.sh los escribe en
# .claude/agents/. Quien revisa usa un modelo distinto y superior al del rol que revisa: el revisor de código y el generador, sobre
# el ejecutor; el revisor de planes, sobre el planificador. Los guiones lo comprueban con JERARQUIA_MODELOS.
JERARQUIA_MODELOS="haiku sonnet opus fable"     # de menor a mayor; un modelo que no esté en la lista no pasa la comprobación
MODELO_ANALISTA="opus"
ESFUERZO_ANALISTA="high"
MODELO_PLANIFICADOR="opus"
ESFUERZO_PLANIFICADOR="high"
MODELO_GENERADOR="opus"
ESFUERZO_GENERADOR="high"
MODELO_EJECUTOR="sonnet"
ESFUERZO_EJECUTOR="high"
MODELO_REVISOR_DIFF="opus"
ESFUERZO_REVISOR_DIFF="high"
MODELO_REVISOR_PLAN="fable"
ESFUERZO_REVISOR_PLAN="high"
RAMA="main"
PATRON_FASE="F[0-9]+"     # forma de los ids en la tabla §5.0 del plan (fases.sh)
