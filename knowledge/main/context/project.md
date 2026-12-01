# Proyecto Trama

## Qué es
Herramienta de consola (`trama`) para equipos que usan agentes de IA en proyectos con **varios repositorios**. El conocimiento de los agentes vive en un repo central compartido, el **loom**. Cada persona arma en su máquina un **project** (loom + repos + estado local) y Trama materializa ese conocimiento en la forma que espera cada agente (Claude Code, OpenCode…), sin ensuciar los repos de código: en ellos solo se comitea un pointer mínimo.

Diferencial: loom compartido por git + repos de código limpios + contexto multi-repo como modelo central.

## Vocabulario
| Término | Significado |
|---|---|
| Project | Directorio local completo: `loom/`, `repos/`, `.trama/` |
| Loom | Repo central compartido: knowledge, skills, documents, tools |
| Knowledge | Lo que ven los agentes (v1: uno solo, `main`) |
| Repo | Repositorio de código del proyecto |
| Pointer | `.trama-loomref.json` en cada repo: URL del loom |
| State | `.trama/state.json`: datos locales, no se comitea |
| Driver | Definición interna de Trama para cada agente |
| Modo | `repo` (por defecto, dentro de un repo) o `project` (en la raíz del project) |

## Fuera de alcance de v1
macOS; segregación en varios knowledge; un repo en varios looms; drivers distintos de Claude Code y OpenCode.

Detalle completo: `../../DOC/docs/SPEC.md`.
