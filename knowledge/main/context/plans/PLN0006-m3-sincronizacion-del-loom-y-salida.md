# PLN0006 — M3: sincronización del loom y salida decorada

> **Estado:** aprobado (2026-11-30). Autor: Claude (diseño). Ejecuta: OpenCode (T3 Code), todas las tandas seguidas; revisa Claude al final.
> Base: `documents/spec/SPEC.md` 0.2.6 (§6.2, §6.3, §8, §9, §12), PLN0005 cerrado.
> Cada tanda cierra con `go vet ./...` (también `GOOS=windows`), `go test ./...`, `go build ./...` y `gofmt -l .` vacío, registro (changelog, `status.md`, §7 de este plan) y paso inmediato a la siguiente. Sin commit ni push del repo de Trama; pruebas solo en `t.TempDir()` con remotos bare locales por la política inyectada; nada de red; nada que habilite `file://` en el binario.

## 1. Alcance

| Incluye | No incluye |
|---|---|
| `loom :push`, `loom :pull`, `repo :check` | Migraciones reales (M4), skills (M5), import (M6) |
| Capa de salida `internal/ui`: color, símbolos, tablas, progreso | Interfaz interactiva a pantalla completa |
| Flags globales `--colorfull` / `--offcolor` [decisión de Adolfo] | `--json` (pregunta abierta para Adolfo) |
| Decoración de la salida de todos los comandos existentes | |

## 2. Decisiones (cerradas)

| Tema | Decisión |
|---|---|
| Flags de color [Adolfo] | Flags globales (antes del sujeto) `--colorfull` (por defecto) y `--offcolor`. Juntas → `E_CLI_FLAG_CONFLICT` (exit 2). `--colorfull` colorea solo si stdout/stderr es una terminal; si no lo es (tubería, archivo, CI) la salida va sin color aunque no se pase `--offcolor`. `NO_COLOR` definido (cualquier valor) equivale a `--offcolor`. `--offcolor` gana siempre. |
| Windows | Activar `ENABLE_VIRTUAL_TERMINAL_PROCESSING` con `syscall` (kernel32 `GetConsoleMode`/`SetConsoleMode`), sin dependencias; si falla, sin color. |
| `internal/ui` | Única capa que imprime estilo: niveles `ok` (✓ verde), `warn` (⚠ amarillo), `error` (✗ rojo), `info`, `detail` (gris); tabla con columnas alineadas por ancho de runa; indicador de progreso en stderr solo en terminal y con color activo; se detiene antes de cualquier operación git interactiva (credenciales). Sin color, los símbolos se reemplazan por `[ok]`, `[warn]`, `[error]`. Los mensajes siguen saliendo de i18n; los códigos de salida no cambian. |
| `loom :push` | 1) Loom sin `origin` → `E_LOOM_NO_REMOTE`. 2) Identidad → `E_GIT_IDENTITY`. 3) Lista los cambios (`git status --porcelain` del loom) antes de comitear. 4) Sospecha de secretos: si algún archivo a comitear coincide con `.env`, `.env.*`, `*.pem`, `*.key`, `id_rsa*`, `id_ed25519*`, `*.pfx`, `credentials*.json` → `E_LOOM_SECRET_SUSPECT` con la lista, sin comitear. 5) `git add -A` y commit dentro del loom con `--message` o la plantilla `chore(loom): update via trama` + trailer `Trama-Generated: true`. 6) `git fetch` y, si el remoto tiene commits que el local no, `E_LOOM_BEHIND` (pide `loom :pull`), sin push. 7) Push explícito `HEAD:refs/heads/<rama>` al upstream (o `origin/<rama actual>` si no hay upstream, con `-u`), nunca `--force`. Sin cambios y sin commits pendientes → "up to date", exit 0. |
| `loom :pull` | 1) Loom sucio (cambios sin comitear) → `E_LOOM_DIRTY` (pide `loom :push` o descartar a mano). 2) `git fetch`; antes de integrar, leer `loom.json` y `knowledge/main/knowledge.json` de `origin/<rama>` con `git show`; formato mayor → `E_FORMAT_NEWER` sin tocar nada [D-44]. 3) `git merge --ff-only`; si no es fast-forward → `E_LOOM_DIVERGED` sin merge. 4) Re-materializa todos los agentes activos (misma lógica que `project :link`) solo en repos con clon; los repos nuevos del manifest sin clon se informan con `W_NEW_REPOS` y se sugiere `repo :fetch` (no se clonan) [H-25]. 5) Repos que desaparecieron del manifest: se deshacen sus materializaciones (solo lo registrado en `state`), nunca se borra el clon, aviso `W_REPO_REMOVED_UPSTREAM`. 6) Ya al día → mensaje y exit 0. |
| `repo :check` | Por cada repo del manifest con clon: `git fetch` de su remoto y rama del manifest y `git show <remoto>/<rama>:.trama-loomref.json` sin tocar el árbol de trabajo [D-40]. Estados: `ok`, `missing` (sin pointer en el remoto), `foreign` (otro loom), `invalid` (no decodifica o formato mayor), `unreachable` (fetch falló), `no-clone` (se informa y se salta). Tabla con un renglón por repo. Exit 0 si todos `ok` o `no-clone`; exit 1 si hay alguno distinto (útil en CI). |
| Re-materialización tras pull | Respeta todas las reglas de M2: nunca sobrescribe, copias editadas se conservan, rutas versionadas se omiten con aviso. |

## 3. Tandas

