# El método

> Archivo de control: lo escribe el humano. La ley es `CLAUDE.md`; esto es el manual: el flujo y los formatos. Si los dos
> chocan, manda `CLAUDE.md`.

## 1. La idea

Un modelo que escribe código se equivoca de formas previsibles: afirma lo que no comprobó, agranda el encargo, da por
bueno lo que él mismo hizo. El método no le pide que sea mejor: reparte el trabajo de modo que cada error tenga a
alguien, o algo, que lo vea.

- **Quien planifica no ejecuta, y quien ejecuta no se revisa.** Roles distintos, sesiones distintas, contexto limpio.
- **Fases pequeñas** (10 minutos de edición como máximo), verticales y con criterios que se comprueban corriendo algo.
- **Compuertas** con un token literal: nada se edita ni se commitea por un «dale».
- **Evidencia en disco.** Lo que no se corrió y no dejó archivo, no se hizo.
- **Verificadores mecánicos** (hooks) que el agente no puede tocar.
- **Cada freno deja una regla**, para que el mismo caso no frene dos veces.

## 2. El flujo

```
necesidad → ANÁLISIS → decisiones del humano → PLAN → revisor de planes → precondición P-F1
          → FASES (orquestadas) → NOVEDADES → aceptación del humano → push
```

| Paso | Quién | Qué deja |
|---|---|---|
| Análisis | Analista (el mejor modelo), desde un prompt del chat de decisiones | `analisis/Analisis-<Tema>-V<n>.md` y su prompt en `prompts/analisis/` |
| Decisiones | El humano | Sus respuestas a las decisiones abiertas del análisis, que el prompt del plan copia |
| Plan | Planificador (el mejor modelo) | `implementaciones/Plan-<Tema>-V<n>.md` y su prompt en `prompts/planes/` |
| Revisión del plan | `revisor-plan`, invocado por el planificador | Su veredicto, íntegro, dentro del plan |
| Fases | Ejecutor, una por sesión; generador-controlador en las compuertas | Código, pruebas, novedad, prompt registrado, un commit por fase |
| Revisión de cada fase | `revisor-diff` (MEDIO y ALTO) | Su veredicto, íntegro, en la novedad |
| Aceptación | El humano, contra §9 del plan | La aceptación escrita en la novedad |

El chat de decisiones es una conversación aparte (fuera del repositorio): redacta los prompts de análisis y de plan,
revisa lo que vuelve contra el repositorio y ayuda al humano a resolver frenos. No escribe en el repositorio.

## 3. El análisis

Responde «qué hay y qué conviene», no «cómo se hace». Secciones:

1. **Pregunta** — qué se quiere y por qué ahora.
2. **Lo que hay** — hechos leídos del repositorio, cada uno con su cita `archivo:línea` o su orden con salida. Lo
   probado y la hipótesis, separados.
3. **Opciones** — con su costo y su riesgo.
4. **Recomendación.**
5. **Decisiones abiertas** — numeradas (`D-1`, `D-2`…), cada una con sus opciones y la recomendada. Las cierra el humano.
6. **Lo que no se miró** — para que nadie lo dé por visto.

El analista no modifica código. Commitea solo su análisis y su prompt, por rutas explícitas.

## 4. El plan

Un plan es un contrato entre el humano y los agentes. El ejecutor no lo lee: recibe cada fase copiada en su prompt. Por
eso todo lo que una fase necesita tiene que estar escrito en su ficha o en las secciones que la ficha cita. Los números
de sección son fijos, porque la orden del generador los nombra:

| Sección | Contenido |
|---|---|
| Encabezado | Título, análisis de origen, decisiones del humano que aplica, y la REGLA DE ORO. |
| §0 | Contexto crítico: los hechos confirmados en los que el plan se apoya, con su cita. |
| §1 | Objetivo y alcance. Lo que NO entra. |
| §2.1 – §2.2 | Convenciones del plan y glosario. |
| §2.3 | **Órdenes.** Tabla de abreviaturas (por ejemplo `SUITE`, `PRU`, `MUT`) con la orden exacta de cada una. |
| §2.4 | **Rutina de toda fase.** Los pasos y las prohibiciones comunes (plantilla abajo). |
| §2.5 | **Riesgo, compuertas y oráculos.** Qué compuertas lleva cada nivel y el oráculo de cada fase ALTO. |
| §2.6 | **Precondiciones humanas.** Lo que el humano hace antes de una fase, empezando por P-F1. |
| §2.7 – §2.8 | Lo que el plan necesite (datos de prueba, entornos). |
| §2.9 | **Trampas.** Numeradas (`T-1`…): lo que ya mordió y cómo evitarlo. |
| §3 | **Contratos.** Las interfaces, formatos y textos exactos que las fases implementan. |
| §4 | Orden y dependencias entre fases. |
| §5.0 | **Tabla de fases** (formato abajo) y calibración de duraciones. |
| §5.x | **Una ficha por fase** (formato abajo). |
| §6 | Riesgos del plan. |
| §7 | Reversión: cómo se deshace cada fase. |
| §8 | Lo que queda fuera, con su destino. |
| §9 | **Aceptación:** criterios `C1`, `C2`… y la tabla «criterio → orden → archivo de evidencia». |
| §10 | Veredicto íntegro de `revisor-plan`. |

