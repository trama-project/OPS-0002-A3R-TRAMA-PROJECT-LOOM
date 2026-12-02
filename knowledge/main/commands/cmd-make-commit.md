---
name: cmd-make-commit
description: Redacta el mensaje de commit (solo texto) con los cambios del directorio
---

Arma el mensaje de commit para todos los cambios actuales del repositorio.

Antes de redactar:

1. Revisa **todo el directorio** en busca de cambios: `git status --short`, `git diff --stat` y, para
   los archivos dudosos, `git diff`. Incluye archivos modificados y nuevos (sin trackear); no asumas
   que solo hay lo que ya está en *staging*.
2. Agrupa y describe los cambios **a detalle pero sin verbosidad**: una línea por cambio aplicado, en
   imperativo. Si un cambio abarca varios archivos, agrúpalos en una sola línea.
3. Entrega el mensaje **solo como texto**, en un bloque de código listo para copiar. **No ejecutes
   `git add`, `git commit`, `git push` ni `git reset`.**

Formato del mensaje: el de `../../loom/knowledge/main/context/conventions.md`, sección **Git**. Si esa sección no define uno, utiliza este por defecto:

Formato del mensaje (tomado de `../../loom/knowledge/main/context/conventions.md`, sección **Git**):

```
<AUTHOR>:
- <change>
- <change>
...
```

- `<AUTHOR>` es el autor real en mayúsculas (p. ej. `JHON DOE`).
- Cada línea describe **un cambio aplicado**, en inglés.
- Sin prefijos tipo `feat:`/`fix:`.

Si algún cambio no queda claro, pregúntame antes de dar el mensaje por cerrado.
