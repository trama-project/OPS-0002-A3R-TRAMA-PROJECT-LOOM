# Estado del trabajo

**Última actualización:** 2026-12-02

## Hecho

- **v1.0.0 y v1.0.1 publicadas.** Licencia MIT decidida en 1.0.0.
- **1.1.0 lista para publicar.** M8 (servidores MCP) cerrado y **aceptado el 2026-12-02** con la validación real de JL_LOOM: Postgres local respondió por el MCP en Claude CLI y OpenCode (D-15). Las 3 bases de Posgrados quedan para después por decisión de Adolfo.
- Implementación M8: formato canónico `knowledge/main/mcp/<nombre>.json`, traducción Claude `.mcp.json` y OpenCode V1/V2, selección por repo, opt-out personal, confianza por hash, importación de `.mcp.json`/`opencode.json`, chequeo de secretos en `loom :push`, `project :doctor` de variables/ejecutables y `mcp :list/:disable/:enable`.
- OpenCode V2 escribe `disabled` y `oauth` en snake_case; V1 escribe `enabled` y conserva `clientId`/`clientSecret`.
- **Reorganización del loom (2026-12-02):** nombres nuevos `<ID>-<slug>.md` en `context/plans`, `decisions` y `changelog/YYYY-MM.md`; documentos en `documents/spec`, `formulation`, `guides` y `spikes`; `tools/spikes/m0`; se eliminaron la capa v0, los README de carpeta heredados y el andamiaje TypeScript. Se restauró el contenido completo de `cmd-analyze-project`, los comandos, el subagente y las plantillas; solo cambiaron rutas, frontmatter y capa v0.
- Contexto reescrito para el estado real: Go, Trama 1.x, proyecto `TRAMA-PROJECT`, loom y flujo Claude planifica / OpenCode ejecuta.

## En curso

- Nada bloqueante. 1.1.0 pendiente de publicación.

## Pendiente

- Publicar 1.1.0: commit, etiqueta `v1.1.0`, revisar el borrador y publicarlo (lo hace Adolfo).
- Posgrados: las 3 bases quedan para después por decisión de Adolfo (D-15); no bloquean 1.1.0.
- H-51: la app de Claude en modo Worktree usa `<repo>/.claude/worktrees/<nombre>` y no recibe materializaciones de Trama; pendiente.
- Revisar si el `permission` allow/deny del antiguo `adapters/opencode/opencode.json` debe incorporarse como recomendación (hoy solo se documenta `permission bash: ask`).

## Bloqueos / preguntas abiertas

- Ninguno abierto para 1.1.0.
- P-15 (expansión de `${VAR}` en `headers` de MCP remotos en la app de escritorio) sigue sin verificar; no afecta la validación local de JL.
