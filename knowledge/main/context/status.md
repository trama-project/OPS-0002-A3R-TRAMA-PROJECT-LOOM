# Estado del trabajo

**Última actualización:** 2026-12-18

## En curso

- **Trama 1.6.2 implementada (PLN0023), pendiente de publicar.** `README.md` (cualquier mayúscula) de `adapters/<agente>/` es documentación y no se carga como instrucciones en ninguna capa ni driver; los demás `.md` siguen igual y un `README.md` de `documents/` incluido por `expose` se sigue cargando. `E_AGENT_ACTIVE` informa `agent` y el `mode` actual con el remedio `agent :remove` y `agent :add --mode`, y la ayuda larga de `agent :add` explica el modo único. En `--json` toda lista vacía es `[]` (también las anidadas; `os` y `plan` siempre presentes) y `warnings` está siempre presente (también en errores, que siguen sin `data`); `knowledge :import --into` y `skill :add --knowledge` respetan la capa. Nueva guía `docs/{en,es}/adopting-existing-projects.md` enlazada desde READMEs, getting started e import-and-migration; docs de `errors`, `troubleshooting`, `knowledge-layers`, `skills-and-commands`, `json` y CHANGELOG actualizados. El loom renombró `adapters/{claude,opencode}/README.md` a `instructions.md` sin cambiar contenido. SPEC 0.9.2, 2026-12-18.
- **Pruebas de funcionamiento y desempeño** de Trama en proyectos reales. Lo que salga de las pruebas se anota abajo y ADR0003 decide qué versión le toca.

## Hecho

- **v1.6.1 publicada (2026-12-18), tag v1.6.1 en 3f32d28.** PLN0022: `--json` global antes del sujeto en ayuda, docs, builtins y plantilla de issue; ejemplos de ayuda validados contra la gramática; modificadores booleanos con `--flag`, `--flag=true|false` y `--flag true|false`, ayuda `[true|false]`, autocompletado con `true`/`false` tras booleano sin valor y `--` para un argumento literal `true`/`false`. SPEC 0.9.1 y docs en/es actualizados.
- **v1.6.0 publicada e instalada (2026-12-18), commit a75fe5b.** PLN0021: los instaladores `install.ps1` e `install.sh` preguntan si activar el autocompletado, evalúan el entorno antes de descargar (política de ejecución/modo de lenguaje/perfil de PowerShell; `sudo`, dueño y permisos, inmutabilidad, Nix/`/nix/store`, solo lectura y `noexec` en Linux), escriben solo un bloque marcado reversible en el perfil con copia y restauración seguras, respetan `TRAMA_COMPLETION=yes|no|ask` y no tocan perfiles con `ask` sin terminal o con `CI`. `install.sh` es POSIX `sh` y funciona en `dash`; pruebas nuevas en `internal/installer` cubren Windows PowerShell 5.1/7, bash/zsh/fish, pseudoterminal `curl | sh`, codificaciones UTF-8/UTF-16, enlaces y todas las filas de bloqueo sin cambios; CI instala zsh, fish y shellcheck en Ubuntu. ADR0004 [V2], SPEC 0.9.0 y docs en/es actualizados. Incluye 1.5.2/PLN0020 y 1.5.1/PLN0019.
- **v1.5.0 publicada (2026-12-18), commit 5a530c9.** PLN0018 y ADR0004: autocompletado dinámico (`config :completion <shell>` y `trama __complete` oculto) para PowerShell 5.1/7, bash, zsh y fish; `ValueKind` en la tabla de comandos; ayuda detallada por acción y sujeto; sujeto `help` con temas `:layers :mcp :completion :modes`; alias de ayuda; `E_CLI_HELP_TRAILING`; sugerencias por similitud; SPEC 0.8.0 y `docs/{en,es}/completion.md`.
- **v1.4.0 publicada (2026-12-17), tag v1.4.0 en f8c9b6d.** PLN0017: marcador `{{loom-absolute-path}}` en comandos, subagentes y builtins (ruta absoluta del loom local con `/`, la misma en repo y project mode); `{{ask-tool}}` se renderiza por driver (`AskUserQuestion` en Claude Code, `question` en OpenCode); `project :link` y `agent :add` (y los comandos que rematerializan) reconstruyen siempre las copias generadas de comandos, subagentes y builtins aunque estén editadas; `project :doctor` informa `materialization.stale` y sugiere `project :link`; builtin nuevo `cmd-create-new-adr` (genérico; pregunta el estándar ADR con la herramienta del agente si falta y escribe en `knowledge/main/context/decisions/`); `cmd-trama-normalize` usa el marcador. El loom de Trama ya no tiene `cmd-analyze-project.md` ni el antiguo `cmd-create-new-adr.md`. SPEC 0.7.0.
- **v1.3.2 publicada e instalada (2026-12-16).** `loom :push` ya no exige migraciones pendientes (las muestra como aviso, también en `--json`) y comitea y publica para dejar el loom limpio; `project :migrate` sigue exigiendo el loom limpio y `loom :pull` ya estaba exento. El loom del proyecto está en format 2.
- **v1.3.1 publicada e instalada (2026-12-16).** Capas de conocimiento de PLN0015: `internal/loompath` y `internal/knowledge`; `loom.json` formato 2 con migración 1→2; resolución base + capa por repo (instrucciones, comandos, subagentes, MCP, skills y expose en unión, «gana la capa»); doctor `knowledge.shadowed` y `W_KNOWLEDGE_SKILLS_ALL`; índice `.trama/knowledge-index.md` en modo project; MCP canónico formato 2 sin `repos` con migración y `E_MIGRATION_MCP_REPOS`; comandos `knowledge :new/:assign/:list/:remove`, `skill :add/enable/disable --knowledge` e `import --into`; SPEC 0.6.0 y guía `docs/{en,es}/knowledge-layers.md`. Incluye la revisión R (formato 1 solo con `main`, MCP legado aceptado con `["*"]` y `W_MCP_MIGRATION_PENDING` para listas concretas, backup de capas/MCP y `:new/:remove` rematerializan) y el arreglo del CI que aísla la identidad git de las pruebas de conocimiento. **v1.3.0 se etiquetó pero nunca se publicó porque falló el CI; su contenido salió en 1.3.1.**
- **v1.2.1 publicada e instalada (2026-12-02).** Módulo y URLs en `github.com/trama-project/...`; ledger `context/imported/ledger.json` con `knowledge :imports`/`:settle`; comando embebido `cmd-trama-normalize` (el loom puede reemplazarlo; opt-out personal con `project :builtins`); `loom :relocate --from`; `project :join` anuncia `<dir>/<nombre del loom.json>`; logo en `documents/brand/` y `docs/assets/`. SPEC 0.5.1.
- **Mudanza a la organización `trama-project` (2026-12-02).** El loom se renombró a `OPS-0002-A3R-TRAMA-PROJECT-LOOM`. El proyecto local se rehízo con `project :join`; manifest y pointer se corrigieron con `repo :relocate` y `loom :relocate` (de ahí nació `--from`).
- **v1.2.0 publicada.** Pendientes 1–12, 14 y 15 (MCP `os`, `${TRAMA_LOOM}`, `W_MCP_VAR_CHARS`, `skill :update`, permisos de adaptadores, JSONC, reubicación, migración dry-run sin red, pruebas más rápidas, `.gitattributes`), poda de materializaciones, `W_ADAPTER_INVALID`, docs en UTF-8. SPEC 0.5.0 y ADR0003. Se quitaron `cmd-git-assistant`, `cmd-make-commit` y `subagent_reviewer` del loom.
- **v1.1.0 publicada.** M8 (servidores MCP) aceptado con la validación real de JL_LOOM (D-15).
- **v1.0.0 y v1.0.1 publicadas.** M0–M7; licencia MIT.

