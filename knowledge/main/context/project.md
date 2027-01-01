# Proyecto Trama

## Qué es

Herramienta de consola (`trama`) para equipos que usan agentes de IA en proyectos con **varios repositorios**. El conocimiento de los agentes vive en un repositorio central compartido, el **loom**. Cada persona arma en su máquina un **project** (loom + repos + estado local) y Trama materializa ese conocimiento en la forma que espera cada agente (Claude Code y OpenCode), sin ensuciar los repositorios de código: en ellos solo se comitea un pointer mínimo.

Diferencial: loom compartido por git + repositorios de código limpios + contexto multi-repo como modelo central.

## Estado

- Publicadas: 1.0.0, 1.0.1, 1.1.0 (MCP), 1.2.0 (pendientes, reubicación, versiones), 1.2.1 (organización `trama-project`, ledger, `cmd-trama-normalize`), 1.3.1 (capas de conocimiento), 1.3.2 (`loom :push` con aviso de migraciones), 1.4.0 (marcador `{{loom-absolute-path}}`, copias regeneradas, builtin ADR), 1.5.0 (autocompletado dinámico y ayuda detallada, ADR0004), 1.5.1 (límite único de 100 MiB), 1.5.2 (corrección del autocompletado), 1.6.0 (autocompletado activado por el instalador con consentimiento), 1.6.1 (`--json` global antes del sujeto y booleanos con valor separado; tag `v1.6.1` en `3f32d28`) y **1.6.2** (`README.md` de adapters fuera de instrucciones, `E_AGENT_ACTIVE` con modo actual, listas JSON vacías `[]` y guía de adopción; tag `v1.6.2` en `ea84e6b`), entre el 2026-12-01 y el 2026-12-18.
- **1.7.0** (2026-12-18, PLN0024): importar MCP y permisos de adaptadores legacy a la capa, duplicados de MCP canónicos, `opencode.json` ilegible omitido con `W_MCP_INVALID`, `skill :segregate` y avisos de skills al asignar.
- **2.0.0** (2026-12-31, ADR0006, tag `v2.0.0` en e10400d): familias de formato, migración, `mcp :add/:show/:remove` e instaladores con versión elegible.
- **2.1.0** (2027-01-01, ADR0007, PLN0033 a PLN0040, tag `v2.1.0` en 1cfbf16): mensaje multilínea en `loom :push`, detección de secretos ampliada, entrada oculta, `mcp :show` de todos los servidores, `--transport ssh|https`, cabos de `project :migrate` y aviso de familia desconocida. Es la versión actual.
- Fase actual: pruebas de funcionamiento y desempeño en proyectos reales.
- Éxito, según Adolfo: usarla en todos sus proyectos, que un equipo real comparta un loom y que alguien desconocido abra un issue o PR.
- Recepción: colegas programadores la vieron como sobreingeniería ("¿por qué no dejar AGENTS.md en cada repo?"). El argumento a explicar mejor: un loom evita que N repos tengan copias desincronizadas del mismo conocimiento y permite ver varios repos a la vez.

## Vocabulario

| Término | Significado |
|---|---|
| Project | Directorio local completo: `loom/`, `repos/`, `.trama/` |
| Loom | Repositorio central compartido: knowledge, skills, documents, tools |
| Knowledge | Lo que ven los agentes: la base `main` más una capa por repositorio (`knowledge/<k>/`) |
| Repo | Repositorio de código del proyecto |
| Pointer | `.trama-loomref.json` en cada repo: URL del loom |
| State | `.trama/state.json`: datos locales, no se comitea |
| Driver | Definición interna de Trama para cada agente |
| Modo | `repo` (por defecto, dentro de un repo) o `project` (en la raíz del project) |
| Materialización | Archivos que Trama escribe fuera de git para cada agente |
| MCP | Servidor Model Context Protocol; el loom guarda definiciones, no valores |
| Builtin | Comando embebido en el binario (`cmd-trama-normalize`, `cmd-create-new-adr`); el loom puede reemplazarlo |
| Ledger | `context/imported/ledger.json`: qué se importó y si ya se normalizó (`pending`/`settled`) |

## Flujo de trabajo

Claude planifica y revisa; OpenCode ejecuta en T3 Code desde WSL2. El proyecto local es `/home/a-cubica-r/dev/projects/TRAMA-PROJECT`, la carpeta que contiene `loom/`, `repos/` y `.trama/`; el loom, en `loom`; el clon de código, en `repos/OPS-0001-A3R-TRAMA-PROJECT-COR`.

## Fuera de alcance (posibles versiones futuras)

Las capas de conocimiento por repositorio **sí están** (desde 1.3.1). Fuera de alcance:

macOS; un repo en varios looms; drivers distintos de Claude Code y OpenCode; soporte del modo Worktree de Claude (H-51). Encaje según ADR0003: nuevos drivers o tipos de skill = `vx.N.x`; orquestadores, consola propia, git avanzado o comportamiento tipo harness = `vN.x.x`.

Detalle completo: `../../loom/documents/spec/SPEC.md`.
