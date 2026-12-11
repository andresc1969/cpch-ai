# orquestacion/ — generador-controlador y lanzador

Con esto un plan corre solo, fase por fase, en dos paneles de Herdr: en uno el **generador-controlador**, que escribe el
prompt de cada fase y atiende sus compuertas; en el otro el **ejecutor**, que la implementa. El humano arranca el plan y
entra solo cuando el proceso frena. El régimen está en `CLAUDE.md` («Régimen de orquestación»). **Esta carpeta es del
humano: ninguna fase la edita.**

| Archivo | Qué es |
|---|---|
| `config.sh` | El plan en curso (`TEMA`, `VERSION`, análisis), el factor de holgura, el prefijo de los agentes (`PREFIJO`) y el modelo y el esfuerzo de cada rol. |
| `proyecto.sh` | La orden de pruebas del proyecto y dónde vive su código. La leen los hooks y el lanzador. |
| `abrir-sesion.sh analista\|planificador` | Abre Claude Code para una sesión de análisis o de plan, con el modelo y el esfuerzo que `config.sh` da a ese rol. Lo corre el humano. |
| `armar-paneles.sh [prefijo]` | Parte el panel actual de Herdr en dos más y arranca en ellos el ejecutor y el generador, con los nombres, el modelo y el esfuerzo de `config.sh`. Lo corre el humano. |
| `aplicar-config.sh [--comprobar]` | Escribe en cada revisor de `.claude/agents/` (el de código y el de planes) su modelo y su esfuerzo de `config.sh`. Lo corre el humano después de cambiarlos, y commitea. |
| `fases.sh` | Lee la tabla §5.0 del plan: lista de fases, duración, riesgo, precondición. |
| `lanzar-fase.sh <id> [normal\|retomar]` | Limpia el panel del generador y le entrega la orden de la fase. Sale 5 si la fase tiene precondición y no existe `precondiciones/<id>.md`. |
| `correr-plan.sh <desde> <hasta> [retomar]` | Encadena fases. Se detiene ante todo lo que no sea `GENERADOR: <id> cerrada.` |
| `esperar.sh` | Espera a que un agente de Herdr deje de trabajar y devuelve su salida. |
| `ORDEN-GENERADOR.md` | La orden que recibe el generador al nacer limpio en cada fase. |
| `PLANTILLA-ANALISTA.md` | La forma del prompt de análisis. Se copia entera y se llenan sus huecos. |
| `PLANTILLA-PLANIFICADOR.md` | La forma del prompt de plan. |
| `PLANTILLA-EJECUTOR.md` | La forma del prompt de ejecución. |
| `PERMISOS-GENERADOR.md` | Con qué política contesta el generador un diálogo de permiso del ejecutor. |
| `PRECEDENTES.md` | Casos que ya frenaron una vez y su resolución. El generador los cita en lugar de frenar. |
| `precondiciones/<id>.md` | Precondiciones y dictámenes del humano, por fase. |

## Antes de correr

1. `config.sh` apunta al plan: `TEMA`, `VERSION` y `ANALISIS`. El plan está commiteado y su tabla §5.0 tiene las columnas
   de `docs/INSTRUCCIONES.md` (§9.1). Comprobación: `bash orquestacion/fases.sh lista` imprime las fases en orden.
2. Los dos agentes existen en Herdr, con los nombres de `AGENTE_GENERADOR` y `AGENTE_EJECUTOR` de `config.sh`. Se arman
   con `bash orquestacion/armar-paneles.sh`, desde el shell de un espacio de Herdr y dentro de este repositorio: deja el
   ejecutor abajo a la izquierda y el generador abajo a la derecha, cada uno con el modelo y el esfuerzo de `config.sh`
   y en modo automático. Si Claude Code pregunta si confías en la carpeta, acéptalo en el panel que el guion nombre. Si
   un agente con ese nombre ya existe, el guion se detiene sin crear nada: cierra su panel y repite. También se detiene
   si los revisores no tienen el modelo de `config.sh` (se arregla con `bash orquestacion/aplicar-config.sh` y un
   commit) o si un revisor no usa un modelo superior al del rol que revisa. Comprobación:
   `herdr agent get <nombre>` responde para los dos.
3. El árbol está limpio (`git status --short` no imprime nada) y ninguna otra orquestación corre en la máquina.

## Correr

```bash
bash orquestacion/correr-plan.sh F1 F12            # desde la raíz del repositorio
tail -f /tmp/orq-<TEMA>/correr-plan.log            # desde otra terminal
```

## Cuando frena

El lanzador se detiene y dice por qué. El registro del generador
(`prompts/ejecuciones/Plan-<Tema>-<Versión>-<fase>-generador.md`) trae un bloque `CASO`: qué lo detuvo, el texto literal,
las fuentes que revisó, por qué no alcanzan y las opciones. El humano decide una sola vez:

1. escribe la decisión en `precondiciones/<fase>.md`, la commitea y reanuda:
   `bash orquestacion/correr-plan.sh <fase> <última> retomar` si la fase sigue viva en el panel del ejecutor, o sin
   `retomar` si hay que empezarla de nuevo con el árbol limpio;
2. si la decisión sirve para más de un caso, la agrega a `PRECEDENTES.md` (o a `PERMISOS-GENERADOR.md` si era un
   permiso) y la commitea.

La próxima vez que aparezca el mismo caso, el generador lo cita y sigue.

## Reglas de operación

- Con un plan en marcha, ninguna otra sesión escribe en el repositorio: un cambio nuevo sin commitear aborta la fase
  siguiente.
- No se escribe en el panel del ejecutor mientras corre. Si la herramienta sugiere un texto en su caja de entrada, no se
  envía: un token tecleado por error cruza una compuerta.
- Un bloque de dictamen va a la terminal del humano, nunca al panel de un agente.
- El push es del humano, al final.
