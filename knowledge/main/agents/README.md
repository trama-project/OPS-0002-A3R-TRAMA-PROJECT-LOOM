# Subagentes

Un `.md` por rol; **el nombre del archivo es el nombre del agente**: `subagent_<rol>.md`.
Plantilla: `../templates/agent.md`. Incluido: `subagent_reviewer` (revisión, solo lectura).

## Qué es y para qué sirve
Un subagente es una sesión aparte, con su propia ventana de contexto, su prompt y sus permisos.
Trabaja una tarea y devuelve solo el resultado. Dos ventajas:
- **No ensucia tu conversación:** lee diez archivos en *su* contexto y te devuelve un resumen.
- **Permisos propios:** un revisor con `edit: deny` no puede "arreglar" nada mientras revisa.

## Cómo se invoca
1. Mención directa: `@<nombre> <instrucción>`.
2. Delegación: el agente principal lee la `description` y decide. Por eso la descripción importa.
3. Desde un comando, con `agent: <nombre>` en el frontmatter.

## Al escribirlo
- **No ve tu conversación.** Arranca limpio: todo lo que necesite va en su prompt o en el mensaje
  de delegación.
- Dile **qué leer primero** (archivos de `.agents/`), no solo qué hacer.
- Define el **formato de salida**. Sin eso, cada invocación responde distinto.
- Dale el **mínimo permiso** que le permita cumplir su rol.

## Candidatos habituales
Revisor de cambios (solo lectura), especialista en un subsistema complejo (datos, seguridad),
explorador de código para preguntas amplias.
