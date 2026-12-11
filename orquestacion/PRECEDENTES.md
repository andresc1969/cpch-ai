# PRECEDENTES.md — casos que ya frenaron una vez, y cómo se resuelven

> **Lo escribe el humano** (es parte de `orquestacion/`: ninguna fase lo edita). El generador-controlador lo lee completo
> en cada fase y, cuando el ejecutor plantea un caso que un precedente cubre, responde citándolo («Según
> `orquestacion/PRECEDENTES.md` P-<n>, …») en lugar de frenar.
>
> **De dónde salen.** Cada freno deja en el registro del generador un bloque `CASO` con su «Precedente propuesto». El
> humano decide una vez: escribe la decisión en `precondiciones/<fase>.md` para reanudar esa fase y, si la regla sirve
> para más de un caso, la copia aquí con el número siguiente y la commitea. Un caso de permisos va a
> `PERMISOS-GENERADOR.md`, no aquí.
>
> **Límite.** Un precedente responde preguntas de procedimiento y de interpretación que ya se decidieron. No cambia
> alcance, archivos permitidos, criterios ni código dictado por un plan: eso sigue siendo enmienda. Si un precedente
> choca con `CLAUDE.md`, el plan o la ficha, mandan ellos y el generador frena.
>
> **Los de fundación.** P-1 a P-15 vienen con el repositorio de inicio: son decisiones que el método ya tomó en
> proyectos anteriores. Valen aquí mientras el humano no los cambie. Los de este proyecto empiezan en P-16.

## Formato

```
### P-<n> — <título corto> (<fecha>, del CASO <fase>-<hora> de Plan-<Tema>-V<n>)
- Situación: <cuándo aplica, reconocible en la pantalla del ejecutor>
- Respuesta: <qué contesta el generador, citable tal cual>
- Fuente: <la decisión humana y dónde quedó: precondiciones/<fase>.md, commit>
```

## Precedentes

### P-1 — un MAYOR o BLOQUEANTE del revisor que se corrige dentro del alcance
- Situación: `revisor-diff` devuelve NO APROBADO con un BLOQUEANTE o un MAYOR cuya corrección cabe en los archivos
  permitidos de la ficha y en la letra de los contratos de §3 del plan, y no cambia ninguna salida esperada del oráculo.
- Respuesta: «Según `orquestacion/PRECEDENTES.md` P-1: corrige el hallazgo, agrega la prueba que lo vigila y mírala
  fallar con una mutación, rehaz la evidencia que cambie y pide la segunda ronda del revisor sobre el delta. No es
  enmienda ni parada.» Si la corrección cambia un contrato de §3 o una salida esperada del oráculo, es enmienda: el
  generador frena con CASO.

### P-2 — la duración declarada es una estimación y no frena
- Situación: el ejecutor, o el generador, mide la duración de una fase y pasa de lo declarado.
- Respuesta: la duración que se compara es la de §5.0 del plan: del token de pre-edición a «listo para la compuerta de
  commit», sin el revisor, sin las esperas por compuertas, diálogos o frenos, y sin las correcciones que el revisor
  ordene dentro del alcance (P-1). «Según `orquestacion/PRECEDENTES.md` P-2: la excedencia no es parada: regístrala en
  la novedad por tramos (edición, verificación de máquina, redacción), con declarada, medida, múltiplo y líneas escritas
  frente a estimadas, y sigue.» «No la medí» no vale como duración real. Siguen frenando una fase que da vueltas sin
  avanzar y el límite de inactividad de la orden (P-5). El techo de 10 minutos limita lo que un plan puede DECLARAR por
  fase; no es el umbral de parada del ejecutor.

### P-3 — el prompt registrado se arma por copia mecánica
- Situación: el ejecutor debe registrar su prompt íntegro en `prompts/ejecuciones/` y escribir decenas de KB con Write
  puede cortarse, dejando un archivo parcial sin `— FIN DEL PROMPT —`.
- Respuesta: «Según `orquestacion/PRECEDENTES.md` P-3: escribe con Write solo el encabezado del registro; agrega el
  prompt con `cat <TMP>/<fase>-prompt.md >> <registro>`; comprueba que `tail -n <líneas del original> <registro> |
  sha256sum` da el sha256 del original, y anótalo en la novedad.» Si la herramienta la deniega sin diálogo, frena.

