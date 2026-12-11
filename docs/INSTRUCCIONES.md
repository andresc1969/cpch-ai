# INSTRUCCIONES.md — la Ley de este repositorio

> Archivo de control: lo escribe el humano. La Constitución es `CLAUDE.md` y dice qué no se puede romper. Esta Ley dice
> cómo se trabaja: el flujo, los roles, los formatos y el protocolo de cada fase. Si las dos chocan, manda la
> Constitución.
>
> Es la ley básica: trae lo que vale para cualquier proyecto y crece con el tuyo. Cada cambio va en su propio commit,
> cuyo mensaje dice qué sección cambió y por qué. Los datos y las recetas del proyecto no van aquí: van en
> `docs/PERFIL-PROYECTO.md`, que la Constitución importa.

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
| Análisis | Analista, desde un prompt del chat de decisiones | `analisis/Analisis-<Tema>-V<n>.md` y su prompt en `prompts/analisis/` |
| Decisiones | El humano | Sus respuestas a las decisiones abiertas del análisis, que el prompt del plan copia |
| Plan | Planificador | `implementaciones/Plan-<Tema>-V<n>.md` y su prompt en `prompts/planes/` |
| Revisión del plan | `revisor-plan`, invocado por el planificador | Su veredicto, íntegro, dentro del plan |
| Fases | Ejecutor, una por sesión; generador-controlador en las compuertas | Código, pruebas, novedad, prompt registrado, un commit por fase |
| Revisión de cada fase | `revisor-diff` (MEDIO y ALTO) | Su veredicto, íntegro, en la novedad |
| Aceptación | El humano, contra §9 del plan | La aceptación escrita en la novedad |

El chat de decisiones es una conversación aparte (fuera del repositorio): redacta los prompts de análisis y de plan,
revisa lo que vuelve contra el repositorio y ayuda al humano a resolver frenos. No escribe en el repositorio.

## 3. Roles

| Rol | Dónde corre | Produce | Regla clave |
|---|---|---|---|
| **Humano** | — | Decisiones, archivos de control, aceptación y push | Es el único que escribe la Constitución, esta Ley y los demás archivos de control. |
| **Chat de decisiones** | Una conversación fuera del repositorio | Los prompts de análisis y de plan | No escribe en el repositorio. El humano hace de enlace: lleva las preguntas y trae los prompts. |
| **Analista** | Claude Code, sesión propia | `analisis/Analisis-<Tema>-V<n>.md` | Solo analiza. Lee el repositorio real y cita lo que afirma. |
| **Planificador** | Claude Code, sesión propia | `implementaciones/Plan-<Tema>-V<n>.md` y la apertura de la novedad | No toca el código ni ejecuta ninguna fase. Llama a `revisor-plan` antes de commitear. |
| **Generador-controlador** | Claude Code, en su panel, con contexto limpio en cada fase | El prompt de cada fase y su registro | Solo bajo orquestación. No decide nada nuevo: cita una fuente o frena. |
| **Ejecutor** | Claude Code, en su panel, una fase por sesión | Código, pruebas, novedad y un commit | Trabaja desde su prompt. No lee el plan. |
| **Revisor de código** (`revisor-diff`) | Subagente | Su veredicto sobre el diff | Contexto limpio y un modelo distinto y superior al del ejecutor. Solo lee. Corre en MEDIO y ALTO. |
| **Revisor de planes** (`revisor-plan`) | Subagente | Su veredicto sobre el plan | Contexto limpio y un modelo distinto y superior al del planificador. Corre en un clon lo que el plan promete. No aprueba: informa. |

Lo que cada rol puede escribir lo fija la Constitución («Roles»). Ningún rol usa `git add -A`, `git add .`,
`git commit --amend` ni `git push`.

### 3.1 Contexto limpio

Cada rol empieza su trabajo en una sesión nueva, sin la conversación de nadie más. Es una decisión de diseño, y su fin
es reducir las alucinaciones: las afirmaciones que el modelo hace sin respaldo.

- **Una sesión larga arrastra suposiciones.** Lo que el modelo creyó hace una hora lo sigue creyendo, aunque el código
  ya diga otra cosa. Cuanto más se llena el contexto, más afirma de memoria y menos comprueba.
- **Quien hizo el trabajo lee lo que quiso escribir, no lo que escribió.** Un revisor que no vio la conversación revisa
  lo que el diff es, no lo que el ejecutor cree que es.
- **Obliga a escribir.** Lo que una fase necesita tiene que estar en su prompt, en la novedad o en un documento. Lo que
  solo vivía en una conversación se pierde, y así se descubre que nunca estuvo escrito.

Cómo se aplica:

