<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/logo-cpch-claro.png">
  <img src="docs/logo-cpch.png" alt="CPCH" width="200">
</picture>

# Repositorio de inicio

Un repositorio vacío de código y listo para desarrollar un proyecto de software con agentes de Claude Code, bajo un
método de roles separados, fases pequeñas, compuertas y evidencia en disco. No está orientado a ningún tipo de proyecto:
la pila, las pruebas y las reglas propias las pones tú.

- La Constitución: `CLAUDE.md`. La Ley: `docs/INSTRUCCIONES.md`. Lo propio de tu proyecto: `docs/PERFIL-PROYECTO.md`.
- Si es tu primera vez, abre `MANUAL.html` en el navegador.
- Si tu proyecto ya existe, abre `MANUAL-ADOPCION.html`: cómo llevar el método a un repositorio con código e historia.
- La orquestación (un plan que corre solo, fase por fase): `orquestacion/README.md`.

## Qué trae

| Ruta | Qué es |
|---|---|
| `INSTALACION.md` | Cómo instalar y verificar todo lo que el método necesita en la máquina: empieza aquí. |
| `MANUAL.html` | El manual para quien empieza: qué es cada cosa y cómo se usa. Se abre en el navegador. |
| `MANUAL-ADOPCION.html` | El manual para adoptar el método en un repositorio que ya existe. Se abre en el navegador. |
| `CLAUDE.md` | La Constitución: las reglas que rigen en toda sesión. Solo las escribes tú. |
| `docs/INSTRUCCIONES.md` | La Ley: el flujo, los roles, los formatos y el protocolo de cada fase. Crece con tu proyecto. |
| `docs/PERFIL-PROYECTO.md` | Plantilla en blanco: qué es el proyecto, su pila, sus requisitos, sus recetas. |
| `.claude/settings.json` | Permisos: qué puede y qué no puede hacer un agente. |
| `.claude/hooks/` | Tres verificadores: protege los archivos de control, verifica tras cada edición y corre la suite al cerrar cada turno. |
| `.claude/agents/` | Los dos revisores: `revisor-diff` y `revisor-plan`. |
| `orquestacion/` | Los guiones, la configuración, las plantillas de prompt, la orden del generador, permisos y precedentes. |
| `analisis/`, `implementaciones/`, `novedades/`, `prompts/` | Donde quedan los artefactos de cada plan. |

## El primer día

1. **Dale nombre.** Copia o clona este repositorio con el nombre de tu proyecto y pon su prefijo en `PREFIJO`, en
   `orquestacion/config.sh`: de él salen los nombres de sus agentes, y dos repositorios de la misma máquina no pueden
   compartirlo. En ese archivo están también el modelo y el esfuerzo de cada rol.
2. **Completa el perfil** (`docs/PERFIL-PROYECTO.md`): qué es, la pila, la estructura y los requisitos.
3. **Instala los requisitos** tú mismo, con `INSTALACION.md`, y comprueba todo con el bloque de su paso 7. Si el
   proyecto tiene pantallas, aquí entran el navegador de pruebas y su biblioteca. Ningún agente instala nada.
4. **Declara las pruebas** en `orquestacion/proyecto.sh`: `RUTAS_DE_CODIGO` y `COMANDO_SUITE`. Mientras no haya código,
   el hook de cierre no verifica nada. En cuanto haya código, exige la suite en verde al cerrar cada turno; con código y
   sin `COMANDO_SUITE`, sale en rojo. Si la pila tiene compilador, analizador o chequeo de tipos, ponlo en
   `COMANDO_EDICION`: corre tras cada edición y frena el error en el momento en que se escribe.
5. **Ajusta la Constitución** si tu proyecto lo pide: los invariantes propios van a `CLAUDE.md`, en un commit propio que diga qué cambió y por qué.
6. **Commitea la fundación** y, si quieres, agrega el remoto. El push siempre es tuyo.
7. **Primer análisis.** En una conversación aparte (el chat de decisiones) redacta el prompt de análisis desde
   `orquestacion/PLANTILLA-ANALISTA.md`. Abre la sesión con `bash orquestacion/abrir-sesion.sh analista`, que le da el modelo y el esfuerzo de `config.sh`, y pega ahí el
   prompt. Lee el análisis y responde sus decisiones abiertas.
8. **Primer plan.** Igual, con `bash orquestacion/abrir-sesion.sh planificador`: el prompt sale de
   `orquestacion/PLANTILLA-PLANIFICADOR.md`, con tus decisiones copiadas. El planificador invoca a `revisor-plan` antes de commitear.
9. **P-F1.** Corre el bloque de §2.6 del plan: apunta `orquestacion/config.sh` al plan y deja
   `orquestacion/precondiciones/F1.md`.
10. **Arma los paneles y corre el plan:** en el shell de un espacio de Herdr, `bash orquestacion/armar-paneles.sh` y
    después `bash orquestacion/correr-plan.sh F1 <última>` (antes, lee `orquestacion/README.md`).
11. **Acepta.** Recorre §9 del plan con la evidencia en la mano. Mira tú las capturas. Escribe la aceptación y haz push.

Consejo para el primer plan: que su primera fase deje el esqueleto que arranca, una prueba que pasa, la orden de la
suite y, si la pila lo tiene, el analizador configurado. Todo lo demás se apoya en eso.

## Lo que todavía no trae

Dilo en voz alta antes de empezar, para no descubrirlo a mitad de un plan:

- **No instala ni comprueba requisitos.** La tabla del perfil la llenas y la verificas tú.
- **No trae un corredor de pruebas ni un comprobador de evidencia.** `COMANDO_SUITE` y `COMANDO_EVIDENCIA` son los de tu
  proyecto. Sin `COMANDO_EVIDENCIA`, al cerrar la última fase el lanzador te recuerda que compruebes a mano la tabla
  «criterio → orden → archivo».
- **No crea el espacio de Herdr.** `orquestacion/armar-paneles.sh` arma los dos paneles y sus agentes, pero se corre
  desde el shell de un espacio que abres tú.
- **Corre un plan a la vez**, y solo si ninguna otra orquestación corre en la máquina.
- **No se actualiza solo.** Es una copia: las mejoras posteriores del método hay que traerlas a mano.
- **La orquestación es para Linux o WSL** con bash, y necesita Herdr.

## Reglas que conviene saber de memoria

- El único texto que cruza una compuerta es «Aprobado, procede».
- Si algo no coincide con lo escrito, el agente se detiene. No es un fallo: es el método funcionando.
- Lo que no dejó archivo en `scratchpad/<fase>/`, no se hizo.
- Los archivos de control (`CLAUDE.md`, `docs/PERFIL-PROYECTO.md`, `docs/INSTRUCCIONES.md`, `.claude/`, `orquestacion/`) solo
  los escribes tú.
- Cuando corrijas a un agente, busca primero la comprobación que lo habría impedido: una prueba o una regla del
  analizador. La regla escrita queda para lo que exige juicio. Este repositorio nace con mucho texto y poco código; si
  con el tiempo las reglas escritas crecen y las comprobaciones no, el proyecto va al revés.
- Las skills propias del proyecto van en `.claude/skills/` de este repositorio: viajan con él y solo se cargan al
  trabajar aquí. Las de tu cuenta de Claude se cargan en todas tus sesiones, en cualquier proyecto; si una se activa
  aquí sin venir al caso, acótala o desactívala en tu cuenta, no en este repositorio.