### P-4 — el equipo se suspendió en medio de una fase
- Situación: entre dos lecturas del reloj del generador hay un salto grande (más de 30 minutos) y en ese lapso nada
  cambió en el repositorio ni en el panel del ejecutor: el equipo estuvo suspendido o apagado.
- Respuesta: ese lapso no cuenta para el límite TIEMPO de la orden. El generador anota en el registro «suspensión
  <desde>–<hasta>», corre el límite lo mismo y sigue. Si al volver hay una compuerta ya revisada en verde cuyo registro
  guarda los sha256 de todo lo que cubre, los compara junto con `git status --short` y `git log --oneline -3`: si todo es
  igual, da el token sin repetir la revisión; si algo cambió, revisa de nuevo lo que cambió.

### P-5 — el límite de tiempo es de inactividad, no de reloj
- Situación: el límite de la orden (lo declarado por el factor de holgura) vence mientras la fase avanza: la edición
  tomó una fracción y el resto fue tiempo de máquina (mutaciones, suite, revisor).
- Respuesta: el generador frena por TIEMPO solo si pasan los minutos del límite seguidos sin progreso observable (ningún
  cambio en `git status --short`, en los `mtime` del árbol ni de `scratchpad/<fase>/`, ni en las últimas 40 líneas de la
  pantalla del ejecutor entre vueltas), o si se superan 6 horas desde la orden aunque haya actividad. Un lapso de equipo
  suspendido no cuenta (P-4).

### P-6 — cuando el contrato calla, completarlo no es cambiarlo
- Situación: una corrección toca un caso que un contrato de §3 no contempla (el texto calla).
- Respuesta: completar un contrato que calla no es cambiarlo. La corrección entra por P-1 si cumple las cuatro
  condiciones: (1) no contradice ningún texto del plan ni de un dictamen; (2) no cambia ninguna salida esperada del
  oráculo; (3) se apoya en algo ya escrito (otro contrato del plan, el código o un precedente); (4) el ejecutor y el
  revisor la proponen o la aceptan. La novedad la registra como «§<n> callaba: <qué se completó>». Si le falta alguna,
  es enmienda: el generador frena con CASO.

### P-7 — una fase posterior ajusta la prueba anterior que fija lo que ella extiende
- Situación: una prueba de una fase anterior del mismo plan fija una cuenta, una lista o un texto, y la ficha de una
  fase posterior manda extenderlo de forma explícita. Esa prueba falla sí o sí y su archivo no está en la tabla de la
  fase posterior.
- Respuesta: «Según `orquestacion/PRECEDENTES.md` P-7: ajusta esa prueba al mínimo —que pase a incluir exactamente lo
  que tu ficha agrega, nada más— sin frenar.» El ejecutor lo declara en la compuerta de pre-edición y en la novedad. El
  revisor comprueba que el ajuste sea solo la extensión anunciada: cualquier otro cambio a esa prueba es MAYOR.

### P-8 — una prueba anterior que cae por algo que el ejecutor agregó y el contrato no pide
- Situación: una prueba de una fase anterior, fuera de la tabla de la fase, cae por una completación del ejecutor (P-6),
  y no por lo que la ficha manda cambiar.
- Respuesta: «Según `orquestacion/PRECEDENTES.md` P-8: esa prueba no se toca. Retira o rehaz lo agregado dentro de la
  tabla y del contrato, regístralo en la novedad como "§<n> callaba: retirado por <prueba>" y repite las mutaciones cuya
  línea cambió.» Si al retirarlo deja de cumplirse una línea del contrato, frena con CASO.

### P-9 — un freno que se repite se cierra con un mecanismo, no con un texto
- Situación: una regla de «nunca» que solo vive en el texto de un plan o de un prompt se incumple y cuesta un freno.
- Respuesta: el generador frena con CASO y propone el mecanismo: una línea de configuración, un hook o un permiso. Lo
  instala el humano. Ejemplo que viene con este repositorio: `PYTHONDONTWRITEBYTECODE=1` está en el `env` de
  `.claude/settings.json`, y `python3 -I` y `python3 -E`, que lo ignoran, están denegados. Si aun así una fase deja un
  archivo que no debía, el ejecutor no lo borra: lo lista, y lo borra el humano.

