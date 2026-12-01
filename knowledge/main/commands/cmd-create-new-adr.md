---
name: cmd-create-new-adr
description: Redacta un ADR nuevo a partir de una decisión
---

Crea un ADR para la siguiente decisión: $ARGUMENTS

1. Lee `.agents/decisions/README.md`: nombre del archivo, estructura, regla de enmiendas e índice.
2. Usa el siguiente número `ADR####` libre del índice. Si la decisión corrige parcialmente un ADR
   existente, crea una enmienda `[V<n>]` en lugar de un ADR nuevo.
3. Si falta contexto u opciones consideradas, pregúntame antes de escribir.
4. Agrega la fila en el índice de `.agents/decisions/README.md` (o la versión en "Enmiendas").

Muéstrame el ADR y espera mi aprobación antes de escribir.
