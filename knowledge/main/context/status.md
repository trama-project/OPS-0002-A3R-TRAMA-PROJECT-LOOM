# Estado del trabajo

**Última actualización:** 2026-12-16

## En curso

- **Trama 1.3.2 preparada (PLN0016), pendiente de publicar.** Corrige el ciclo sin salida entre `loom :push` y `project :migrate` con un `loom.json` en format 1 y cambios sin commit: `loom :push` ya no exige migraciones pendientes (las muestra como aviso, también en `--json`), comitea y publica para dejar el loom limpio; `project :migrate` sigue exigiendo el loom limpio y `loom :pull` ya estaba exento.
- **Pruebas de funcionamiento y desempeño** de Trama en proyectos reales. Lo que salga de las pruebas se anota abajo y ADR0003 decide qué versión le toca.

## Hecho

- **v1.3.1 publicada e instalada (2026-12-16).** Capas de conocimiento de PLN0015: `internal/loompath` y `internal/knowledge`; `loom.json` formato 2 con migración 1→2 (el loom del proyecto ya está en format 2); resolución base + capa por repo (instrucciones, comandos, subagentes, MCP, skills y expose en unión, «gana la capa»); doctor `knowledge.shadowed` y `W_KNOWLEDGE_SKILLS_ALL`; índice `.trama/knowledge-index.md` en modo project; MCP canónico formato 2 sin `repos` con migración y `E_MIGRATION_MCP_REPOS`; comandos `knowledge :new/:assign/:list/:remove`, `skill :add/enable/disable --knowledge` e `import --into`; SPEC 0.6.0 y guía `docs/{en,es}/knowledge-layers.md`. Incluye la revisión R (formato 1 solo con `main`, MCP legado aceptado con `["*"]` y `W_MCP_MIGRATION_PENDING` para listas concretas, backup de capas/MCP y `:new/:remove` rematerializan) y el arreglo del CI que aísla la identidad git de las pruebas de conocimiento. **v1.3.0 se etiquetó pero nunca se publicó porque falló el CI; su contenido salió en 1.3.1.**
- **v1.2.1 publicada e instalada (2026-12-02).** Módulo y URLs en `github.com/trama-project/...`; ledger `context/imported/ledger.json` con `knowledge :imports`/`:settle`; comando embebido `cmd-trama-normalize` (el loom puede reemplazarlo; opt-out personal con `project :builtins`); `loom :relocate --from`; `project :join` anuncia `<dir>/<nombre del loom.json>`; logo en `documents/brand/` y `docs/assets/`. SPEC 0.5.1.
- **Mudanza a la organización `trama-project` (2026-12-02).** El loom se renombró a `OPS-0002-A3R-TRAMA-PROJECT-LOOM`. El proyecto local se rehízo con `project :join`; manifest y pointer se corrigieron con `repo :relocate` y `loom :relocate` (de ahí nació `--from`).
- **v1.2.0 publicada.** Pendientes 1–12, 14 y 15 (MCP `os`, `${TRAMA_LOOM}`, `W_MCP_VAR_CHARS`, `skill :update`, permisos de adaptadores, JSONC, reubicación, migración dry-run sin red, pruebas más rápidas, `.gitattributes`), poda de materializaciones, `W_ADAPTER_INVALID`, docs en UTF-8. SPEC 0.5.0 y ADR0003. Se quitaron `cmd-git-assistant`, `cmd-make-commit` y `subagent_reviewer` del loom.
- **v1.1.0 publicada.** M8 (servidores MCP) aceptado con la validación real de JL_LOOM (D-15).
- **v1.0.0 y v1.0.1 publicadas.** M0–M7; licencia MIT.

## Pendiente (no bloquea nada)

- **Publicar 1.3.2** (commit, tag, release y `trama loom :push`): lo hace Adolfo.
- **Validación real de capas** en un proyecto propio con dos o más repos: crear una capa por repo, asignar y comprobar en Claude y OpenCode que cada repo carga solo su capa. El loom de Trama tiene un solo repo y no sirve.
- Probar `/cmd-trama-normalize` con conocimiento importado de verdad (por ejemplo en un repo con su propio `AGENTS.md`).
- H-51: el modo Worktree de Claude usa `<repo>/.claude/worktrees/<nombre>` y no ve materializaciones; usar sesión normal.
- #8: confirmar si OpenCode lee `.claude/skills/` (doble carga de skills con ambos drivers); se mantiene la nota `skills.duplicate` de doctor.
- P-15: expansión de `${VAR}` en `headers` de MCP remotos en la app de escritorio de Claude, sin verificar.

## Ideas para versiones futuras

- Drivers nuevos además de Claude Code y OpenCode (`vx.N.x`).
- Soporte del modo Worktree de Claude (H-51).
- Orquestadores, consola propia, git avanzado, comportamiento tipo harness (`vN.x.x`).

## Bloqueos / preguntas abiertas

- Ninguno.
