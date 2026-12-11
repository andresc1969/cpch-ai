# proyecto.sh — lo que los hooks y el lanzador necesitan saber de ESTE proyecto. Lo escribe el humano.
# ⚠️ Solo asignaciones CLAVE="valor". Los hooks lo cargan con `.`: no pongas aquí nada que haga otra cosa.
#
# RUTAS_DE_CODIGO: carpetas o archivos, separados por espacios, donde vive el código y sus pruebas (por ejemplo "src tests").
#   Mientras ninguna tenga archivos, el hook de cierre no verifica nada: todavía no hay código.
RUTAS_DE_CODIGO=""
# COMANDO_SUITE: la orden que corre la suite entera, desde la raíz del repositorio. Tiene que salir 0 solo si TODO pasó,
#   imprimir algo, y fallar (no saltarse nada) si le falta una herramienta. Con código y sin esta orden, el cierre sale rojo.
COMANDO_SUITE=""
# COMANDO_EDICION: una verificación rápida tras cada edición; recibe la ruta editada en la variable ARCHIVO. Vacía, no hace
#   nada. Si la pila tiene compilador, analizador o chequeo de tipos, va aquí: lo que una regla suya prohíbe no depende de
#   que alguien lea un texto.
#   Ejemplo: 'case "$ARCHIVO" in *.py) python3 -c "import sys; compile(open(sys.argv[1]).read(), sys.argv[1], \"exec\")" "$ARCHIVO";; esac'
COMANDO_EDICION=""
# COMANDO_EVIDENCIA: opcional. La orden que comprueba, al cerrar la última fase de un plan, que cada criterio tiene su evidencia
#   en disco. Sale 0 solo si la tabla está completa. Sin ella, el lanzador recuerda al humano que la compruebe a mano.
COMANDO_EVIDENCIA=""
