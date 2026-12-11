# Instalación: descargar, instalar y verificar lo que el método necesita

Esto lo hace **una persona, una vez por máquina**. Ningún agente instala nada: si a un agente le falta una herramienta,
se detiene y te dice cuál.

- Sistema: Linux, o Windows con WSL 2 (Ubuntu). Las órdenes son para Ubuntu o Debian.
- Todas las órdenes se corren en la terminal de Linux (en Windows, la de WSL), salvo la del paso 1.
- Al final hay un bloque que comprueba todo de una vez (paso 7). Puedes correrlo antes de empezar para ver qué te falta.

| Qué | Para qué | Obligatorio |
|---|---|---|
| WSL 2 | Tener Linux en Windows | Solo en Windows |
| git, bash, python3 y las utilidades base | Los hooks y los guiones de `orquestacion/` | Sí |
| Claude Code | Las sesiones de los agentes | Sí |
| Herdr | Los dos paneles de la orquestación | Sí, para correr planes orquestados |
| Playwright y Chromium | Las pruebas de pantalla | Solo si el proyecto tiene pantallas |

## 1. WSL 2 (solo en Windows)

En PowerShell, como administrador:

```powershell
wsl --install
```

Reinicia, abre «Ubuntu» desde el menú de inicio y crea tu usuario. Verificación, en PowerShell:

```powershell
wsl -l -v
```

La columna `VERSION` de tu distribución debe decir `2`.

Guarda los repositorios donde los vayas a abrir siempre por la misma ruta, con las mismas mayúsculas.

## 2. Herramientas base

```bash
sudo apt update
sudo apt install -y git bash python3 python3-pip gawk grep sed findutils util-linux coreutils procps curl
```

Verificación:

```bash
git --version && bash --version | head -1 && python3 --version
```

Python tiene que ser 3.10 o superior (los hooks se probaron con 3.10).

Dile a git quién eres, si no lo has hecho:

```bash
git config --global user.name  "Tu Nombre"
git config --global user.email "tu@correo"
```

## 3. Claude Code

Necesitas una cuenta de Claude con acceso a Claude Code.

```bash
curl -fsSL https://claude.ai/install.sh | bash
```

Abre una terminal nueva y verifica:

```bash
claude --version
claude doctor
```

Si la terminal dice que no encuentra `claude`, la carpeta `~/.local/bin` no está en tu `PATH`: agrégala y abre otra
terminal. La primera vez que corras `claude` te pedirá iniciar sesión.

Página oficial: https://code.claude.com/docs/en/setup

## 4. Herdr

```bash
curl -fsSL https://herdr.dev/install.sh | sh
herdr integration install claude
```

La segunda orden conecta Herdr con Claude Code, para que sepa cuándo un agente trabaja, espera o terminó.
Verificación:

```bash
herdr --version
```

Página oficial: https://herdr.dev

## 5. Playwright y Chromium (solo si el proyecto tiene pantallas)

La versión es exacta, a propósito: una prueba de pantalla que pasa con un navegador y falla con otro no sirve de
evidencia. Estas son las versiones con las que el método se probó; si usas otras, anótalas en el perfil.

```bash
pip3 install --user --break-system-packages 'playwright==1.62.0'
PLAYWRIGHT_SKIP_BROWSER_GC=1 python3 -m playwright install --only-shell chromium
```

- `PLAYWRIGHT_SKIP_BROWSER_GC=1` evita que la instalación borre navegadores que otro proyecto de la máquina usa.
- Si al verificar el navegador no arranca porque faltan bibliotecas del sistema, instálalas con
  `sudo python3 -m playwright install-deps chromium` y verifica otra vez.

Verificación (abre el navegador de verdad y dice su versión):

```bash
python3 - <<'PY'
import playwright
from importlib.metadata import version
from playwright.sync_api import sync_playwright
print("playwright", version("playwright"))
with sync_playwright() as p:
    b = p.chromium.launch()
    print("chromium", b.version)
    b.close()
PY
```

Debe imprimir `playwright 1.62.0` y `chromium 151.0.7922.34`.

Si tu proyecto usa otra herramienta de pruebas de pantalla, instálala aquí y declárala en el perfil.