- El ejecutor hace una fase por sesión. El generador limpia el panel del ejecutor antes de entregarle el prompt, y el
  lanzador limpia el del generador antes de cada fase.
- Los revisores son subagentes: reciben el diff o el plan, la spec y la Constitución, y nada más.
- El análisis y el plan se hacen en sesiones propias, que se abren con `bash orquestacion/abrir-sesion.sh`.
- Una sesión que se alarga y empieza a contradecirse no se corrige discutiendo con ella: se cierra, y el trabajo se
  retoma en una nueva desde lo que quedó escrito.

### 3.2 El revisor es un modelo distinto y superior

Quien revisa usa un modelo distinto del que hizo el trabajo, y superior a él. Vale en todos los casos.

- **Distinto,** porque un modelo comparte sus propios sesgos: tiende a dar por bueno lo que él mismo habría escrito.
- **Superior,** porque un revisor menos capaz que el autor no ve los errores que el autor no vio.

| Quien revisa | A quién revisa |
|---|---|
| Revisor de código | Ejecutor |
| Revisor de planes | Planificador |
| Generador-controlador, en las compuertas | Ejecutor |

El orden de los modelos, de menor a mayor, está en `JERARQUIA_MODELOS`, en `orquestacion/config.sh`. Los guiones
`aplicar-config.sh`, `armar-paneles.sh` y `abrir-sesion.sh` se niegan a seguir si una pareja lo incumple o si un modelo
no está en esa lista.

Cada revisor abre su veredicto con `Revisor: <modelo real>`. Si no es el modelo que su archivo declara, lo dice: un
cambio de modelo silencioso invalida la revisión.

### 3.3 Modelo y esfuerzo de cada rol

Se configuran en `orquestacion/config.sh`, con una pareja `MODELO_<ROL>` y `ESFUERZO_<ROL>` por rol.

- Analista y planificador: `abrir-sesion.sh` abre la sesión con sus valores.
- Generador y ejecutor: `armar-paneles.sh` los arranca con sus valores.
- Revisores: `aplicar-config.sh` escribe sus valores en `.claude/agents/`. Se corre después de cambiarlos, y se commitea.

El esfuerzo de cada rol es fijo: no cambia con el riesgo de la fase. El del ejecutor es `high` porque, medido en uso, no
consume mucho más que `medium` y sí reduce las rondas de revisión.

El esfuerzo de razonamiento no se baja para ahorrar. La compuerta de pre-edición solo vale si el ejecutor razonó el
diseño a fondo, y un revisor detrás no repara un diseño que nadie pensó. El ahorro correcto es que la fase viaje copiada
en el prompt: menos lectura, el mismo razonamiento.

## 4. Verificación y evidencia

La autonomía se gana con verificación, no con vigilancia.

### 4.1 Tres capas

| Capa | Qué comprueba | Con qué | Cuándo |
|---|---|---|---|
| **Determinista** | Que el código compila y las pruebas pasan | Los hooks: uno tras cada edición (`COMANDO_EDICION`) y otro al cerrar cada turno (`COMANDO_SUITE`), que bloquea el cierre si falla | Siempre, solos |
| **Conductual** | Que la cosa funciona de punta a punta | Las órdenes de verificación de la ficha y, si hay pantallas, los guiones de navegador | En toda fase que cambia comportamiento |
| **De juicio** | Calidad, riesgo y decisión | El revisor de código en MEDIO y ALTO, el oráculo en ALTO y el humano en la aceptación | Por compuerta |

Ninguna capa sustituye a otra: cada una caza una clase de error distinta.

### 4.2 Solo cuenta la evidencia física

**Ningún rol anuncia algo que no verificó y de lo que no dejó evidencia.** Vale para todo lo que se afirma: que una
prueba pasa, que un archivo existe, que una pantalla muestra un dato, que una fase está cerrada.

- **Es evidencia física** lo que queda en disco después de correr algo: la salida cruda de una orden guardada en un
  archivo, el resultado de una prueba, una captura que tomó un guion de navegador, un hash, un diff.
- **No es evidencia** lo que se deduce leyendo código («debería funcionar»), lo que se recuerda de una corrida anterior,
  lo que otro rol dijo sin mostrarlo, un supuesto, ni el resumen de una salida que no se guardó. Eso es evidencia
  razonada, y no cierra nada.
- **Un supuesto se declara como supuesto,** con esa palabra, y dice qué orden lo confirmaría. No se presenta como hecho.
- **Lo que no se pudo verificar se dice:** «no verificado», y por qué. Callarlo o darlo por bueno es la falta más grave
  del método, porque quien lee ya no puede distinguir lo comprobado de lo supuesto.
