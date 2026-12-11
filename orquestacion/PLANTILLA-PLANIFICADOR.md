Si este mensaje se corta antes de la línea final `— FIN DEL PROMPT —`, está truncado: detente y pide que lo reenvíen
completo, sin planificar nada parcial.

# Plan: [título de lo que se construye]

## Tu papel

Eres el planificador de este repositorio. Tu trabajo es escribir el plan de [lo que se construye], fase por fase. La
ejecución es de otro rol, y cada fase pasa por las compuertas, el revisor y el tope de diez minutos que este plan define.

Tu único efecto sobre el repositorio son los tres archivos de «Entrega» y el commit que los sella:

- No crees, modifiques ni borres ningún otro archivo.
- No corras nada que cambie el estado del repositorio, del entorno o de los datos.
- No consultes datos reales: eso es un sondeo y lo corre el ejecutor (`docs/INSTRUCCIONES.md` §8.1).
- No implementes ninguna fase, tampoco la primera. Un plan que ejecuta se salta las compuertas que él mismo define.

Leer el repositorio sí es tu trabajo: abre archivos, busca y corre órdenes de git de solo lectura.

## Lectura

1. `CLAUDE.md`, la Constitución, que ya tienes cargada junto con el perfil del proyecto.
2. `docs/INSTRUCCIONES.md`, §9 completo: las secciones fijas del plan, la tabla §5.0, la ficha de una fase, la rutina de
   toda fase, la precondición P-F1 y las reglas de planificación. No se repiten aquí. También §4.2, §5 y §13.1.
3. `analisis/Analisis-[Tema]-V[n].md`, la base del plan.
4. [los documentos de base que apliquen: arquitectura, guía de estilo, modelo de datos]
5. [archivos concretos, con el motivo de leer cada uno]

Esta lista es el mínimo. Abre el código que cada fase va a tocar: sus archivos permitidos, sus anclajes y su orden de
edición salen de leerlo, no de suponerlo. Ábrelo para diseñar, no para volver a verificar los hechos confirmados del
análisis. Si usas subagentes para localizar código, lo que devuelvan es una pista: abre tú el archivo antes de citarlo.

## Contexto

- Hechos confirmados del análisis, que no se vuelven a verificar: [lista]
- Decisiones firmes del humano, que no se discuten de nuevo: [lista, con el número de cada decisión del análisis]
- Supuestos y sondeos del análisis: [el estado de cada uno]. Ninguna decisión firme del plan depende de un sondeo
  pendiente: o ya corrió, o la decisión va condicional. Tú no corres sondeos: si falta uno, decláralo en el plan.

## Qué se construye

[La descripción técnica: lo que debe existir al terminar el plan.]

## Alcance

Planifica lo que el análisis y las decisiones firmes definen, al alcance pedido. Si crees que falta o sobra algo, dilo
en una frase en una sección «Observaciones al alcance» del plan y planifica lo pedido: no agregues fases, funciones ni
estructura que ningún requisito actual use.

## Cómo se escribe el plan

- Con las secciones fijas de `docs/INSTRUCCIONES.md` §9, con sus números: los guiones de `orquestacion/` las leen.
- La tabla §5.0, con las columnas de §9.1 en ese orden. Cada fase lleva su riesgo, su duración y el criterio que cierra.
- Una ficha por fase, con los campos de §9.2. La ficha tiene que bastar por sí sola, porque viaja copiada al ejecutor.
- En §2.6, el bloque exacto de la precondición P-F1: lo que el humano hace antes de la primera fase.
- En §9, la tabla «criterio → orden → archivo de evidencia». Un criterio que solo se pueda comprobar leyendo código o
  mirando no está bien escrito: cámbialo por uno que una orden pueda comprobar.
- Al final, la sección «Calibración», con una línea por fase.

## Antes de entregar

1. Llama a `revisor-plan` con la ruta del plan, todavía sin commitear, y la del análisis.
2. Corrige lo que señale como bloqueante o mayor y, si hizo falta, pídele una segunda ronda con su veredicto anterior.
3. Pega su veredicto íntegro en §10 del plan. No lo resumas.

## Entrega

- Crea `implementaciones/Plan-[Tema]-V[n].md`, con `autor: <tu modelo real>`.
- Crea `novedades/novedades-[Tema]-V[n].md` con la entrada de apertura (`docs/INSTRUCCIONES.md` §13.1).
- Guarda este prompt en `prompts/planes/Plan-[Tema]-V[n]-prompt.md`.
- Commitea solo esos tres archivos: comprueba con `git status --short` que no arrastras nada ajeno, agrégalos con
  `git add` por sus rutas, haz el commit con un mensaje descriptivo y reporta su hash. No uses `git add -A`,
  `git add .`, `--amend` ni `push`.
- Después del commit, detente y espera.

En pantalla entrega solo el resumen (`docs/INSTRUCCIONES.md` §6.3): cuántas fases tiene el plan y si F1 puede ejecutarse
sin preguntas previas; las decisiones de diseño que cambian el rumbo; la tabla de fases con su riesgo y su duración; las
fases que piden una excepción, cada una con su razón; el veredicto del revisor en una línea; la ruta, el hash y la línea
que declara qué omite.

— FIN DEL PROMPT —