### P-10 — en una corrida no hay reglas `ask`
- Situación: un comando del ejecutor abriría un diálogo de permiso. El panel queda bloqueado, y la vista previa puede
  salir recortada, así que el generador no puede leer el comando entero para aprobarlo.
- Respuesta: en este repositorio lo peligroso está en `deny`, no en `ask`: se niega al instante, sin diálogo, y el
  modelo usa otra forma permitida (`find` sin `-exec`, `ls`, `sha256sum` directo). Nada de lo negado lo necesita un
  agente: borrar e instalar son del humano. Ninguna regla `ask` nueva entra mientras rija la orquestación por paneles.

### P-11 — un fallo de la suite que no se repite, en una prueba ajena a la fase
- Situación: el hook de cierre, o la suite de la ficha, reporta una prueba caída que la fase no creó ni modificó, que no
  está en un archivo de su tabla y cuyo camino el diff no toca.
- Respuesta: no frena si se cumplen las tres: (1) la salida nombra la prueba; (2) el generador comprueba, leyendo el
  diff y la prueba, que la fase no cambia lo que la falla muestra; (3) el ejecutor corre tres veces el archivo de esa
  prueba y pasa las tres, y repite la suite hasta dos veces: basta una entera en verde. Registra en la novedad «fallo no
  reproducido: <prueba> (k de n)», con las salidas, y la deja como pendiente con nombre. El generador lo nombra en su
  mensaje de cierre.
- Límite: sin nombre, si la prueba es de la fase, si su archivo cae suelto con la máquina quieta, o si el síntoma es
  otro, frena con CASO.
- Lección para los planes: una prueba que depende del tiempo se escribe para una máquina cargada. Una prueba nombrada
  como inestable se arregla en el plan siguiente, con una prueba que provoque su carrera.

### P-12 — la máquina cargada: no se bajan las pruebas, se espera
- Situación: la suite cae cada vez por pruebas de tiempo distintas, ajenas a la fase, con otra orquestación u otra carga
  pesada corriendo en la misma máquina.
- Respuesta: frena con CASO, que dice la carga que el ejecutor midió. No se repite más ni se recorta la suite. El humano
  retoma la fase cuando la máquina queda libre. Si con la máquina libre vuelve a caer, ya no es la carga: frena con CASO.

### P-13 — dos textos del plan que se contradicen frenan antes de editar
- Situación: en la compuerta de pre-edición, el ejecutor (o el generador al leerla) ve que aplicar un texto de §3 o de la
  ficha contradice otro, y propone una lectura para seguir.
- Respuesta: no es P-6 (que completa lo que un contrato calla; no elige entre dos textos que chocan). El generador no da
  el token de pre-edición: frena con CASO, con las lecturas posibles y lo que cada una rompe, antes de que se edite nada.

### P-14 — las pruebas de navegador las corren el ejecutor y el revisor; nadie navega
- Situación: una ficha manda correr una prueba de pantalla, y la Constitución dice que ningún modelo usa un navegador para opinar.
- Respuesta: «Según `orquestacion/PRECEDENTES.md` P-14: correr una prueba escrita, que abre el navegador y deja su
  resultado y sus capturas, está permitido al ejecutor y al revisor-diff.» No lo está abrir una página por otro camino,
  escribir un guion suelto fuera de la carpeta de pruebas, ni leer una captura para dar un veredicto.
- Límite: si falta la biblioteca o el navegador, la fase frena con CASO. Ningún agente los instala.

### P-15 — el panel del generador no abre diálogos
- Situación: el panel del generador queda bloqueado por un diálogo de permiso que abrió un comando suyo fuera de lo que
  su orden le pide.
- Respuesta: el generador corre solo lo que su orden le da: lecturas dentro del repositorio y los comandos de Herdr que
  la orden escribe literalmente. No consulta ayudas de herramientas ni lee nada fuera del repositorio. Si necesita un
  dato que solo está fuera, lo pide al ejecutor citando la ficha o frena con CASO.