- **Las capturas las toma un guion y las mira el humano.** Ningún modelo abre un navegador por su cuenta ni da un
  veredicto mirando una imagen.
- **Dónde queda:** en `scratchpad/<fase>/`, listada en la novedad con su sha256. Lo que la novedad declara y no está en
  disco, no se hizo.

Un criterio que trata del propio código o de un texto (qué importa un archivo, qué cambió en un diff) sí se cierra con
la orden que lo lee, y su salida también se guarda.

## 5. Niveles de riesgo

| Riesgo | Cuándo | Compuertas |
|---|---|---|
| BAJO | Texto o cambios sin efecto en el comportamiento | Solo la de commit. Los hooks vigilan. |
| MEDIO | Comportamiento nuevo o cambiado, reversible | Pre-edición → `revisor-diff` → commit |
| ALTO | Datos, dinero, seguridad, lo irreversible, los cimientos de lo que sigue | Pre-edición → `revisor-diff` → oráculo → commit, con el diff leído línea por línea |

El **oráculo** de una fase ALTO es una comprobación independiente del ejecutor, que bloquea. Tres tipos: **mecánico**
(el generador recalcula un valor y lo compara), **de evidencia** (un dato que el humano dejó en la precondición) y **de
contenido** (el humano mira y dictamina; el generador frena y espera).

El riesgo por defecto es ALTO. Se baja a conciencia, nunca al revés, y lo asigna el plan a cada fase.

## 6. Artefactos y entrega

### 6.1 Nomenclatura

| Artefacto | Ruta |
|---|---|
| Análisis | `analisis/Analisis-<Tema>-V<n>.md` |
| Diagnóstico: una consulta, un sondeo o una verificación puntual | `analisis/Diagnostico-<Tema>-V<n>.md` |
| Plan | `implementaciones/Plan-<Tema>-V<n>.md` |
| Novedad | `novedades/novedades-<Tema>-V<n>.md` |
| Prompt de análisis o de diagnóstico | `prompts/analisis/<mismo nombre>-prompt.md` |
| Prompt de plan | `prompts/planes/Plan-<Tema>-V<n>-prompt.md` |
| Prompt de ejecución | `prompts/ejecuciones/Plan-<Tema>-V<n>-F<N>-prompt.md` |
| Registro del generador | `prompts/ejecuciones/Plan-<Tema>-V<n>-<fase>-generador.md` |
| Evidencia de una fase | `scratchpad/<fase>/` (git la ignora) |
| Plantillas de prompt | `orquestacion/PLANTILLA-ANALISTA.md`, `PLANTILLA-PLANIFICADOR.md` y `PLANTILLA-EJECUTOR.md` |
| Ejemplar: un prompt elegido como referencia | `prompts/ejemplares/` |

Antes de crear un `V1`, se comprueba que no existe; si existe, se usa el número siguiente.

Las plantillas son las fuentes que se copian para armar un prompt; no son registros. Cambiar una plantilla es cambiar la
forma de trabajar: lo hace el humano.

Las plantillas se revisan cada vez que Anthropic publica una guía nueva sobre cómo escribir prompts para sus modelos.
Una plantilla escrita para un modelo anterior arrastra instrucciones que el actual ya no necesita, o que entiende de
otra forma. Lo mismo vale para la orden del generador y para los dos revisores. Cada cambio va en su propio commit,
que dice en qué guía se basa.

### 6.2 Entrega obligatoria

Todo trabajo pedido a Claude Code produce un archivo en el repositorio. La pantalla muestra un resumen; el expediente
vive en el archivo.

- **Todo prompt lleva un bloque `## Entrega`,** con la ruta exacta del archivo que se crea, `autor: <modelo real que
  ejecuta>`, la ruta donde se guarda el prompt usado y el commit por rutas explícitas, cuyo hash se reporta.
- **Vale también para los pedidos cortos:** consultas, sondeos y verificaciones de solo lectura. Si el resultado va a
  informar una decisión, es un artefacto, y su sitio es un diagnóstico. Lo que termina solo en pantalla se pierde al
  cerrar la sesión.
- **Un prompt sin bloque de entrega está incompleto.** El rol que lo recibe pregunta la ruta antes de trabajar.
- **Lo commitea quien lo hizo.** Un artefacto nacido fuera de una fase (un análisis, un plan, un diagnóstico) lo
  commitea el rol que lo creó, al entregar, después de comprobar con `git status --short` que no arrastra nada ajeno.

### 6.3 El resumen en pantalla

Unas quince líneas, con esto y nada más:

- el veredicto o el estado;
- los hallazgos que cambian una decisión, no el inventario completo;
- la ruta del archivo y el hash del commit;
- la línea que declara qué omite: «expediente íntegro en `<ruta>`, incluidos `<secciones>`».

