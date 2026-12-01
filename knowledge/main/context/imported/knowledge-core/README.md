# <instancia> — Capa de agentes de <PROYECTO> (local, fuera de git)

Una **instancia** de conocimiento agéntico: contexto, skills, subagentes y configuración para un
repositorio o frente. Nada de esta carpeta se commitea: el repo solo recibe **enlaces** creados por
`AGT/scripts/link.ps1` e ignorados vía `.git/info/exclude`.

Algunas rutas de esta carpeta pueden ser enlaces a `AGT/common/` (lo compartido con otras
instancias). Están listadas en `context/agents-layer.md`, sección "Compartido".

| Ruta | Qué va | ¿Agnóstico? |
|---|---|---|
| `AGENTS.md` | Entrada corta que lee cualquier agente | Sí |
| `context/` | Conocimiento del proyecto, se carga bajo demanda (`.agents/` en el repo) | Sí |
| `context/decisions/` | ADRs: el porqué de cada decisión | Sí |
| `context/plans/` | Planes de trabajo e instrucciones para agentes | Sí |
| `context/changelog/` | Registro de cambios, un archivo por mes | Sí |
| `context/audits/` | Auditorías del contexto o del código | Sí |
| `context/api/` | Contratos exportados (OpenAPI…) | Sí |
| `skills/` | Skills en formato `SKILL.md` | Sí |
| `agents/` | Subagentes (roles con permisos propios) | Casi (frontmatter OpenCode) |
| `commands/` | Prompts reutilizables (`/comando`) | Casi (frontmatter OpenCode) |
| `templates/` | Plantillas para crear lo anterior. **Ningún agente las ve**: no se enlazan al repo | Sí |
| `adapters/<agente>/` | Lo específico de cada herramienta | No |

## Reglas de llenado (aplican a todos los archivos)
- **Español, frases cortas, tablas antes que párrafos.**
- **Solo lo que no se deduce del código.**
- **Ningún secreto.** Nombres de variables sí, valores nunca.
- **Un dato, un lugar.** Si un nombre aparece en dos archivos, va a `context/environment.md`.
- **`<PLACEHOLDER>`** marca lo que debes reemplazar. No debe quedar ninguno al terminar.
