# Estado del trabajo

**Última actualización:** 2026-12-02

## En curso

- **v1.2.0 (PLN0013) implementada y pendiente de publicar.** T0–T5 cerradas y revisión aplicada (UTF-8, poda de materializaciones, `W_ADAPTER_INVALID`, reubicación reanudable); falta commit, etiqueta, revisar el borrador y publicar (lo hace Adolfo).

## Hecho

- **v1.0.0 y v1.0.1 publicadas.** Licencia MIT decidida en 1.0.0.
- **v1.2.0 implementada (2026-12-02).** Pendientes 1–12, 14 y 15: MCP `os` y `${TRAMA_LOOM}`, `W_MCP_VAR_CHARS` (valor solo en memoria), `skill :update`, `permission`/`permissions` desde adaptadores con `W_ADAPTER_KEY_IGNORED`, `opencode.jsonc` con `W_IMPORT_JSONC_INVALID`, `loom :relocate`/`repo :relocate`, `project :migrate --dry-run` sin red, pruebas más rápidas en Windows y `.gitattributes` en repo y loom. SPEC 0.5.0 y ADR0003.
- **1.1.0 lista para publicar.** M8 (servidores MCP) cerrado y **aceptado el 2026-12-02** con la validación real de JL_LOOM: Postgres local respondió por el MCP en Claude CLI y OpenCode (D-15). Las 3 bases de Posgrados quedan para después por decisión de Adolfo.
- Implementación M8: formato canónico `knowledge/main/mcp/<nombre>.json`, traducción Claude `.mcp.json` y OpenCode V1/V2, selección por repo, opt-out personal, confianza por hash, importación de `.mcp.json`/`opencode.json`, chequeo de secretos en `loom :push`, `project :doctor` de variables/ejecutables y `mcp :list/:disable/:enable`.
- OpenCode V2 escribe `disabled` y `oauth` en snake_case; V1 escribe `enabled` y conserva `clientId`/`clientSecret`.
- **Permisos del adaptador OpenCode resueltos:** el loom puede aportar `permission` (OpenCode) y `permissions` (Claude) sin abrir la puerta a otras claves.
- **Reorganización del loom (2026-12-02):** nombres nuevos `<ID>-<slug>.md` en `context/plans`, `decisions` y `changelog/YYYY-MM.md`; documentos en `documents/spec`, `formulation`, `guides` y `spikes`; `tools/spikes/m0`; se eliminaron la capa v0, los README de carpeta heredados y el andamiaje TypeScript. Se restauró el contenido completo de `cmd-analyze-project`, los comandos, el subagente y las plantillas; solo cambiaron rutas, frontmatter y capa v0.
- Contexto reescrito para el estado real: Go, Trama 1.x, proyecto `TRAMA-PROJECT`, loom y flujo Claude planifica / OpenCode ejecuta.

## Pendiente

- Publicar 1.2.0: commit, etiqueta `v1.2.0`, revisar el borrador y publicarlo (lo hace Adolfo).
- Posgrados: las 3 bases quedan para después por decisión de Adolfo (D-15); no bloquean 1.2.0.
- H-51: la app de Claude en modo Worktree usa `<repo>/.claude/worktrees/<nombre>` y no recibe materializaciones de Trama; pendiente.
- #8 (OpenCode leyendo `.claude/skills/`): sin confirmar sin red; se mantiene la nota `skills.duplicate`.

## Bloqueos / preguntas abiertas

- Ninguno abierto para 1.2.0.
- P-15 (expansión de `${VAR}` en `headers` de MCP remotos en la app de escritorio) sigue sin verificar; no afecta la validación local de JL.
