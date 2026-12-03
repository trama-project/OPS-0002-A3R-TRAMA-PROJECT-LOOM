# Estado del trabajo

**Última actualización:** 2026-12-02

## En curso

- **v1.2.1 implementada y pendiente de publicar.** Mudanza a `trama-project`, ledger de importaciones, `cmd-trama-normalize` integrado, `project :builtins`, `loom :relocate --from`, destino de `project :join` y marca. Falta commit, etiqueta, revisar el borrador y publicar (lo hace Adolfo).

## Hecho

- **v1.2.0 publicada.** Pendientes 1–12, 14 y 15: MCP `os`/`${TRAMA_LOOM}`/`W_MCP_VAR_CHARS`, `skill :update`, permisos de adaptadores, JSONC, reubicación, migración dry-run sin red, pruebas más rápidas y `.gitattributes`. SPEC 0.5.0 y ADR0003.
- **v1.2.1 implementada (2026-12-02).** Módulo y URLs en `github.com/trama-project/...`; ledger `context/imported/ledger.json` con `knowledge :imports/:settle`; comando embebido `cmd-trama-normalize` con precedencia del loom y opt-out personal; `loom :relocate --from`; `project :join --dir` como carpeta padre con destino anunciado; logos en `documents/brand/` y `docs/assets/`. SPEC 0.5.1.
- **v1.1.0 publicada.** M8 (servidores MCP) aceptado con la validación real de JL_LOOM (D-15); Posgrados queda para después.
- **v1.0.0 y v1.0.1 publicadas.** Licencia MIT en 1.0.0.
- Reorganización del loom y contexto en Go/Trama 1.x; ADR0003 fija la convención de versiones.

## Pendiente

- Publicar 1.2.1: commit, etiqueta `v1.2.1`, revisar el borrador y publicarlo (lo hace Adolfo).
- Posgrados: las 3 bases quedan para después por decisión de Adolfo (D-15); no bloquean 1.2.1.
- H-51: la app de Claude en modo Worktree usa `<repo>/.claude/worktrees/<nombre>` y no recibe materializaciones de Trama; pendiente.
- #8 (OpenCode leyendo `.claude/skills/`): sin confirmar sin red; se mantiene la nota `skills.duplicate`.

## Bloqueos / preguntas abiertas

- Ninguno abierto para 1.2.1.
- P-15 (expansión de `${VAR}` en `headers` de MCP remotos en la app de escritorio) sigue sin verificar; no afecta la validación local de JL.