## Pendiente (no bloquea nada)

- **Publicar 1.6.2** (push a `main`, tag `v1.6.2`, release y `trama loom :push`): lo hace Adolfo. El `trama` instalado en el equipo es 1.6.0 (1.6.1 está publicada con tag `v1.6.1` en `3f32d28`).
- **Prueba manual real del autocompletado y del instalador** en Windows PowerShell 5.1, PowerShell 7 y bash: las pruebas automáticas cubren los casos con perfiles y binarios temporales; falta la validación de Adolfo en perfiles reales y los escenarios restantes del anexo A de ADR0004. En el equipo de desarrollo solo están disponibles Windows PowerShell 5.1 y bash (WSL); `pwsh`, `zsh` y `fish` no están instalados y no se instalaron en el equipo: CI Ubuntu instala `zsh`, `fish` y `shellcheck` para ejecutar allí las pruebas de esas shells y de `install.sh`.
- **Validación real de capas** en un proyecto propio con dos o más repos: crear una capa por repo, asignar y comprobar en Claude y OpenCode que cada repo carga solo su capa. El loom de Trama tiene un solo repo y no sirve.
- Probar `/cmd-trama-normalize` y `/cmd-create-new-adr` con conocimiento y decisiones reales (el estándar ADR del loom está en `context/decisions/README.md` y `knowledge/main/templates/ADR.md`).
- H-51: el modo Worktree de Claude usa `<repo>/.claude/worktrees/<nombre>` y no ve materializaciones; usar sesión normal.
- #8: confirmar si OpenCode lee `.claude/skills/` (doble carga de skills con ambos drivers); se mantiene la nota `skills.duplicate` de doctor.
- P-15: expansión de `${VAR}` en `headers` de MCP remotos en la app de escritorio de Claude, sin verificar.

## Ideas para versiones futuras

- Drivers nuevos además de Claude Code y OpenCode (`vx.N.x`).
- Soporte del modo Worktree de Claude (H-51).
- Orquestadores, consola propia, git avanzado, comportamiento tipo harness (`vN.x.x`).

## Bloqueos / preguntas abiertas

- Ninguno.