Sin esa última línea, quien lee no puede distinguir lo ausente de lo no copiado. Las salidas crudas y las tablas se
recortan del resumen, nunca del archivo.

### 6.4 Los prompts se guardan y se curan

Todo prompt que se usa queda guardado entero, y se commitea junto a lo que produjo:

| Prompt | Dónde queda | Con qué se commitea |
|---|---|---|
| De análisis o de diagnóstico | `prompts/analisis/` | Con el análisis |
| De plan | `prompts/planes/` | Con el plan |
| De ejecución | `prompts/ejecuciones/` | Con el commit de su fase |

Se guardan por dos razones. La primera es de evidencia: es la única prueba de lo que cada agente recibió. La segunda es
de mejora: un prompt guardado junto a su resultado se puede juzgar.

- **Cada prompt de ejecución lleva la opinión de quien lo usó.** En el encabezado de su registro, el ejecutor anota qué
  del prompt le sirvió y qué le faltó o le sobró.
- **Al aceptar un plan, el humano cura sus prompts.** Mira cuáles cerraron su fase sin rechazos ni frenos y cuáles
  costaron varias rondas: lo dicen la novedad y el registro del generador.
- **Los mejores se copian a `prompts/ejemplares/`,** como referencia para redactar los siguientes. Se eligen por
  calidad y por concisión. El campo `autor:` de un artefacto nuevo dice el modelo que lo produjo de verdad: no se
  copia del ejemplar.
- **La lección vuelve a la plantilla.** Lo que un prompt bueno tenía y la plantilla no, se agrega a la plantilla. Lo
  que sobraba, se quita de ella.

## 7. Checklist de sesión

### Al iniciar

- [ ] La Constitución y el perfil están leídos (Claude Code los carga solos).
- [ ] La novedad del plan activo, leída.
- [ ] `git log --oneline -10` y `git status --short`.
- [ ] El modelo de la sesión es el del rol. Si la sesión se abrió con `abrir-sesion.sh` o con `armar-paneles.sh`, ya lo es.
- [ ] Si el límite de uso va justo, no se empieza una fase nueva.

### Durante el trabajo

- [ ] Una sola fase por vez.
- [ ] Cada archivo se lee antes de tocarlo.
- [ ] Los archivos de control no se tocan, y los hooks no se desactivan ni se rodean.

### Al cerrar

- [ ] El hook de cierre pasa.
- [ ] Cada criterio de aceptación tiene su evidencia en disco.
- [ ] La novedad está escrita con resultados reales, no esperados, y deja nota del siguiente paso.
- [ ] En MEDIO y ALTO, el veredicto íntegro del revisor está en la novedad antes del commit.
- [ ] El commit es atómico y por rutas explícitas.
- [ ] La entrega cumple §6: archivo, y en pantalla solo el resumen.
- [ ] Lo que la fase corrigió y el plan no previó dejó una comprobación que lo vigila (Constitución, «Ejecución»).

### Quien aprueba

Antes de dar «Aprobado, procede», quien aprueba ha visto el diff o el estado completo de lo que aprueba. Una pausa del
ejecutor sin diff presentado no es una invitación a aprobar: es una invitación a pedir el estado.

## 8. El análisis

Responde «qué hay y qué conviene», no «cómo se hace». Secciones:

1. **Pregunta** — qué se quiere y por qué ahora.
2. **Lo que hay** — hechos leídos del repositorio, cada uno con su cita `archivo:línea` o su orden con salida. Lo
   probado y la hipótesis, separados.
3. **Opciones** — con su costo y su riesgo.
4. **Recomendación.**
5. **Decisiones abiertas** — numeradas (`D-1`, `D-2`…), cada una con sus opciones y la recomendada. Las cierra el humano.
6. **Lo que no se miró** — para que nadie lo dé por visto.

El analista no modifica código. Commitea solo su análisis y su prompt, por rutas explícitas.

### 8.1 Supuestos y sondeos

Además de esas secciones, todo análisis trae:

- **Una tabla de supuestos,** aunque quede vacía. Cada fila dice el supuesto, su estado (`VERIFICADO`, con su cita, o
  `SONDEO-REQUERIDO`) y qué decisiones dependen de él.
- **Un sondeo por cada supuesto sin verificar:** la pregunta exacta que responde, dónde hay que mirar y qué decisión
  cambia según el resultado.

Ninguna decisión firme puede depender de un supuesto sin verificar. O el sondeo corre antes del plan, o la decisión se
escribe condicional: el criterio exacto, una rama por resultado y cuándo se para.

El analista especifica los sondeos y no los corre. Los corre el ejecutor, con un prompt de diagnóstico (§6), y deja las
salidas crudas en el archivo. El humano decide leyéndolas.

