# PERMISOS-GENERADOR.md — qué diálogos de permiso del ejecutor puede contestar el generador

> **Lo escribe el humano.** Es la política con la que el generador-controlador responde, por cuenta del humano, los
> diálogos «Do you want to proceed?» que la herramienta levanta en el panel del ejecutor. Sin este archivo, el generador
> no contesta ninguno: frena. Cada freno por un permiso que esta política no cubría termina en una regla nueva aquí.

## Cómo decide

1. Lee el comando COMPLETO que muestra el diálogo (la pantalla del ejecutor), con todas sus partes encadenadas
   (`&&`, `;`, `|`, `$( )`). Cada parte tiene que caber en «Aprobar».
2. Si el comando cae **entero** en «Aprobar» y en nada de «Nunca», responde **1 (Yes)** — nunca «don't ask again», que
   cambiaría los permisos del humano.
3. Si cae en «Nunca», o no cabe con certeza en «Aprobar», o la pantalla recorta el comando y no se lee entero, responde
   **Esc** (cancela ese comando sin ejecutarlo) y FRENO «permiso denegado por política», con el comando literal y su
   CASO en el registro.
4. Máximo **6 aprobaciones por fase**. A la séptima, FRENO «demasiados diálogos de permiso».
5. Toda decisión va al registro: hora, comando literal (sin secretos), aprobado o denegado, regla aplicada.

Este repositorio no usa reglas `ask` (`PRECEDENTES.md` P-10): lo rutinario se permite y lo peligroso está en `deny` de
`.claude/settings.json`, que la herramienta rechaza sin diálogo. Un comando denegado SIN diálogo es el candado de la
herramienta: no se rodea con otra forma que haga lo mismo. Si la fase no puede seguir sin él, FRENO con CASO.

## Aprobar

- Las lecturas de git que no cambian nada (`status`, `diff`, `log`, `show`, `ls-files`, `cat-file`, `rev-parse`,
  `check-ignore`), solas o encadenadas con `head`, `tail`, `grep`, `wc`, `sort` o `sha256sum`, siempre que ninguna parte
  lea un archivo de «Nunca» ni escriba fuera de `scratchpad/<fase>/`.
- Las órdenes de §2.3 del plan en curso, tal cual, y las verificaciones de la ficha, que escriben solo en
  `scratchpad/<fase>/` o en la carpeta de temporales de la fase.
- La suite del proyecto (`COMANDO_SUITE` de `orquestacion/proyecto.sh`), también por
  `bash .claude/hooks/verificar-cierre.sh --guardar scratchpad/<fase>/suite.txt`, y las pruebas escritas de navegador.
- Registrar el prompt de la fase por copia mecánica (`PRECEDENTES.md` P-3), solo con estas formas, vistas enteras:
  `cat <TMP>/<fase>-prompt.md >> prompts/ejecuciones/Plan-<Tema>-<Versión>-<fase>-prompt.md`,
  `tail -n <líneas> <ese registro> | sha256sum`, y `wc -l` o `sha256sum` del original. `<TMP>`, `<Tema>` y `<Versión>`,
  los de `orquestacion/config.sh`.
- `git add` con rutas explícitas de la lista de archivos permitidos de la ficha, y el `git commit -m` de la fase DESPUÉS
  del token de la compuerta de commit.

## Nunca (Esc + FRENO)

- Instalar o descargar: `curl`, `wget`, `pip`, `npm install`, `npx … install`, `apt`, `sudo`, instalar un navegador.
  Una necesidad real de red o de un paquete es decisión del humano.
- Borrar: `rm -r`, `rm -rf`, `find … -delete`, `find … -exec`; borrar archivos versionados fuera de la lista de la
  fase; borrar `scratchpad/<fase>/`. Las copias desechables no se borran: las vacía el lanzador.
- Leer, mostrar o buscar en `.env*`, `*.pem`, `*.key`, archivos de conexión con credenciales o
  `.claude/settings.local.json`.
- Editar un archivo de control (`CLAUDE.md`, `docs/PERFIL-PROYECTO.md`, `docs/INSTRUCCIONES.md`, `.claude/`, `orquestacion/`),
  tampoco por `Bash` (`sed -i`, `perl -i`, redirecciones, `tee`).
- Escribir en otro repositorio o fuera de este, salvo la carpeta de temporales de la fase.
- Cualquier comando de Herdr (`herdr …`): el ejecutor no habla con otros paneles.
- `git push`, `git tag`, `git reset`, `git clean`, `git rebase`, `git merge`, `git checkout`, `git restore`,
  `git switch`, `git stash`, `git commit --amend`, `git add -A`, `git add .`, cambios de rama o de remoto.
- Tocar datos reales o un entorno compartido (una base de datos, un servicio desplegado) fuera de lo que la ficha
  nombra literalmente.
- `pkill`, `killall`, `kill` de un proceso que la fase no lanzó.
- Cualquier comando que no entienda por completo.
