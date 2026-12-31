# context/ — Conocimiento del proyecto

Estos archivos **no se cargan siempre**: `AGENTS.md` los indexa y el agente lee el que necesita. Desde un repositorio de código esta carpeta se ve como `../../loom/knowledge/main/context/`.

## Estructura

| Ruta | Contiene | Quién lo actualiza |
|---|---|---|
| `project.md` | Qué es Trama, alcance, vocabulario | Tú, al cambiar el alcance |
| `architecture.md` | Paquetes Go, flujo de datos y reglas estructurales | Tú, en cada cambio estructural |
| `conventions.md` | Estilo de código, tests, git y nombres | Tú |
| `environment.md` | Rutas, versiones, comandos y flujo de trabajo | Tú, al cambiar el entorno |
| `status.md` | Hecho / en curso / pendiente / bloqueos | El agente al cerrar tareas; tú revisas |
| `pending.md` | Pendientes con su debate, razones, implicaciones y decisiones | Claude o el agente, cuando algo se decide o se cierra |
| `workflow.md` | Cómo se colabora (Claude, OpenCode, Adolfo), límites de seguridad, lecciones y cómo probar | Claude, cuando cambia la forma de trabajar |
| `plans/` | Planes de trabajo (`PLN####-<slug>.md`) e instrucciones (`INS####-<slug>.md`) | Quien planifica; el ejecutor solo anota |
| `decisions/` | Un ADR por decisión (`ADR####-<slug>.md`) | Tú o el agente con `cmd-create-new-adr` |
| `changelog/` | Registro de cambios, un archivo por mes (`YYYY-MM.md`) | El agente al cerrar cada tarea |

## Otros directorios de knowledge/main

| Ruta | Contiene |
|---|---|
| `commands/` | Comandos canónicos (Markdown con `name`, `description` y overrides `claude:`/`opencode:`) |
| `agents/` | Subagentes canónicos |
| `adapters/claude/` | Instrucciones específicas de Claude; se cargan todos los `.md` desde el `CLAUDE.md` materializado salvo `README.md` (cualquier mayúscula), que es documentación |
| `adapters/opencode/` | Instrucciones específicas de OpenCode; se cargan todos los `.md` desde el `opencode.json` materializado salvo `README.md` (cualquier mayúscula), que es documentación |
| `mcp/` | Definiciones canónicas de servidores MCP (vacío en este loom) |
| `templates/` | Plantillas para crear comandos, agentes, ADR y skills; ningún agente las carga |

## Convención de nombres

- **Planes:** `plans/<ID>-<slug>.md`. El ID es corto (`PLN0005`, `INS0001`); el slug va en minúsculas con guiones y describe el tema, sin `PLAN-01` ni prefijos. Ejemplos: `plans/PLN0005-m2-agentes-y-materializacion.md`, `plans/INS0001-prueba-de-humo.md`.
- **Decisiones:** `decisions/ADR####-<slug>.md`. Ejemplo: `decisions/ADR0002-materializacion-por-driver.md`.
- **Changelog:** `changelog/YYYY-MM.md`. Ejemplo: `changelog/2026-11.md`.
- **Sin prefijos heredados de la instancia v0** (como `P-TRAMA-AGT`) y sin nombres en mayúsculas con guiones bajos.
- Los enlaces entre archivos usan el nombre nuevo completo.

## Qué escribir

- Lo que no se deduce leyendo el código: reglas que valida la aplicación, restricciones del contrato o del cliente, motivos de una decisión.
- Nombres exactos y rutas, para que el agente no adivine.
- Lo que ya salió mal una vez.

## Qué NO escribir

- Documentación que duplique el código (listas de endpoints, campos de una tabla).
- Valores de credenciales, tokens o cadenas de conexión completas. Solo nombres de variables.
- Texto largo sin estructura: si no cabe en una tabla o una lista, probablemente sobra.

## Documentos fuera de context/

La especificación, la formulación, las guías y los spikes viven en `loom/documents/`:

- `documents/spec/` — `SPEC.md` y `SPEC-0.1.md`.
- `documents/formulation/` — `FORMULACION.md` y `FORMULACION-MCP.md`.
- `documents/guides/` — `MIGRATING-FROM-V0.md`.
- `documents/spikes/` — resultados y guías de spikes.
- `documents/brand/` — logo (SVG, SVG monocromo, JPG) y `gen5.py`, que lo genera.
- `tools/spikes/m0/` — andamiaje ejecutable del spike M0.