### 8.2 El prompt de análisis

Sale de `orquestacion/PLANTILLA-ANALISTA.md`: se copia entera y se llenan sus huecos, sin volver a redactarla.

## 9. El plan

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

### 9.1 La tabla §5.0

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

### 9.2 La ficha de una fase (`### 5.x F<n> — <título>`)

- **Vertical:** sí, o NO con la razón (excepción que el humano acepta al aprobar el plan).
- **Objetivo.**
- **Insumos:** lo que la fase lee, con su cita.
- **Archivos permitidos:** tabla `archivo | acción`. Todo lo demás es intocable.
- **Orden de edición:** de modo que cada estado intermedio quede sano.
- **Diseño:** la spec completa, citando los contratos de §3.
- **Criterios de aceptación:** `[ ]` verificables. Cada uno dice con qué orden se comprueba y qué archivo deja.
- **Verificación funcional:** las órdenes exactas.
- **Alcanzabilidad:** quién puede usar lo que la fase toca y por dónde llega.
- **Mutación:** la rotura deliberada que hace caer cada prueba nueva.
- **Herramientas:** lo que la verificación necesita instalado.
- **Foco para `revisor-diff`:** dónde poner la lupa.
- **Trampas:** las de §2.9 que aplican.
- **Oráculo** (ALTO): la fila de §2.5.
- **Commit:** el asunto exacto, que empieza por `F<n>:`.

### 9.3 Plantilla de §2.4, la rutina de toda fase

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

### 9.4 La precondición P-F1

Lo que el plan necesita de los archivos de control lo hace el humano antes de la primera fase, y queda escrito en
`orquestacion/precondiciones/F1.md`. Como mínimo: apuntar `orquestacion/config.sh` al plan (`TEMA`, `VERSION`,
`ANALISIS`). También van aquí los permisos nuevos, una regla nueva de la Constitución o un requisito que hay que instalar. El
plan trae el bloque exacto en §2.6, y `revisor-plan` lo prueba en un clon antes de que el plan se commitee.

### 9.5 Reglas de planificación

El prompt del plan sale de `orquestacion/PLANTILLA-PLANIFICADOR.md`, que se copia entera. Estas son las reglas que lleva:

- **Los hechos confirmados del análisis no se vuelven a verificar,** y las decisiones firmes del humano no se discuten
  de nuevo. Lo que el plan agregue se lee antes de escribirlo, con su cita.
- **Fases verticales.** Cada fase entrega una rebanada que se prueba de punta a punta. Una fase que no lo sea es una
  excepción: el plan la marca en su ficha, la justifica en una frase y el humano la acepta al aprobar el plan. Aun así,
  expone algo por donde se pueda usar lo que produce, y su verificación lo ejercita.
- **Diez minutos de edición como máximo.** Si una fase no cabe, se divide. Si no se puede dividir sin dejar un estado
  roto en medio, se rediseña: la fase no crece. La duración es una estimación del trabajo del ejecutor, sin las
  compuertas ni el revisor.
- **Las pantallas llevan un criterio que puede fallar.** Toda fase que crea o cambia una pantalla tiene al menos un
  criterio comprobado por un guion de navegador. «Se ve bien» o «la pantalla carga» no son criterios: uno válido nombra
  el dato que debe aparecer y lo que aparecería si el cambio no funcionó.
- **Alcanzabilidad.** Cada ficha dice quién puede usar lo que la fase toca y por dónde llega. Código que funciona y al
  que nadie puede llegar no es una fase cerrada.
- **Lo que se difiere lleva su verificación.** Si el plan saca una pieza de una fase para otra, la verificación de esa
  pieza se va con ella a una fase futura, con criterio propio. No puede quedar a cargo de una fase que ya corrió.
- **Calibración.** El plan cierra con una línea por fase: «bien calibrada», y por qué. Una fase que resuelve más de lo
  pedido, o que deja un criterio sin nada que lo cumpla, se corrige antes de entregar, y la línea conserva el rastro
  de esa corrección.

## 10. El prompt de ejecución

Una fase por sesión. El prompt sale de `orquestacion/PLANTILLA-EJECUTOR.md` y lleva la fase copiada desde el plan: el
ejecutor no lee el plan. Cuando el plan corre orquestado lo escribe el generador-controlador; a mano, que es la
excepción, lo redacta el chat de decisiones.

Reglas para quien lo escribe:

- **Los bloques fijos de la plantilla se copian,** no se vuelven a redactar. Lo que va entre corchetes se llena desde la
  ficha.