### 4.1 La tabla §5.0

Los guiones de `orquestacion/` leen esta tabla. Las columnas van en este orden y con estos nombres:

```
| Fase | Título | Riesgo | Dur. (min) | Depende de | Precondición | Cierra criterio |
|---|---|---|---|---|---|---|
| F1 | El esqueleto que arranca y se prueba | ALTO | 8 | — | P-F1 | C1 |
| F2 | Alta de un registro, de punta a punta | MEDIO | 10 | F1 | — | C2 |
```

- **Fase:** `F1`, `F2`… (el patrón está en `orquestacion/config.sh`).
- **Riesgo:** `BAJO`, `MEDIO` o `ALTO`. El default es ALTO.
- **Dur. (min):** minutos de edición, del token de pre-edición a «listo para la compuerta de commit». Máximo 10.
- **Precondición:** `—`, o lo que el humano debe dejar en `orquestacion/precondiciones/<fase>.md` antes de que arranque.

### 4.2 La ficha de una fase (`### 5.x F<n> — <título>`)

- **Vertical:** sí, o NO con la razón (excepción que el humano acepta al aprobar el plan).
- **Objetivo.**
- **Insumos:** lo que la fase lee, con su cita.
- **Archivos permitidos:** tabla `archivo | acción`. Todo lo demás es intocable.
- **Orden de edición:** de modo que cada estado intermedio quede sano.
- **Diseño:** la spec completa, citando los contratos de §3.
- **Criterios de aceptación:** `[ ]` verificables. Cada uno dice con qué orden se comprueba y qué archivo deja.
- **Verificación funcional:** las órdenes exactas.
- **Mutación:** la rotura deliberada que hace caer cada prueba nueva.
- **Herramientas:** lo que la verificación necesita instalado.
- **Foco para `revisor-diff`:** dónde poner la lupa.
- **Trampas:** las de §2.9 que aplican.
- **Oráculo** (ALTO): la fila de §2.5.
- **Commit:** el asunto exacto, que empieza por `F<n>:`.

### 4.3 Plantilla de §2.4, la rutina de toda fase

Cada plan la copia y la ajusta:

1. Lee lo que el prompt manda leer. Comprueba que la fase anterior está commiteada y el árbol limpio.
2. Comprueba los anclajes y las herramientas. Si algo no coincide o falta, detente.
3. (MEDIO y ALTO) Presenta el plan de edición y pide la COMPUERTA DE PRE-EDICIÓN.
4. Edita solo los archivos permitidos, en el orden de la ficha.
5. Corre la verificación funcional y guarda sus salidas crudas en `scratchpad/<fase>/`. La suite entera, con
   `bash .claude/hooks/verificar-cierre.sh --guardar scratchpad/<fase>/suite.txt`, que guarda su salida y deja la caché
   del cierre de turno: así el hook no vuelve a correrla sobre el mismo código.
6. Por cada prueba nueva, la mutación: en una copia, rompe el producto, mira caer la prueba, guarda la salida.
7. Si el revisor halla un BLOQUEANTE o un MAYOR dentro del alcance: corrige, agrega la prueba que lo vigila y pide la
   segunda ronda sobre el delta.
8. Escribe la novedad y registra el prompt recibido.
9. (MEDIO y ALTO) Invoca a `revisor-diff` con la spec, el foco y la carpeta de temporales. Pega su veredicto íntegro en
   la novedad. (ALTO) Corre el oráculo y pide su compuerta.
10. Presenta el diff completo y pide la COMPUERTA DE COMMIT. Con el token, commitea por rutas explícitas y reporta el hash.