## 6. Lo propio de tu proyecto

El lenguaje, el gestor de paquetes, la base de datos, Docker: lo que tu pila pida. Cada cosa que instales, con su
versión y la orden que la comprueba, va a la tabla «Requisitos» de `docs/PERFIL-PROYECTO.md`.

## 7. Verificar todo de una vez

Desde la raíz del repositorio. Solo mira: no instala ni cambia nada.

```bash
bash <<'VERIFICAR'
falta=0
ok()  { printf '  OK     %-12s %s\n' "$1" "$2"; }
mal() { printf '  FALTA  %-12s %s\n' "$1" "$2"; falta=$((falta+1)); }
opc() { printf '  (opc)  %-12s %s\n' "$1" "$2"; }
echo "Base:"
for b in git bash python3 awk grep sed xargs flock sha256sum stat mktemp nproc comm pgrep timeout realpath tee; do
  if command -v "$b" >/dev/null 2>&1; then ok "$b" "$(command -v "$b")"; else mal "$b" "paso 2"; fi
done
if python3 -c 'import sys; sys.exit(0 if sys.version_info >= (3,10) else 1)' 2>/dev/null; then ok "python3" "$(python3 --version 2>&1)"; else mal "python3" "hace falta 3.10 o superior"; fi
if [ -n "$(git config user.name)" ] && [ -n "$(git config user.email)" ]; then ok "git usuario" "$(git config user.name)"; else mal "git usuario" "git config --global user.name / user.email"; fi
echo "Agentes:"
if command -v claude >/dev/null 2>&1; then ok "claude" "$(claude --version 2>&1 | head -1)"; else mal "claude" "paso 3"; fi
if command -v herdr  >/dev/null 2>&1; then ok "herdr"  "$(herdr --version 2>&1 | head -1)";  else mal "herdr"  "paso 4"; fi
echo "Pantallas (solo si el proyecto las tiene):"
v="$(python3 -c 'from importlib.metadata import version; print(version("playwright"))' 2>/dev/null)"
if [ -n "$v" ]; then
  ok "playwright" "$v"
  c="$(python3 -c '
from playwright.sync_api import sync_playwright
with sync_playwright() as p:
    b = p.chromium.launch(); print(b.version); b.close()' 2>/dev/null)"
  if [ -n "$c" ]; then ok "chromium" "$c"; else mal "chromium" "no arranca: paso 5"; fi
else
  opc "playwright" "no instalado: paso 5, si hay pantallas"
fi
echo "Repositorio:"
if [ -f orquestacion/config.sh ] && [ -f .claude/settings.json ]; then
  ok "raíz" "$(pwd)"
  for f in .claude/hooks/*.sh orquestacion/*.sh; do bash -n "$f" 2>/dev/null || mal "$f" "error de sintaxis"; done
  python3 -c 'import json; json.load(open(".claude/settings.json"))' 2>/dev/null && ok "settings" ".claude/settings.json" || mal "settings" "no es JSON válido"
  . orquestacion/config.sh
  if command -v herdr >/dev/null 2>&1; then
    for a in "$AGENTE_GENERADOR" "$AGENTE_EJECUTOR"; do
      if herdr agent get "$a" >/dev/null 2>&1; then ok "agente" "$a"; else opc "agente" "$a todavía no existe en Herdr (orquestacion/README.md)"; fi
    done
  fi
else
  mal "raíz" "corre esto desde la raíz del repositorio"
fi
echo
if [ "$falta" -eq 0 ]; then echo "TODO LISTO"; else echo "FALTAN $falta"; fi
VERIFICAR
```

La última línea dice `TODO LISTO` o `FALTAN <n>`. Las líneas `(opc)` no cuentan: son lo que solo hace falta en algunos
proyectos o más adelante.

## 8. Después

1. Copia a la tabla «Requisitos» de `docs/PERFIL-PROYECTO.md` las versiones que el paso 7 imprimió.
2. Sigue con `README.md`, «El primer día».

Cuando actualices una herramienta, corre otra vez el paso 7 y corrige la tabla. Las versiones de Playwright y Chromium
se cambian juntas y a propósito, nunca por una actualización automática.