- **El diseño se escribe con el archivo abierto, no de memoria.** Antes de citar una firma, un nombre de campo o una
  ruta «tal como está», se abre el archivo y se comprueba. La pre-edición del ejecutor no cubre esto: verifica los
  anclajes cuando el diseño ya está escrito.
- **Las recetas se copian del perfil** (`docs/PERFIL-PROYECTO.md`, «Recetas»), no se reconstruyen.
- **Lectura dirigida.** De la novedad: la apertura, las dos últimas fases cerradas y lo que la ficha cite. De un
  documento grande, la sección que haga falta, salvo que la fase abra una superficie nueva.
- **El prompt se puede comprobar entero.** Lleva un aviso de truncado arriba y `— FIN DEL PROMPT —` como última línea:
  así «¿está completo?» se responde mirando una línea.
- **Lleva su bloque de entrega** (§6).
- **Viaja en un solo bloque.** Si hace falta contexto, va antes del bloque, nunca intercalado: un prompt partido en
  varios bloques deja la duda de cuáles copiar.

## 11. Protocolo de ejecución

Lo que rige dentro de toda fase. La rutina paso a paso está en §9.3; esto es lo que la sostiene.

### 11.1 Presunción de rotura

**Cada fase se presume que rompió lo construido hasta ahora. La carga de la prueba es del ejecutor: no se espera a ver
si algo se rompió, se demuestra que no.** Son dos comprobaciones, porque fallan de forma distinta:

- **Lo que se rompe de forma detectable: la suite entera.** No solo las pruebas de la fase. Se corre con
  `bash .claude/hooks/verificar-cierre.sh --guardar scratchpad/<fase>/suite.txt`, que guarda la salida cruda. Una prueba
  en rojo es motivo de parada: el ejecutor se detiene y muestra la salida, no ajusta la prueba para que pase.
- **Lo que se rompe sin romper ninguna prueba: la alcanzabilidad.** Ninguna suite detecta una función completa a la que
  nadie puede llegar. Por eso la novedad de cada fase responde en una línea: quién puede usar lo que la fase tocó y por
  dónde llega. Si la respuesta es «nadie» o «solo con una orden a mano», la fase está construida, no cerrada.

Ninguna de las dos sustituye a la otra, ni al juicio del humano sobre el resultado.

### 11.2 Antes de editar

- **La fase anterior está cerrada.** `git log` muestra su commit y `git status --short` no trae restos de otra fase. Si
  los trae, el ejecutor se detiene: ninguna fase abre sobre el trabajo sin sellar de otra.
- **Los anclajes coinciden.** Los nombres, firmas y archivos que la ficha da por ciertos se comprueban contra el
  repositorio real.
- **Las herramientas están.** El ejecutor comprueba que tiene todo lo que la verificación de la fase exige. Si falta
  algo, se detiene aquí, antes de escribir código, y da la orden exacta que lo instala. Descubrirlo al final convierte
  la compuerta en una elección entre alternativas ya condicionadas. Ningún modelo instala nada: lo instala el humano.

### 11.3 Tokens

Toda compuerta se cruza solo con uno de estos tres mensajes:

- `Aprobado, procede`: el único que desbloquea.
- `No aprobado: <razón>`: rechazo con causa. El ejecutor corrige y vuelve a presentar.
- `Detente`: freno incondicional.

Que el token sea literal es una salvaguarda deliberada: evita que una aprobación ambigua o apresurada dispare algo que
no se puede deshacer. Cualquier otra respuesta es conversación, incluidos «sí», «dale», «ok», «procede», un emoji o el
silencio. Ante una de ellas, el ejecutor no cruza: aclara qué pide y vuelve a pedir el token.

**Un token, una compuerta.** Cada `Aprobado, procede` autoriza solo la compuerta abierta al pedirlo. Ninguno se hereda,
y las autorizaciones intermedias (un vacío de la spec, un archivo fuera de la tabla) no cubren ninguna compuerta. El
ejecutor pide cada compuerta por su nombre y presenta antes el diff o el estado completo. Tras el veredicto del revisor
se detiene siempre: un APROBADO del revisor no es la aprobación de la compuerta de commit.

Un commit sin su token es una falla de proceso aunque su contenido sea correcto. Se registra en la novedad, y el humano
lo ratifica o lo revierte.

### 11.4 Orden de las compuertas

| Riesgo | Orden |
|---|---|
| BAJO | Edición, verificación, novedad y compuerta de commit. |
| MEDIO | Compuerta de pre-edición, edición, verificación, novedad, revisor de código y compuerta de commit. |
| ALTO | Lo de MEDIO, con el diff leído línea por línea y, antes del commit, el oráculo y su compuerta. |

### 11.5 Oráculos

Los tres tipos están en §5. Además:

