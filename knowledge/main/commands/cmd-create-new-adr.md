---
name: cmd-create-new-adr
description: Redacta un ADR nuevo a partir de una decisión
---

Crea un ADR para la siguiente decisión: $ARGUMENTS

1. Lee `../../loom/knowledge/main/context/decisions/` y `../../loom/knowledge/main/templates/ADR.md`:
   nombre del archivo, estructura, regla de enmiendas e índice.
2. Usa el siguiente número `ADR####` libre de la carpeta. Si la decisión corrige parcialmente un ADR
   existente, crea una enmienda `[V<n>]` en lugar de un ADR nuevo.
3. Si falta contexto u opciones consideradas, pregúntame antes de escribir.
4. Crea el archivo como `context/decisions/ADR####-<slug>.md` (slug en minúsculas con guiones); si
   hay un índice, agrega la fila (o la versión en "Enmiendas").

Muéstrame el ADR y espera mi aprobación antes de escribir.
