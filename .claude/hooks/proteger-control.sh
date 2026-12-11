#!/usr/bin/env bash
# Hook PreToolUse (Edit|Write|MultiEdit|NotebookEdit): protege los archivos de control del repositorio.
# Bloquea: CLAUDE.md en cualquier directorio; docs/PERFIL-PROYECTO.md y docs/INSTRUCCIONES.md; .claude/settings.json,
# .claude/settings.local.json, .claude/hooks/** y .claude/agents/**; y orquestacion/** (del humano).
# Falla CERRADO: si no puede evaluar el evento, bloquea (exit 2). Compara sin mayúsculas, por los discos que no las distinguen.
set -uo pipefail

bloquear() {
  echo "BLOQUEADO: $1" >&2
  echo "Es un archivo de control: lo escribe el humano. Reporta el problema y DETENTE." >&2
  exit 2
}

command -v python3 >/dev/null 2>&1 || bloquear "falta python3; el hook no puede evaluar el evento."

veredicto="$(python3 -c '
import json, os, sys
try:
    evento = json.load(sys.stdin)
    ti = evento.get("tool_input") or {}
    ruta = ti.get("file_path") or ti.get("notebook_path") or ti.get("path") or ""
    if not ruta:
        print("ERROR: el evento no trae ruta de archivo")
        sys.exit(0)
    raiz = os.path.realpath(os.environ.get("CLAUDE_PROJECT_DIR") or os.getcwd()).lower()
    completa = ruta if os.path.isabs(ruta) else os.path.join(raiz, ruta)
    candidatas = {os.path.normpath(completa), os.path.realpath(completa)}
    def protegida(p):
        p = p.replace("\\", "/").lower()
        if p.rstrip("/").split("/")[-1] == "claude.md":
            return True
        rel = os.path.relpath(p, raiz).replace("\\", "/")
        if rel.startswith("../"):
            return False
        return (rel in (".claude/settings.json", ".claude/settings.local.json", "docs/perfil-proyecto.md", "docs/instrucciones.md")
                or rel.startswith(".claude/hooks/") or rel.startswith(".claude/agents/")
                or rel == "orquestacion" or rel.startswith("orquestacion/"))
    print("BLOQUEAR" if any(protegida(p) for p in candidatas) else "PERMITIR")
except Exception as e:
    print("ERROR: " + type(e).__name__)
' 2>&1)" || bloquear "el evaluador del hook falló."

case "$veredicto" in
  PERMITIR) exit 0 ;;
  BLOQUEAR) bloquear "la ruta es un archivo de control." ;;
  *)        bloquear "no se pudo evaluar el evento (${veredicto})." ;;
esac