- Un oráculo que comprueba una escritura dice qué rama corrió, si creó el dato o ya existía, y falla si la rama de
  escritura no corrió.
- En un guion de punta a punta, después de cada paso que termina bien se ejercita una acción más, para comprobar que la
  superficie sigue utilizable.
- El ejecutor entrega las salidas crudas, nunca un resumen ni un «pasó». Ningún ejecutor cruza su propio oráculo.

### 11.6 Cierre de la fase

1. La novedad se escribe antes del commit, con resultados reales (§13).
2. El prompt recibido se guarda íntegro en `prompts/ejecuciones/`: es la única prueba de lo que el ejecutor recibió.
3. El commit es atómico y por rutas explícitas, con la novedad y el prompt dentro, para que revertir la fase se lleve
   todo lo suyo.
4. El ejecutor termina con la línea exacta que su prompt le indica, que dice si la fase quedó cerrada o incompleta.
5. No sigue a la fase siguiente.

La verificación funcional la corre el ejecutor y registra el resultado real. Las órdenes de una ficha se redactan como
acciones suyas («ejecuta y guarda la salida»), nunca como instrucciones sin sujeto.

## 12. Los revisores

### 12.1 El revisor de código

`revisor-diff` (`.claude/agents/revisor-diff.md`) revisa el diff de toda fase de riesgo MEDIO o ALTO, antes de la
compuerta de commit.

- **Qué recibe:** el diff completo de la fase, la spec copiada en el prompt de ejecución, la Constitución y la novedad
  en curso. Nada más. Ese es el sentido del contexto limpio: revisa lo que el diff es, no lo que el ejecutor cree que es.
- **El foco viaja en la invocación:** dónde vive el riesgo de esta fase. Sin spec no hay nada contra lo que comparar el
  diff, y el veredicto lo dice.
- **Con qué modelo:** uno distinto y superior al del ejecutor (§3.2).
- **Qué emite:** el veredicto, APROBADO o NO APROBADO; los hallazgos por severidad (bloqueantes, mayores y menores), cada
  uno con su archivo, su línea y la regla que viola; la lista de lo que revisó sin hallazgo; lo que no pudo verificar;
  la línea `NV-CRITERIO:`, que nombra todo criterio sin evidencia ejecutada, y una línea de calibración. Un «todo bien»
  sin la lista de lo revisado no cruza la compuerta.
- **`NV-CRITERIO:`** si no dice «ninguno», la fase no se commitea.
- **La calibración** dice si el diff hace más o menos de lo que la spec pide. Es información para quien aprueba: por sí
  sola no convierte un APROBADO en NO APROBADO.
- **Dónde queda:** el veredicto íntegro va a la novedad. Sin él, una fase MEDIO o ALTO no está cerrada, porque no se
  podría distinguir «corrió y no se registró» de «se saltó».
- **Bloqueantes y mayores:** los corrige el ejecutor, agrega la prueba que los vigila y presenta el delta al revisor en
  una segunda ronda. Las dos rondas se registran.
- **Qué no es:** no sustituye al oráculo, que comprueba la realidad, ni al humano, que juzga el criterio. No edita, no
  commitea y no rediseña: señala el problema, la línea y la regla.

**Un resumen declara qué omite.** El ejecutor presenta la compuerta con un resumen del veredicto, y la decisión se toma
sobre ese resumen. Por eso el resumen cierra con una línea del tipo «veredicto íntegro en la novedad, incluidos la
calibración y lo verificado sin hallazgo». Sin ella, un campo que falta en el resumen no se distingue de uno que el
revisor no emitió.

### 12.2 El revisor de planes

`revisor-plan` (`.claude/agents/revisor-plan.md`) lo llama el planificador antes de commitear su plan. Corre en un clon
desechable lo que el plan prescribe y contrasta sus anclas, sus pruebas, sus tablas de archivos y sus permisos con el
repositorio real. Usa un modelo distinto y superior al del planificador (§3.2).

No aprueba el plan: su veredicto, que va íntegro al final del plan, es un insumo para el planificador y para el humano.

## 13. La novedad

`novedades/novedades-<Tema>-V<n>.md` es la bitácora del plan: una apertura y una entrada por fase, escrita por quien hizo
el trabajo, antes del commit.

### 13.1 La apertura

La escribe el planificador al crear el plan:

```
## Plan-<Tema>-V<n> — creado, F1 es el próximo paso
- Autor del plan: <modelo real>
- Análisis de origen: analisis/Analisis-<Tema>-V<n>.md
- Alcance: <qué construye>
- Decisiones firmes del humano: <las que el ejecutor no discute>
- Hallazgos bloqueantes del análisis: <cómo se resolvió cada uno; «ninguno» si ninguno>
- Riesgo por fase: <fase, riesgo y compuertas>
- F1 puede ejecutarse sin preguntas previas: <sí, o qué falta>
```