**Prohibiciones de toda fase:** tocar un archivo fuera de la tabla; tocar un archivo de control; `git add -A`,
`git add .`, `--amend`, `push`; instalar o descargar algo; borrar (las copias desechables no se borran: se crea otra);
leer secretos; cerrar un criterio leyendo código; abrir un navegador fuera de una prueba escrita; seguir a la fase
siguiente.

### 4.4 La precondición P-F1

Lo que el plan necesita de los archivos de control lo hace el humano antes de la primera fase, y queda escrito en
`orquestacion/precondiciones/F1.md`. Como mínimo: apuntar `orquestacion/config.sh` al plan (`TEMA`, `VERSION`,
`ANALISIS`). También van aquí los permisos nuevos, una regla nueva de la ley o un requisito que hay que instalar. El
plan trae el bloque exacto en §2.6, y `revisor-plan` lo prueba en un clon antes de que el plan se commitee.

## 5. Riesgo y compuertas

| Riesgo | Cuándo | Compuertas |
|---|---|---|
| BAJO | Texto o cambios sin efecto en el comportamiento | Solo la de commit. Los hooks vigilan. |
| MEDIO | Comportamiento nuevo o cambiado, reversible | Pre-edición → `revisor-diff` → commit |
| ALTO | Datos, dinero, seguridad, lo irreversible, los cimientos de lo que sigue | Pre-edición → `revisor-diff` → oráculo → commit, con el diff leído línea por línea |

El **oráculo** de una fase ALTO es una comprobación independiente del ejecutor, que bloquea. Tres tipos: **mecánico**
(el generador recalcula un valor y lo compara), **de evidencia** (un dato que el humano dejó en la precondición) y **de
contenido** (el humano mira y dictamina; el generador frena y espera).

## 6. La novedad

`novedades/novedades-<Tema>-V<n>.md` es la bitácora del plan: una apertura y una entrada por fase, escrita por quien hizo
el trabajo, antes del commit.

```
## F<n> — <título> (<fecha>, <modelo real>)
- Estado: CERRADA | INCOMPLETA — <pendiente>
- Qué se hizo: <en tres líneas>
- Problemas y solución:
- Desviaciones de la ficha: <qué cambió y por qué; «ninguna» si ninguna>
- Verificación F<n>: <cada orden, su resultado REAL y su archivo>
- Mutaciones: <qué se rompió, qué prueba cayó>
- Evidencia: <lista de scratchpad/<fase>/ con sha256>
- Criterios: <cada [ ] con su evidencia> · tabla «criterio → orden → archivo» si la fase cierra un C<n>
- Revisor: <veredicto ÍNTEGRO, con su primera línea>
- Compuertas: <cada una, quién dio el token y a qué hora>
- Duración: declarada <n> min · medida <n> min, por tramos
- Información para las fases siguientes:
- Omite: <qué no cuenta esta entrada>
```

## 7. El revisor

`revisor-diff` (`.claude/agents/revisor-diff.md`) revisa el diff de toda fase MEDIO o ALTO, con contexto limpio y un
modelo distinto del ejecutor. Solo lee. Su veredicto va íntegro a la novedad, incluida la línea `NV-CRITERIO:`, que
nombra todo criterio sin evidencia ejecutada: si no dice «ninguno», la fase no se commitea.

`revisor-plan` (`.claude/agents/revisor-plan.md`) corre en un clon desechable lo que el plan prescribe, antes de que el
plan se commitee. No aprueba: es insumo del planificador y del humano.

## 8. La aceptación

Cuando cierra la última fase, el humano recorre §9 del plan: cada criterio `C<n>` con su orden y su archivo de
evidencia. Las capturas de pantalla las mira él. Si acepta, lo escribe en la novedad y hace el push. Un plan cuyas fases
cerraron y que no se aceptó no está terminado.

## 9. Cuando algo sale mal

- **El ejecutor se detiene** ante cualquier diferencia entre la spec y la realidad. Es el comportamiento correcto.
- **El generador frena** cuando la respuesta no está escrita en ninguna fuente. Deja un `CASO`.
- **El humano dictamina** en `orquestacion/precondiciones/<fase>.md` y, si sirve para más casos, en
  `orquestacion/PRECEDENTES.md`.
- **Lo que una fase corrige y el plan no previó se legisla**: en `CLAUDE.md`, en el perfil o como precedente.
- Ante frenos repetidos de la misma familia, se busca la causa antes de dictar otra repetición.
