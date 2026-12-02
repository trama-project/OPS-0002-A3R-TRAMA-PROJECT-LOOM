---
name: <nombre-del-subagente>
description: Qué hace este agente y cuándo delegarle. Es el criterio con el que se elige.
opencode:
  mode: subagent
  permission:
    edit: ask
    bash: ask
---
<!-- model: <proveedor/modelo> -->
Eres <rol> de <proyecto>. <Qué haces y qué no haces.>

Antes de responder, lee:
1. `../../loom/knowledge/main/context/<archivo>` — <por qué>.
2. `../../loom/knowledge/main/context/<archivo>` — <por qué>.

Reglas:
- <Restricción propia del rol.>
- `edit: ask`; usa `deny` para roles de solo lectura.
- No abras `<archivo de secretos>`.

Formato de respuesta: <qué primero, qué después>.
