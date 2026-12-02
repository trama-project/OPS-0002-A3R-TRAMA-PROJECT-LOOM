# Proyecto Trama

## Qué es

Herramienta de consola (`trama`) para equipos que usan agentes de IA en proyectos con **varios repositorios**. El conocimiento de los agentes vive en un repositorio central compartido, el **loom**. Cada persona arma en su máquina un **project** (loom + repos + estado local) y Trama materializa ese conocimiento en la forma que espera cada agente (Claude Code y OpenCode), sin ensuciar los repositorios de código: en ellos solo se comitea un pointer mínimo.

Diferencial: loom compartido por git + repositorios de código limpios + contexto multi-repo como modelo central.

## Estado

- v1.0.0 publicada; v1.0.1 publicada.
- **1.1.0 lista para publicar.** M8 (servidores MCP) se aceptó el 2026-12-02 con la validación real de JL_LOOM: Postgres local respondió por el MCP en Claude CLI y OpenCode.
- Las 3 bases de Posgrados quedan para después por decisión de Adolfo (D-15) y no bloquean 1.1.0.

## Vocabulario

| Término | Significado |
|---|---|
| Project | Directorio local completo: `loom/`, `repos/`, `.trama/` |
| Loom | Repositorio central compartido: knowledge, skills, documents, tools |
| Knowledge | Lo que ven los agentes (v1: uno solo, `main`) |
| Repo | Repositorio de código del proyecto |
| Pointer | `.trama-loomref.json` en cada repo: URL del loom |
| State | `.trama/state.json`: datos locales, no se comitea |
| Driver | Definición interna de Trama para cada agente |
| Modo | `repo` (por defecto, dentro de un repo) o `project` (en la raíz del project) |
| Materialización | Archivos que Trama escribe fuera de git para cada agente |
| MCP | Servidor Model Context Protocol; el loom guarda definiciones, no valores |

## Flujo de trabajo

Claude planifica y revisa; OpenCode ejecuta en T3 Code. El proyecto local está en `D:\USER\ADOLFO\Projects\TRAMA-PROJECT`; el loom, en `loom`; el clon de código, en `repos\OPS-0001-A3R-TRAMA-PROJECT-COR`.

## Fuera de alcance de v1

macOS; segregación en varios knowledge; un repo en varios looms; drivers distintos de Claude Code y OpenCode.

Detalle completo: `../../loom/documents/spec/SPEC.md`.
