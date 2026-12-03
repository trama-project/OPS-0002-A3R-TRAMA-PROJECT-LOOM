# Estado del trabajo

**Última actualización:** 2026-12-02

## En curso

- **Pruebas de funcionamiento y desempeño** de Trama 1.2.1 en proyectos reales. No hay cambios de código planificados; lo que salga de las pruebas se anota abajo y ADR0003 decide qué versión le toca.

## Hecho

- **v1.2.1 publicada e instalada (2026-12-02).** Módulo y URLs en `github.com/trama-project/...`; ledger `context/imported/ledger.json` con `knowledge :imports`/`:settle`; comando embebido `cmd-trama-normalize` (el loom puede reemplazarlo; opt-out personal con `project :builtins`); `loom :relocate --from`; `project :join` anuncia `<dir>/<nombre del loom.json>`; logo en `documents/brand/` y `docs/assets/`. SPEC 0.5.1.
- **Mudanza a la organización `trama-project` (2026-12-02).** El loom se renombró a `OPS-0002-A3R-TRAMA-PROJECT-LOOM`. El proyecto local se rehízo con `project :join`; manifest y pointer se corrigieron con `repo :relocate` y `loom :relocate` (de ahí nació `--from`).
- **v1.2.0 publicada.** Pendientes 1–12, 14 y 15 (MCP `os`, `${TRAMA_LOOM}`, `W_MCP_VAR_CHARS`, `skill :update`, permisos de adaptadores, JSONC, reubicación, migración dry-run sin red, pruebas más rápidas, `.gitattributes`), poda de materializaciones, `W_ADAPTER_INVALID`, docs en UTF-8. SPEC 0.5.0 y ADR0003. Se quitaron `cmd-git-assistant`, `cmd-make-commit` y `subagent_reviewer` del loom.
- **v1.1.0 publicada.** M8 (servidores MCP) aceptado con la validación real de JL_LOOM (D-15).
- **v1.0.0 y v1.0.1 publicadas.** M0–M7; licencia MIT.

## Pendiente (no bloquea nada)

- Probar `/cmd-trama-normalize` con conocimiento importado de verdad (por ejemplo en JL_LOOM o en un repo con su propio `AGENTS.md`).
- JL_LOOM, paso 7 de la validación M8 (prueba de secreto literal en `loom :push` y publicación del loom): nunca se reportó.
- Posgrados: validar las 3 bases (Railway, Aiven, Northflank) como MCP del loom; diferido por Adolfo (D-15).
- H-51: el modo Worktree de Claude usa `<repo>/.claude/worktrees/<nombre>` y no ve materializaciones; usar sesión normal.
- #8: confirmar si OpenCode lee `.claude/skills/` (doble carga de skills con ambos drivers); se mantiene la nota `skills.duplicate` de doctor.
- P-15: expansión de `${VAR}` en `headers` de MCP remotos en la app de escritorio de Claude, sin verificar.

## Ideas para versiones futuras

- Segregación en varios knowledge / vistas por repo.
- Drivers nuevos además de Claude Code y OpenCode (`vx.N.x`).
- Soporte del modo Worktree de Claude (H-51).
- Orquestadores, consola propia, git avanzado, comportamiento tipo harness (`vN.x.x`).

## Bloqueos / preguntas abiertas

- Ninguno.
