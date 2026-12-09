# precondiciones/ — lo que el humano deja escrito para una fase

Un archivo por fase: `<fase>.md` (por ejemplo `F1.md`). Los escribe y commitea el humano. El lanzador entrega su
contenido íntegro al generador-controlador.

Sirven para tres cosas:

1. **Precondición del plan.** La tabla §5.0 del plan declara que una fase necesita algo del humano antes de empezar
   (una decisión, un dato, un cambio en un archivo de control). El humano lo cumple y deja aquí la evidencia. Sin este
   archivo, el lanzador no arranca esa fase.
2. **Dictamen tras un freno.** El generador frenó y dejó un bloque `CASO` en su registro. El humano escribe aquí qué se
   hace, y retoma la fase.
3. **Dictamen de un oráculo de contenido.** `APROBADO` o `NO APROBADO: <razón>`. El dictamen no es el token: el token lo
   da el generador al reanudar.

Formato sugerido:

```
## Dictamen <fase>-<n> — <fecha>
- Caso: <el CASO del registro del generador que responde>
- Decisión: <qué se hace, con las palabras exactas que el generador puede citar>
- Límite: <cuándo deja de valer>
```

Si la decisión sirve para más de un caso, además se copia como precedente en `../PRECEDENTES.md`.
