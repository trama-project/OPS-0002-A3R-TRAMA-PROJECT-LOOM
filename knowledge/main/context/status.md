# Estado del trabajo

**Última actualización:** 2026-12-01

## Hecho
- **v1.0.0 publicada** (2026-11-30) y migración del propio repo de Trama al proyecto `D:\USER\ADOLFO\Projects\TRAMA-PROJECT` (loom en `loom/`, clon en `repos/`).
- PLN0011 T1-T3: `name` por defecto desde el archivo, `README.md` ignorado en comandos/agentes, un bloque anidado en mapas de agente (`permission`), aviso de PATH en ambos instaladores y `getting-started.md` reescrito en inglés y español. **1.0.1 lista para publicar** (sin commit, tag ni push).
- **M8 cerrado y aceptado (PLN0012, 2026-12-02, D-15)**: servidores MCP del equipo. `internal/mcp` (canónico estricto, referencias `${NAME}`, traducción Claude `.mcp.json` con `cmd /c` en Windows y OpenCode V1/V2 con `{env:NAME}`), selección por repo, opt-out personal (`mcp :list/:disable/:enable`), confianza por hash en `state.json`, importación de `.mcp.json`/`opencode.json` con conversión de literales, `loom :push` con lista de cambios antes de comitear y sin `create mode`, chequeo de secretos MCP, `project :doctor` de variables/ejecutables y aviso de `repo :remove`. Docs `mcp.md` en/es. Validación real en JL_LOOM: Postgres local respondió por el MCP en Claude CLI y OpenCode; V2 usa `disabled` y `oauth` snake_case. **1.1.0 lista para publicar** (sin commit, tag ni push); las 3 bases de Posgrados quedan para después por decisión de Adolfo.
- Formulación cerrada (`DOC\docs\FORMULACION.md`) y SPEC 0.2.2 en `DOC\docs\SPEC.md`.
- **M0 cerrado** (PLN0002): Go 1.27.4, `cmd/trama`, `internal/{version,i18n,failure,cli}`, CI (`build-test`, `cross-build`) verde en Ubuntu y Windows. Spikes: S1 10/10, S2/S3 6/6 (`DOC\docs\spikes\M0-RESULTADOS.md`).
- ADR0001 (Go como lenguaje y binario único) y ADR0002 (materialización por driver) aceptados.
- PLN0003 T1: `internal/grammar` (`Parse`, `Commands` con las 22 acciones de SPEC §6), despacho a `E_CLI_NOT_IMPLEMENTED`, códigos y claves nuevas con paridad. Vet, test, build y gofmt en verde.
- PLN0003 T1 (corrección): argumento vacío → `E_CLI_MISSING_ARG`; valores separados con `--`/`:` → `E_CLI_MISSING_VALUE`; `--lang` ante sujeto conocido → `E_CLI_MISSING_VALUE`; forma `--mod=valor` documentada.
- PLN0003 T2: `internal/urlnorm` (`Normalize`, `Validate`, `Policy{AllowFile}`), equivalencia https/ssh/scp y códigos `E_URL_INVALID`/`E_URL_SCHEME`. Cobertura 100%.
- PLN0003 T2 (corrección): segmentos `.`/`..`/vacíos, controles en host/ruta, ruta obligatoria en https/ssh, puertos 443/22 fuera y ruta con mayúsculas.
- PLN0003 T3: `internal/format` (formatos §4 y `Validate`), `internal/store` (JSON estricto y escritura atómica) y códigos `E_FORMAT_*`/`E_STORE_*`. Cobertura format 97.3 %, store 85.0 %.
- PLN0003 T3 (corrección): `ReadFormatted` detecta `format` mayor antes del decode estricto; `E_STORE_NOT_FOUND`; `isSafeSegment` rechaza nombres reservados de Windows.
- PLN0003 T4: `internal/migrate` (registro, `Check`, `Run`, `RunFile` atómico) e `internal/project.Locate`. Cobertura migrate 84.2 %, project 93.3 %.
- PLN0003 T4 (corrección): cada migración debe subir el `format` a N+1; si no, `E_MIGRATE_BROKEN`.
- PLN0003 T5: `internal/config` (ruta Windows/Linux, `Load`/`Save`, orden de idioma con origen) y `config :lang` real. Cobertura config 96.9 %, cli 90.2 %.
- PLN0003 T5 (corrección): la config ilegible se ignora con una advertencia y no rompe `--help`/`--version`; al escribir se rechaza con `E_FORMAT_NEWER` o `E_CONFIG_UNREADABLE`; texto de `E_FORMAT_INVALID` ajustado.
- **PLN0003 T6 y cierre de M1-A**: verificación completa, cross-build de 4 plataformas, SPEC 0.2.2 (códigos, valores separados, URL `host/path`, nombres de Windows, origen de idioma y config ignorada). Cobertura: grammar 98.3 %, format 98.3 %, migrate 86.9 %, project 93.3 %, store 86.0 %, urlnorm 95.8 %.
- PLN0003 (ajuste cosmético): la advertencia de config ya no repite la ruta; razones `cli.config.reason.*` con prueba.
- PLN0004 T1: `internal/gitx` (runner sin shell, entorno saneado, timeouts, versión mínima, errores y `State`) con pruebas de git real. Cobertura gitx 87.4 %.
- PLN0004 T1 (corrección): el runner recibe `environ func() []string` (`os.Environ` en producción), hereda todo el entorno y elimina solo la lista negra; `LC_ALL`/`GIT_TERMINAL_PROMPT` reemplazados sin duplicados.
- PLN0004 T2: `internal/guard` (pointer atómico, propiedad, estado, identidad, commit acotado, baja, candado de push y `TreeHash`) con pruebas de repo y remoto bare locales. Cobertura guard 75.5 %.
- PLN0004 T2 (corrección): push explícito al upstream (no `git push` a secas), `needsCommit` tras un hook fallido, `RemovePointer(loom)` con propiedad y sin commit si no está en HEAD, hook con stderr y deduplicación de entorno por SO. Cobertura gitx 88.2 %, guard 76.2 %.
- PLN0004 T2 (ajuste de hook): el commit fallido es `E_GIT_HOOK_FAILED` solo si hay `pre-commit`/`commit-msg` ejecutable en el directorio efectivo de hooks (`core.hooksPath` incluido); si no, `E_GIT_FAILED`.
- PLN0004 T3: `internal/ops.NewProject` y `project :new` (estructura SPEC §3.1–§3.2, `loom.json`, `knowledge.json`, `AGENTS.md`, `.gitignore` base, `git init -b main`, `.trama/state.json`, `--loom-remote`), con pruebas de estructura, nombres inseguros, destino no vacío y binario. Cobertura ops 74.6 %, cli 90.8 %.
- PLN0004 T3 (ajuste): `.gitkeep` en las diez carpetas vacías del loom, con prueba de que git las versiona.
- PLN0004 T4: `internal/ops.AddRepo/ListRepos/RemoveRepo` y `repo :add/:list/:remove`, con clon o adopción, pointer por `guard`, commit acotado, push bajo candado con aviso, manifest atómico, G-7, baja sin borrar el clon y detección de terminal. Códigos `E_REPO_*`, `E_LOOM_NO_REMOTE` y aviso `W_PUBLIC_REPO_PRIVATE_LOOM`. Cobertura ops 78.5 %, cli 88.1 %, guard 76.3 %.
- PLN0004 T5: `project :join --from loom|repo` (construcción en carpeta temporal hermana y movimiento atómico, validación de manifest/knowledge, `E_POINTER_MISSING`, nombre seguro, destino vacío) y `repo :fetch` (solo los clones que faltan), con fallos por repo informados y salida 1. Cobertura ops 79.5 %, cli 86.3 %.
- **PLN0004 T6 y cierre de M1-B (2026-11-29)**: recorrido de punta a punta como prueba de Go con `runWithPolicy` y `file://` inyectado (`new` → `repo :add` ×2 → borrar clon → `repo :fetch` → `join` → `repo :remove`, `TreeHash` de cada repo), seam de política en el CLI y en el pointer solo para pruebas, SPEC 0.2.3 con todos los códigos y advertencias, decisiones §3 y M1 cerrado. Vet Linux/Windows, test, build, gofmt y cross-build de 4 plataformas en verde. Cobertura cli 90.8 %, ops 79.6 %, guard 76.0 %.
- PLN0005 T1: `internal/linkfs` (`Capabilities`, `LinkDir` con junction por `syscall` en Windows y symlink relativo en Linux, `RemoveLink` sin seguir el destino, `CopyTree`, `HashTree`, `LinkTarget`) y guía del spike P-31 en `DOC/docs/spikes/M2-P31.md`.
- PLN0005 T2: `internal/driver` (drivers declarativos de Claude Code y OpenCode, `RenderInstructions` con golden, `expose`, escape de espacios y `SelectedSkills`).
- PLN0005 T3: `internal/materialize` (plan/aplicar/deshacer, estrategias con respaldo, omisión de rutas versionadas/existentes, edición local, `state.materialized`, bloque de exclusión atómico, modo proyecto) y ampliación de `internal/guard` para escribir solo rutas declaradas.
- PLN0005 T4: `agent :add/:remove/:list` (`internal/ops/agents.go` y CLI), con `--mode`, `--repos` solo en repo, códigos `E_AGENT_*` y `E_SKILL_MISSING`, notas de Claude y avisos de materialización.
- PLN0005 T5: `project :link/:unlink/:status` (`internal/ops/projectlink.go` y CLI): re-materialización idempotente, regeneración de copias, unlink con `TreeHash` restaurado y estado por agente (ok/faltantes/editadas/rotas).
- **PLN0005 T6 y cierre de M2 (2026-11-29)**: `project :doctor` (enlaces, pointers, versiones con sonda inyectable, archivos inesperados, migraciones, H-47), prueba de punta a punta M2 con `runWithPolicy`, SPEC 0.2.4 y `TreeHash` corregido para junctions. Vet Linux/Windows, test, build, gofmt y cross-build de 4 plataformas en verde. Cobertura cli 83.4 %, ops 81.7 %, guard 75.8 %, materialize 77.8 %, linkfs 70.4 %, driver 78.1 %.
- M2 (ajuste de Adolfo): `--missing ask|fetch|abort` en `agent :add` y `project :link`, pregunta por stderr con stdin inyectable, `E_REPO_MISSING_CLONES`/`E_REPO_FETCH_FAILED` y fetch previo a materializar. SPEC 0.2.5. Cobertura ops 82.5 %.
- **2026-11-30**: P-31 cerrado (app 6.28899.6, Windows 26H2 26300.9974, sin Worktree); ADR0002 enmendado y Claude usa `link` (junction/symlink) por defecto con respaldo `copy`; guía del spike reescrita con el resultado. `project :new`/`:join` rechazan destinos dentro de un repo git (`E_PROJECT_INSIDE_REPO`) o de otro proyecto Trama (`E_PROJECT_NESTED`) antes de crear nada. SPEC 0.2.6.
- PLN0006 T1: `internal/ui` (niveles y símbolos, tablas por runa, progreso), VT en Windows, flags `--colorfull`/`--offcolor` con `E_CLI_FLAG_CONFLICT` y `NO_COLOR`; CLI migrado a `ui.Printer` (errores/avisos con marcador).
- PLN0006 T2: `loom :push` en `ops.PushLoom` (origin/identidad, secretos, commit con trailer, fetch, `E_LOOM_BEHIND`, push explícito sin `--force`, `-u` si no hay upstream, "up to date"). Pruebas con remoto bare local.
- PLN0006 T3: `loom :pull` en `ops.PullLoom` (sucio, formatos remotos antes de integrar, ff-only, re-materialización, altas sin clon y bajas que deshacen materializaciones sin borrar clones). `materialize.UndoRepo` y opciones `SkipMissing`/`TolerateMissingRepos` en `LinkProject`.
- PLN0006 T4: `repo :check` en `ops.CheckRepos` (fetch a `FETCH_HEAD`, pointer remoto sin tocar el árbol, seis estados, exit 0 solo con `ok`/`no-clone`).
- PLN0006 T5: tablas de `repo :list`, `agent :list`, `project :status`, `project :doctor` y `repo :check`; progreso en operaciones de red no interactivas.
- PLN0006 T6: `TestEndToEndM3` (dos proyectos sobre un loom bare local) y SPEC 0.2.7 con `E_LOOM_*`, `E_CLI_FLAG_CONFLICT`, avisos `W_NEW_REPOS`/`W_REPO_REMOVED_UPSTREAM`, flags de color, plantilla de commit y §15 M3 ✅. **M3 cerrado.**
- PLN0007 T1: detección de migraciones pendientes (`migrate.Pending`/`PendingProject`) para los cinco tipos, `E_MIGRATE_PENDING`/`E_MIGRATE_FAILED`, bloqueo de comandos de escritura, avisos en `project :status` y findings en `:doctor`. Registros de producción vacíos; pruebas con registro inyectado.
- PLN0007 T2: respaldo en `.trama/backup/<stamp>/` con `manifest.json`, retención de 5 y restauración; solo se borran respaldos propios.
- PLN0007 T3: `project :migrate` con precondiciones P-28, plan en memoria, backup, escritura atómica, pointers por `guard`, restauración (`E_MIGRATE_FAILED`), re-materialización, `--dry-run` y flag booleano en grammar.
- PLN0007 T4: `config.Load` migra en memoria y `config.Save` escribe `config.json.bak` antes del cambio.
- PLN0007 T5: E2E de dos miembros con registro inyectado; B viejo recibe `E_FORMAT_NEWER`, B nuevo hace pull sin migrar y A atrasado recibe `E_LOOM_BEHIND`. Decisión registrada: `loom :pull` exento del bloqueo de migraciones pendientes.
- PLN0007 T6: SPEC 0.2.8 (§9 completa, P-28 resuelto, códigos `E_MIGRATE_PENDING`/`E_MIGRATE_FAILED`, `--dry-run` en §6.1, §12 y §15 M4 ✅) y cierre de M4.
- PLN0008 T0: pruebas más rápidas sin quitar casos (paralelización en `ops`, fixtures copiados, `gc.auto=0`); local ops 219,7→94 s, cli 54→52,8 s, guard 40,4→39,8 s. Meta de CI pendiente de medir.
- PLN0008 T1: `skill :add` git/path con `--path`/`--ref`, validación de `SKILL.md`, copia sin enlaces, manifest con commit y selección.
- PLN0008 T2: `skill :list` y `skill :remove` (deshace materializaciones y limpia pool/manifest/selección).
- PLN0008 T3: `internal/canonical` (frontmatter mínimo, render Claude/OpenCode, golden).
- PLN0008 T4: comandos y subagentes materializados con overrides y reglas M2.
- PLN0008 T5: E2E de dos miembros con skill, comandos, subagente y override.
- PLN0008 T6: SPEC 0.2.9 (§4.1, §6.5, §7.5, códigos/avisos, §12 y §15 M5 ✅) y cierre de M5.
- PLN0009 T0-T1: importador (`internal/ops/importer.go`) y `knowledge :import --from repo` con copia segura, skills al pool, exclusiones y dry-run.
- PLN0009 T2: limpieza versionada en `guard.RemoveImported` con `Confirmer` inyectable y push bajo candado.
- PLN0009 T3: `--from path` (v0.0.0), `--as documents|tools` y adaptadores legados.
- PLN0009 T4-T5: E2E de import y guía `DOC/docs/MIGRATING-FROM-V0.md`.
- PLN0009 T6: SPEC 0.2.10 (§3.2, §6.6, §8.1/8.2, §10, códigos/avisos, §12, §15 M6 ✅) y cierre de M6.