- **T1 — `internal/ui` y flags.** Paquete de estilo, detección de terminal, VT en Windows, flags en grammar/cli, `E_CLI_FLAG_CONFLICT`, `NO_COLOR`. Pruebas: con y sin color, sin terminal, conflicto de flags, tabla alineada con acentos, reemplazo de símbolos.
- **T2 — `loom :push`.** Según §2. Pruebas con remoto bare: push normal, `--message`, nada que hacer, solo commits pendientes, remoto adelantado, sin origin, identidad ausente, secreto sospechoso, sin upstream.
- **T3 — `loom :pull`.** Según §2. Pruebas: fast-forward con re-materialización, loom sucio, divergido, formato mayor sin tocar nada, repo nuevo sin clon (`W_NEW_REPOS`), repo quitado upstream (materializaciones deshechas, clon intacto), ya al día.
- **T4 — `repo :check`.** Según §2. Pruebas: cada estado, árbol de trabajo intacto (TreeHash), exit codes.
- **T5 — Decoración de todos los comandos.** `project`, `repo`, `agent`, `config` usan `internal/ui`; tablas en `repo :list`, `agent :list`, `project :status`, `:doctor` y `repo :check`; progreso en clone/fetch/push. Las pruebas existentes de salida pasan a comparar con color apagado.
- **T6 — Integración y cierre.** Prueba de punta a punta vía `cli.Run`: dos personas (dos proyectos) sobre el mismo loom bare: A hace `repo :add` + `loom :push`; B hace `project :join`, cambia `AGENTS.md`, `loom :push`; A `loom :pull` y ve la re-materialización; `repo :check` en ambos. SPEC (códigos `E_LOOM_*`, `E_CLI_FLAG_CONFLICT`, avisos, flags globales, §15 M3 ✅), nota de cierre, `status.md` a "M3 cerrado".

## 4. Pregunta abierta para Adolfo
- `--json` para scripts y agentes: no se implementa en M3.
- `NO_COLOR` con valor vacío: la inyección de entorno de la CLI no distingue "definida y vacía" de "no definida"; se trata como no definida. Si Adolfo quiere el comportamiento estricto, hay que cambiar la firma de `env` o leer `os.LookupEnv` en producción.
- Plantilla de commit: el plan y la SPEC 0.2.6 discrepaban; se aplicó la del plan y la SPEC 0.2.7 se actualizó.

## 5. Registro

| Fecha | Tanda | Resultado |
|---|---|---|
| 2026-11-30 | — | Plan aprobado; flags `--colorfull`/`--offcolor` decididos por Adolfo. |
| 2026-11-30 | T1 | `internal/ui` (niveles ok/warn/error/info/detail, símbolos `[ok]`/`[warn]`/`[error]` sin color, tablas alineadas por runa y progreso en stderr), VT en Windows con `syscall`, flags globales `--colorfull`/`--offcolor` con `E_CLI_FLAG_CONFLICT`, `NO_COLOR` y color por stream solo en terminal. CLI migrado a `ui.Printer`; errores y avisos llevan marcador. |
| 2026-11-30 | T2 | `ops.PushLoom` + `loom :push`: origin e identidad, cambios con `git status --porcelain --untracked-files=all`, secretos (`E_LOOM_SECRET_SUSPECT`), `git add -A`, commit `chore(loom): update via trama` (o `--message`) con trailer `Trama-Generated: true`, fetch, `E_LOOM_BEHIND` y push explícito `HEAD:refs/heads/<rama>` (con `-u` si no hay upstream), nunca `--force`; sin cambios ni commits pendientes → "up to date". Pruebas con bare local: push, `--message`, al día, solo commits pendientes, remoto adelantado, sin origin, sin identidad y secreto. |
| 2026-11-30 | T3 | `ops.PullLoom` + `loom :pull`: sucio (`E_LOOM_DIRTY`), fetch, formatos remotos validados con `git show` antes de integrar (`E_FORMAT_NEWER` sin tocar el árbol), `merge --ff-only` (`E_LOOM_DIVERGED`), re-materialización con `SkipMissing`/repos tolerantes, `W_NEW_REPOS` para altas sin clon (no se clonan), `W_REPO_REMOVED_UPSTREAM` deshaciendo solo lo registrado y conservando el clon. Pruebas: fast-forward con skill nueva, al día, sucio, divergido, formato mayor, repo nuevo y repo quitado. |
| 2026-11-30 | T4 | `ops.CheckRepos` + `repo :check`: fetch de la URL y rama del manifest a `FETCH_HEAD`, `cat-file`/`show` del pointer sin tocar el árbol, estados `ok`/`missing`/`foreign`/`invalid`/`unreachable`/`no-clone`, tabla y exit 0 solo con `ok`/`no-clone`. Pruebas: cada estado, pointer remoto frente a uno local sucio y `TreeHash` intacto. |
| 2026-11-30 | T5 | Decoración: tablas en `repo :list`, `agent :list`, `project :status`, `project :doctor` y `repo :check`; progreso en stderr para clone/fetch/push/pull/check cuando no hay terminal interactiva (nunca durante un posible prompt de credenciales). Pruebas de salida actualizadas a las tablas con color apagado. |
| 2026-11-30 | T6 | E2E `TestEndToEndM3` por `cli.Run` con dos proyectos y loom bare local: A `repo :add` + `loom :push`; B `project :join`, edita `AGENTS.md`, añade skill y `loom :push`; A `loom :pull` ve la skill re-materializada; `repo :check` en ambos. SPEC 0.2.7: códigos `E_LOOM_*`/`E_CLI_FLAG_CONFLICT`, avisos, flags globales, plantilla de commit y §15 M3 ✅. |
