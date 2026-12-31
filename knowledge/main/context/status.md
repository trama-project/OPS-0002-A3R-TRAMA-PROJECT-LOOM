# Estado del trabajo

**Última actualización:** 2026-12-31

## En curso

- **Pruebas de funcionamiento y desempeño** de Trama en proyectos reales. Lo que salga se anota en `pending.md` y ADR0003 decide qué versión le toca.
- **Mudanza del proyecto local** a otra ubicación (P01 de `pending.md`).

## Hecho

- **v1.7.0 publicada (2026-12-18), tag v1.7.0 en 40ac705.** PLN0024 y ADR0005: `knowledge :import --from path` de una instancia v0.0.0 lee además los MCP de `adapters/opencode/opencode.json`, `adapters/opencode/opencode.jsonc` y `adapters/claude/.mcp.json`; `permission` del adaptador OpenCode legacy se escribe en `knowledge/<capa>/adapters/opencode/opencode.json` con el orden de reglas conservado y avisa `W_IMPORT_PERMISSIONS`, las demás claves van a `context/imported/` sin `mcp` ni `permission` con `W_IMPORT_LEGACY_ADAPTER` (`keys`), y `$schema` se descarta. Duplicados de MCP se comparan en forma canónica; conflictos repetidos reciben sufijos `-2`, `-3`…; con `--into` una capa un servidor idéntico a `main` se omite y uno distinto se copia en la capa. Cualquier `opencode.json` ilegible de raíz o adaptador se omite sin copiarse con `W_MCP_INVALID` y la ruta completa en `name` (también `--from repo` y `--as documents|tools`). `skill :segregate [--dry-run]` sustituye `"*"` de `main` por las skills del pool que ninguna capa selecciona explícitamente, re-materializa y muestra la lista nueva y lo que deja de recibir cada repositorio (`--json`: `knowledge`, `skills`, `changed`, `removedByRepo`); `W_KNOWLEDGE_SKILLS_ALL` se emite también al asignar skills a otra capa y su texto termina en `trama skill :segregate --dry-run`; una capa con `"*"` avisa `W_KNOWLEDGE_LAYER_SKILLS_ALL`. `cmd-trama-normalize` versión 1.7.0. Docs en/es, CHANGELOG `[1.7.0]`, SPEC 0.10.0 y guía de migración actualizados.

- **Validación real: adopción de JL Multiservi ERP (2026-12-18)** con un proyecto Trama nuevo, clones frescos y conocimiento importado y normalizado.

- **v1.6.2 publicada (2026-12-18), tag v1.6.2 en ea84e6b.** PLN0023: `README.md` de `adapters/` es documentación y no se carga; `E_AGENT_ACTIVE` con modo actual y remedio; `--json` con listas vacías `[]` y `warnings` siempre presente; `--into`/`--knowledge` en modo JSON; guía de adopción. SPEC 0.9.2.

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

## Pendiente

El detalle, el debate y las decisiones están en `pending.md`. Resumen:

- **2.0.0** (decidida, sin iniciar): `mcp :add`, familias de formato (Cherenkov), cadena de migración e instaladores con versión elegible (P02 a P05). Falta el ADR.
- **Sin decidir:** el bug del MCP con JSON inválido va en 1.7.1 o en 2.0.0 (P07).
- **Validaciones reales y huecos técnicos** (P08 y P09).

## Ideas para versiones futuras

Ver P10 y P11 de `pending.md`.

## Bloqueos / preguntas abiertas

- Versión de destino del bug de P07.
