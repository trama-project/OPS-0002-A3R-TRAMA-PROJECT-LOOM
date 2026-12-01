---
description: Qué hace este agente y cuándo delegarle. Es el criterio con el que se elige.
mode: subagent
# model: <proveedor/modelo>
permission:
  edit: ask     # deny para roles de solo lectura
  bash: ask
---
Eres <rol> de <proyecto>. <Qué haces y qué no haces.>

Antes de responder, lee:
1. `.agents/<archivo>` — <por qué>.
2. `.agents/<archivo>` — <por qué>.

Reglas:
- <Restricción propia del rol.>
- No abras `<archivo de secretos>`.

Formato de respuesta: <qué primero, qué después>.
