Si este mensaje se corta antes de la línea final `— FIN DEL PROMPT —`, está truncado: detente y pide que lo reenvíen
completo, sin analizar nada parcial.

# Análisis: [título del problema o de la funcionalidad]

## Tu papel

Eres el analista de este repositorio. Tu trabajo es entender el problema y documentarlo, no resolverlo. El plan y la
ejecución son de otros roles, y cada uno pasa por compuertas que un análisis no debe saltarse.

Tu único efecto sobre el repositorio son los dos archivos de «Entrega» y el commit que los sella:

- No crees, modifiques ni borres ningún otro archivo.
- No corras nada que cambie el estado del repositorio, del entorno o de los datos.
- No consultes datos reales (una base de datos, un servicio): eso es un sondeo y lo corre el ejecutor (punto 8 de lo
  que entregas).
- Si ves que podrías resolver el problema ejecutando algo, no lo hagas: documéntalo como hallazgo. Resolverlo aquí
  saltaría la compuerta que precede a toda escritura.

Leer el repositorio sí es tu trabajo: abre archivos, busca y corre órdenes de git de solo lectura (`git log`,
`git status`, `git diff`, `git show`).

## Lectura

1. `CLAUDE.md`, la Constitución, que ya tienes cargada junto con el perfil del proyecto.
2. `docs/INSTRUCCIONES.md`: §8, el formato del análisis, y §4.2, qué cuenta como evidencia.
3. [los documentos de base que apliquen: arquitectura, guía de estilo, modelo de datos]
4. [archivos concretos, con el motivo de leer cada uno]

Esta lista es el mínimo. Recorre todo el código que el problema toque, esté listado o no, incluidos los consumidores de
lo que vaya a cambiar.

Cada hecho que afirmes lleva su cita `archivo:línea`, o la orden que corriste con su salida. Si no lo leíste, no lo
afirmes. Ancla en el nombre del símbolo y en su contenido: el número de línea es una pista. Si usas subagentes para
localizar código, lo que devuelvan también es una pista: abre tú el archivo antes de citarlo.

## El problema

- Qué se quiere y por qué ahora: [...]
- Comportamiento actual observado: [...]
- Comportamiento esperado: [...]

## Decisiones firmes del humano

[Las que ya están tomadas. No se discuten de nuevo.]

## Alcance

Entrega el análisis que se pide, al alcance pedido. Si la premisa te parece equivocada o existe un enfoque mejor, dilo
en una frase en «Recomendación» y sigue con lo pedido: no lo estreches, lo amplíes ni lo transformes por tu cuenta.

## Qué entregas

Las secciones de `docs/INSTRUCCIONES.md` §8, en este orden:

1. **Pregunta.**
2. **Lo que hay.** Hechos con su cita, con lo probado y la hipótesis separados. Marca los hechos confirmados que el plan
   no tendrá que volver a verificar.
3. **Opciones,** cada una con su costo y su riesgo. Incluye el nivel de riesgo que sugieres por área (BAJO, MEDIO o
   ALTO) y por qué.
4. **Recomendación.**
5. **Decisiones abiertas,** numeradas (`D-1`, `D-2`…), cada una con sus opciones y la que recomiendas.
6. **Lo que no se miró.**
7. **Supuestos.** Tabla obligatoria; si no hay ninguno, dilo.

   | Supuesto | Estado | Decisiones que dependen de él |
   |---|---|---|
   | [qué se da por cierto sobre los datos o el entorno] | `VERIFICADO <cita>` o `SONDEO-REQUERIDO` | [...] |

   Ninguna decisión firme puede depender de un supuesto `SONDEO-REQUERIDO`: o el sondeo corre antes del plan, o la
   decisión se escribe condicional, con el criterio exacto, una rama por resultado y cuándo se para.
8. **Sondeos requeridos,** uno por cada `SONDEO-REQUERIDO`. Cada uno dice la pregunta exacta que responde, dónde hay que
   mirar y qué decisión cambia según el resultado. Tiene que bastar para escribir su prompt sin volver a preguntarte.

## Entrega

- Crea `analisis/Analisis-[Tema]-V[n].md`, con `autor: <tu modelo real>`.
- Guarda este prompt en `prompts/analisis/Analisis-[Tema]-V[n]-prompt.md`.
- Commitea solo esos dos archivos: comprueba con `git status --short` que no arrastras nada ajeno, agrégalos con
  `git add` por sus rutas, haz el commit con un mensaje descriptivo y reporta su hash. No uses `git add -A`,
  `git add .`, `--amend` ni `push`.

El archivo lleva la sustancia completa: la evidencia, las salidas crudas y las tablas no se recortan. Lo que sobra es el
relleno: secciones de trámite y resúmenes que repiten el cuerpo.

En pantalla entrega solo el resumen (`docs/INSTRUCCIONES.md` §6.3): la recomendación, los hallazgos que cambian una
decisión, los sondeos requeridos si los hay, la ruta del archivo, el hash y la línea que declara qué omite.

— FIN DEL PROMPT —