### 13.2 La entrada de cada fase

```
## F<n> — <título> (<fecha>, <modelo real>)
- Estado: CERRADA | INCOMPLETA — <pendiente>
- Qué se hizo: <en tres líneas>
- Problemas y solución:
- Desviaciones de la ficha: <qué cambió y por qué; «ninguna» si ninguna>
- Verificación F<n>: <cada orden, su resultado REAL y su archivo>
- Alcanzabilidad: <quién puede usar lo que la fase tocó y por dónde llega>
- Mutaciones: <qué se rompió, qué prueba cayó>
- Evidencia: <lista de scratchpad/<fase>/ con sha256>
- Criterios: <cada [ ] con su evidencia> · tabla «criterio → orden → archivo» si la fase cierra un C<n>
- Revisor: <veredicto ÍNTEGRO, con su primera línea>
- Compuertas: <cada una, quién dio el token y a qué hora>
- Duración: declarada <n> min · medida <n> min, por tramos
- Información para las fases siguientes:
- Omite: <qué no cuenta esta entrada>
```

## 14. La aceptación

Cuando cierra la última fase, el humano recorre §9 del plan: cada criterio `C<n>` con su orden y su archivo de
evidencia. Las capturas de pantalla las mira él. Si acepta, lo escribe en la novedad y hace el push. Un plan cuyas fases
cerraron y que no se aceptó no está terminado.

## 15. Cuando algo sale mal

- **El ejecutor se detiene** ante cualquier diferencia entre la spec y la realidad. Es el comportamiento correcto.
- **El generador frena** cuando la respuesta no está escrita en ninguna fuente. Deja un `CASO`.
- **El humano dictamina** en `orquestacion/precondiciones/<fase>.md` y, si sirve para más casos, en
  `orquestacion/PRECEDENTES.md`.
- **Lo que una fase corrige y el plan no previó se legisla**: en `CLAUDE.md`, en el perfil o como precedente.
- Ante frenos repetidos de la misma familia, se busca la causa antes de dictar otra repetición.

### 15.1 Una fase que se interrumpe

Si la sesión se agota o se corta a media fase:

1. Al volver, `git status --short`. El último commit es siempre un estado sano.
2. La decisión es del humano, y tiene dos salidas: terminar la fase en una sesión nueva, o descartar lo que quedó sin
   commitear y empezarla de cero.
3. Nunca se commitea un estado a medias.
4. El incidente se anota en la novedad de la fase.

En un plan orquestado, la primera salida es `bash orquestacion/correr-plan.sh <fase> <última> retomar`.

## 16. Convenciones del chat de decisiones

Rigen la conversación entre el humano y el chat que redacta los prompts. Están escritas para que una conversación larga
no las erosione: el chat las relee al empezar cada sesión.

1. **Nombres completos, nunca ambiguos.** Una palabra con más de un referente posible va calificada: «el contexto de
   esta conversación», «la ventana de contexto de la sesión de Claude Code». Los archivos se citan por su ruta completa
   la primera vez que aparecen. Si el humano tiene que adivinar a qué se refiere algo, la regla se incumplió.
2. **Todo bloque para copiar está cerrado y completo.** Se copia tal cual y funciona, sin huecos del tipo «ajusta esto».
   Si falta un dato que solo el humano conoce, el chat lo pregunta primero y entrega el bloque ya lleno.
3. **Los actos del humano llevan órdenes exactas.** Cuando una tarea es suya, el chat le da las órdenes ejecutables, no
   una descripción de lo que habría que correr.
4. **El chat puede editar un archivo que el humano le pase.** El humano lo recibe de vuelta, lo instala y lo commitea.
   Es la forma normal de cambiar un archivo de control con ayuda.
5. **Respuestas a la medida del pedido.** Una pregunta operativa recibe una respuesta operativa. El análisis largo se
   reserva para cuando se pide criterio o hay un riesgo que argumentar.

## 17. Referencias rápidas

- **Constitución:** `CLAUDE.md`. **Ley:** este archivo. **Datos y recetas del proyecto:** `docs/PERFIL-PROYECTO.md`.
- **Plantillas de prompt:** `orquestacion/PLANTILLA-ANALISTA.md` (§8), `PLANTILLA-PLANIFICADOR.md` (§9) y
  `PLANTILLA-EJECUTOR.md` (§10).
- **Orquestación:** `orquestacion/README.md`. **Casos ya resueltos:** `orquestacion/PRECEDENTES.md`.
- **Instalación:** `INSTALACION.md`. **Manual para quien empieza:** `MANUAL.html`.
