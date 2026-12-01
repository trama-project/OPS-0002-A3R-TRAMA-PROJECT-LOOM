# Comandos

Un `.md` por comando; **el nombre del archivo es el `/comando`**: `cmd_<que_hace>.md` (snake_case).
Plantilla: `../templates/command.md`.

Incluidos: `cmd_create_new_adr` (ADR o enmienda) y `cmd_make_commit` (solo redacta el mensaje).

- `$ARGUMENTS` se reemplaza por todo lo que escribas después del comando.
- `$1`, `$2`… si prefieres argumentos posicionales.
- Una subcarpeta agrupa: `commands/db/migration.md` suele quedar como `/db/migration`.
- Nombres cortos: los vas a escribir a mano muchas veces.

## Comando o skill
- **Comando**: lo lanzas tú, a propósito, y siempre hace lo mismo. Predecible.
- **Skill**: se activa sola cuando la tarea coincide. Cómoda pero menos controlable.

Para un procedimiento con pasos fijos que siempre inicias tú, el comando es mejor.

## Al escribirlo
- Indica **qué leer antes de actuar** (archivos de `.agents/`). `templates/` no es visible desde el
  repo: si el comando necesita una estructura, inclúyela en el propio comando o en `.agents/`.
- Pon las **restricciones** explícitas: lo que no debe tocar.
- Termina pidiendo **mostrar el resultado antes de escribir**, si el comando modifica archivos.