## En curso
- **M8 cerrado y aceptado — 1.1.0 lista para publicar** (2026-12-02, D-15). Validado en JL_LOOM con Postgres local en Claude CLI y OpenCode.

## Pendiente
- Publicar 1.1.0: commit, etiqueta `v1.1.0`, revisar el borrador y publicarlo (lo hace el usuario).
- Posgrados: las 3 bases quedan para después por decisión de Adolfo (D-15); no bloquean 1.1.
- H-51: la app de Claude en modo Worktree usa `<repo>/.claude/worktrees/<nombre>` y no recibe materializaciones de Trama; pendiente.
- Licencia del repo sin decidir.

## Bloqueos / preguntas abiertas
- P-31 resuelto (2026-11-30): la app carga e invoca una skill con junction sin Worktree; `link` es el modo por defecto de Claude.
- H-51: Worktree de la app de Claude; registrado en SPEC §16 y en la §7.1 de PLN0005, sin implementar.
- Preguntas abiertas de M2 en la §7.1 de PLN0005 (expose no markdown en OpenCode, códigos añadidos, ruta del spike, alcance de doctor). La poda de carpetas vacías quedó corregida (solo se borran carpetas creadas y registradas por Trama) y el repo sin clon se resolvió con `--missing ask|fetch|abort`.
