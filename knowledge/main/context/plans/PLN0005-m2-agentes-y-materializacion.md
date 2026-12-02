# PLN0005 — M2: agentes, drivers y materialización

> **Estado:** cerrado (2026-11-29). Aprobado el 2026-11-29. Autor: Claude (diseño). Ejecuta: OpenCode (T3 Code), por tandas; revisa Claude.
> Base: `documents/spec/SPEC.md` 0.2.3 (§3, §4.2, §4.4, §6.1, §6.4, §7, §8) y ADR0002. PLN0004 cerrado.
> Cada tanda cierra con `go vet ./...` (también `GOOS=windows`), `go test ./...`, `go build ./...` y `gofmt -l .` vacío, registro (changelog del mes, `status.md` y §7 de este plan) y parada. Si algo contradice la SPEC, se detiene y se consulta. Sin commit ni push del repo de Trama; las pruebas solo escriben en `t.TempDir()`.

## 1. Objetivo y alcance

| Incluye | No incluye |
|---|---|
| Primitivas de archivo: `reference`, `link` (symlink/junction), `copy` con hash | Traducción de comandos y subagentes canónicos (M5) |
| Drivers declarativos de Claude Code y OpenCode (instrucciones y skills) | `skill :add/:list/:remove` (M5) |
| Motor de materialización: plan, aplicar, deshacer, registro en `state.json`, bloque en `.git/info/exclude` | `loom :pull` re-materializando (M3) |
| `agent :add/:remove/:list` | Migraciones reales (M4) |
| `project :link/:unlink/:status/:doctor` | |
| Spike P-31 (junctions con la app de escritorio de Claude) | |

## 2. Lugar en la arquitectura

- `internal/linkfs`: primitivas puras de sistema de archivos (crear/quitar enlace, junction en Windows, copia con hash, detección de capacidad). No sabe de agentes.
- `internal/driver`: un driver por agente, **declarativo** (tabla de datos): rutas destino por modo y pieza, estrategia preferida y cadena de respaldo, sonda de versión. No escribe.
- `internal/materialize`: convierte (driver, modo, destino, knowledge) en un plan de entradas, lo aplica y lo deshace usando `state.materialized` como fuente de verdad. Toda escritura dentro de un repo de código pasa por `internal/guard`, cuya lista blanca se amplía con las rutas que el driver declara y con `.git/info/exclude`.
- `internal/ops` añade los casos de uso; `internal/cli` solo traduce e imprime.

## 3. Decisiones (cerradas)

| Tema | Decisión |
|---|---|
| P-31 [cerrada con Adolfo] | Spike dentro de M2 (T1). Mientras no haya resultado, Claude Code usa `copy` para skills y `link` sigue siendo opcional (ADR0002). El resultado se registra en `documents/spikes/M2-P31.md` y, si es positivo, se propone un cambio de ADR0002 (no se aplica sin aprobación). |
| Archivos de agente ya comiteados [cerrada con Adolfo] | Por **archivo**: si la ruta destino está versionada en el repo (`git ls-files --error-unmatch -- <ruta>` con éxito) o existe y no es una materialización registrada, se omite, se avisa con `W_TARGET_TRACKED` (`{repo}`, `{path}`) y `project :doctor` lo reporta. El resto se materializa y el comando termina con éxito. |
| Nunca sobrescribir | Una ruta que existe y no está en `state.materialized` no se toca (`W_TARGET_EXISTS`). Una copia cuyo hash no coincide con el registrado (edición local) no se regenera ni se borra (`W_LOCAL_EDIT`); `:unlink` la deja y avisa. |
| Junctions sin shell | En Windows, los directorios enlazados se crean como junction con `FSCTL_SET_REPARSE_POINT` vía `syscall` (sin `mklink`, sin `cmd`, sin dependencias fuera de stdlib). Los archivos individuales no se enlazan en Windows (requieren privilegio): se usa `copy`. En Linux, `os.Symlink` relativo. Quitar un enlace nunca borra su destino (prueba explícita). |
| Respaldo de estrategia | Preferida → siguiente → `copy`. Cada respaldo se informa (`W_STRATEGY_FALLBACK` con `{path}`, `{from}`, `{to}`). La capacidad se detecta una vez por invocación creando y quitando un enlace de prueba en `.trama/`. |
| `reference` de Claude Code | `CLAUDE.md` generado con `@` imports relativos (desde el destino) a `knowledge/main/AGENTS.md` y a los `.md` de `adapters/claude/` en orden alfabético; espacios escapados con `\`. Cabecera fija de una línea que marca el archivo como generado por Trama. |
| `reference` de OpenCode | `opencode.json` generado con `instructions` (rutas relativas a `AGENTS.md` y `adapters/opencode/*.md`) y nada más. Si el repo ya tiene su propio `opencode.json`, se aplica la regla de archivos ya comiteados/existentes (no se fusiona en v1). |
| Skills | Selección según `knowledge.json.skills` (`["*"]` = todo el pool). Claude: `copy` a `.claude/skills/<id>/` (opción `link`). OpenCode: `link` a `.opencode/skills/<id>/` con respaldo `copy`. |
| `expose` (modo repo) | En v1 se materializa como **referencias de instrucciones**: Claude añade `@` imports a los `.md` seleccionados; OpenCode los añade a `instructions`. Los archivos no markdown de `documents/` y `tools/` no se copian; se listan en una sección "Exposed files" del archivo generado con su ruta relativa. |
| Modos | `repo`: destino `repos/<repo>/` para cada repo de `--repos` (`all` = todos los del manifest). `project`: destino la raíz del project (no es repo git: no hay `exclude` ni `guard`). Un agente tiene un solo modo. |
| Bloque de exclusión | En `$(git rev-parse --git-path info/exclude)`, entre `# >>> trama (managed, do not edit)` y `# <<< trama`; contenido = rutas de nivel raíz materializadas (p. ej. `/CLAUDE.md`, `/.claude/`). Se reescribe completo de forma atómica; el resto del archivo no se toca; si queda vacío se quita el bloque. Se registra en `state.excludeBlocks`. |
| `agent :add` | El agente debe estar en `knowledge.json.agents` (`E_AGENT_NOT_DECLARED`) y tener driver (`E_AGENT_UNKNOWN`). Ya activo → `E_AGENT_ACTIVE`. Guarda en `state.agents` y materializa. `--repos` solo en modo repo (`E_CLI_INVALID_VALUE` en modo project). |
| `agent :remove` | Deshace todas sus entradas de `state.materialized`, actualiza bloques de exclusión y lo quita de `state.agents`. |
| `project :link` / `:unlink` | `:link` re-materializa todos los agentes activos de forma idempotente (las copias sin edición local se regeneran si cambió el origen). `:unlink` deshace todo y deja `state.agents` intacto. Ambos offline. |
| `project :status` | Loom (rama, cambios locales), repos presentes/faltantes, por agente: entradas ok / faltantes / editadas / enlace roto. Sin red. |
| `project :doctor` | Capacidad de enlace, pointers vs manifest, versión instalada de cada agente activo (`ok`/`newer`/`older`/`unknown`; ejecutable fijo, `--version`, timeout 10 s, sin shell), archivos inesperados de agente en repos, `W_TARGET_TRACKED` vigentes, migraciones pendientes (`migrate.Check`). Termina en 0 salvo errores de lectura; los hallazgos son avisos. |
| Duplicado H-47 | Conocido y documentado: con ambos drivers activos OpenCode puede ver una skill dos veces. `project :doctor` lo informa como nota; no se mitiga en v1. |
| Integridad | Las pruebas comparan `guard.TreeHash` de cada repo antes y después ignorando solo las rutas materializadas y el pointer; los archivos del usuario nunca cambian. |

## 4. Contratos

```go
// linkfs
type Strategy string // "reference" | "link" | "copy"
func Capabilities(probeDir string) (dirLink, fileLink bool)
func LinkDir(target, linkPath string) error   // junction en Windows, symlink relativo en Linux
func CopyTree(src, dst string) (hash string, err error)
func HashTree(path string) (string, error)
func RemoveLink(linkPath string) error         // nunca toca el destino

// driver
type Piece string // "instructions" | "skills"
type Driver struct {
    Name     string
    Modes    []string
    Targets  map[string]map[Piece]string   // modo -> pieza -> ruta relativa al destino
    Prefer   map[Piece][]linkfs.Strategy   // cadena de respaldo
    Version  Probe                         // ejecutable, args, rango probado
}
func Lookup(name string) (Driver, bool)

// materialize
type Entry struct { Target, Kind, Strategy, Agent, Source, Hash string }
func Plan(d driver.Driver, mode, dest string, k format.Knowledge, loomDir string) ([]Entry, error)
func Apply(entries []Entry, st *format.State, g *guard.Guard) ([]Warning, error)
func Undo(agent string, st *format.State, g *guard.Guard) ([]Warning, error)
```

## 5. Tandas

### T1 — `internal/linkfs` y spike P-31
- Primitivas de §4 con junction vía `syscall` en Windows; `RemoveLink` que no sigue el enlace; `CopyTree`/`HashTree` deterministas (orden, LF intacto).
- Pruebas: enlace y quitado sin tocar el destino (en Windows con junction real; en Linux con symlink), hash estable, copia de árbol con subcarpetas, capacidad.
- Spike P-31: guía breve `documents/spikes/M2-P31.md` para que Adolfo cree un junction de skill y lo pruebe en la app de escritorio de Claude (pasos, qué observar, cómo revertir). Sin automatizar la app.

### T2 — `internal/driver` y generación de `reference`
- Drivers de Claude Code y OpenCode como datos (§3, §7.4 de la SPEC); generación de `CLAUDE.md` y `opencode.json` con rutas relativas y escape de espacios; `expose`.
- Pruebas: contenido exacto generado (golden en `testdata/`), rutas con espacios, adapters en orden, selección de skills `*` y lista.

### T3 — `internal/materialize` y ampliación de `guard`
- Plan/Apply/Undo, registro en `state`, bloque de exclusión, omisión de rutas versionadas o existentes, edición local, respaldo de estrategia; `guard` acepta rutas declaradas por drivers y `info/exclude`.
- Pruebas con git real: repo con `CLAUDE.md` comiteado (se omite solo ese archivo, `W_TARGET_TRACKED`), archivo existente no registrado, copia editada, bloque de exclusión creado/actualizado/quitado sin tocar el resto del archivo, `git status` limpio tras materializar (todo excluido), integridad.

### T4 — `agent :add/:remove/:list`
- Casos de uso y CLI; errores `E_AGENT_*`; `--mode` y `--repos`.
- Pruebas: alta en modo repo (todos y lista), alta en modo project, no declarado, sin driver, ya activo, baja completa, listado.

### T5 — `project :link/:unlink/:status`
- Idempotencia de `:link`, regeneración de copias sin edición, `:unlink` completo, `:status` con cada estado de entrada.
- Pruebas: link dos veces sin cambios, origen cambiado, copia editada conservada, enlace roto detectado, unlink deja los repos como antes (TreeHash).

### T6 — `project :doctor`, integración y cierre
- Doctor con todas las comprobaciones de §3 y sonda de versión inyectable en pruebas.
- Prueba de punta a punta vía `cli.Run` con política inyectada: `new` → `repo :add` ×2 → `agent :add claude --mode project` → `agent :add opencode` → `:status` → `:unlink` → `:link` → `agent :remove opencode`, con TreeHash por repo.
- SPEC: códigos y avisos nuevos (`E_AGENT_*`, `W_TARGET_TRACKED`, `W_TARGET_EXISTS`, `W_LOCAL_EDIT`, `W_STRATEGY_FALLBACK`) y decisiones de §3 que la SPEC dejaba abiertas; resultado de P-31 si ya existe. Nota de cierre; `status.md` a "M2 cerrado".

## 6. Riesgos
- Junction por `syscall`: estructura `REPARSE_DATA_BUFFER` delicada; probar en el CI de Windows desde T1.
- Claude Code pide aprobar imports externos una vez: documentarlo en la salida de `agent :add claude`.
- Rutas largas en Windows (>260): mantener rutas relativas cortas; registrar si aparece.

## 7. Registro

| Fecha | Tanda | Resultado |
|---|---|---|
| 2026-11-29 | — | Plan aprobado; P-31 como spike en T1 y "omitir y avisar por archivo" cerradas con Adolfo. |
| 2026-11-29 | T1 | `internal/linkfs`: `Capabilities`, `LinkDir` (junction por `syscall` en Windows, symlink relativo en Linux), `RemoveLink` sin seguir el destino, `CopyTree`, `HashTree` y `LinkTarget`; pruebas en ambos SO. Guía del spike P-31 en `documents/spikes/M2-P31.md`. |
| 2026-11-29 | T2 | `internal/driver`: drivers declarativos de Claude Code y OpenCode, `RenderInstructions` (`CLAUDE.md` y `opencode.json`), `expose` con globs, escape de espacios y `SelectedSkills`; golden en `testdata/`. |
| 2026-11-29 | T3 | `internal/materialize` y ampliación de `guard`: `Plan`/`Apply`/`Undo`, estrategias con respaldo, omisión de rutas versionadas/existentes, edición local, registro en `state`, bloque de exclusión atómico y modo proyecto. Pruebas con git real, integridad y `git status` limpio. |
| 2026-11-29 | T4 | `internal/ops.AddAgent/RemoveAgent/ListAgents` y `agent :add/:remove/:list`: driver y declaración, `--mode`, `--repos` solo en repo, alta/baja/listado, clon y skill ausentes. Códigos `E_AGENT_*` y `E_SKILL_MISSING`. |
| 2026-11-29 | T5 | `project :link/:unlink/:status`: re-materialización idempotente, regeneración de copias sin edición, `:unlink` completo con `state.agents` intacto y `TreeHash` restaurado, `:status` con loom/repos/agentes (ok, faltantes, editadas, enlaces rotos). |
| 2026-11-29 | T6 | `project :doctor` (enlaces, pointers, versiones con sonda inyectable, archivos inesperados, migraciones, H-47), prueba de punta a punta M2 con `runWithPolicy`, SPEC 0.2.4 con códigos/avisos/decisiones y M2 cerrado; `TreeHash` corregido para junctions. Vet Linux/Windows, test, build, gofmt y cross-build de 4 plataformas en verde. |
| 2026-11-29 | T6 (corrección) | La poda solo elimina carpetas creadas por Trama y registradas en `state.materialized` (`Kind: dir`, `Strategy: mkdir`, sin cambiar el format); `Undo` las quita en orden inverso si siguen vacías. Una carpeta vacía preexistente se conserva. `guard.RemoveEmptyDir` sustituye a `PruneEmptyParents`. |
| 2026-11-29 | M2 (ajuste de Adolfo) | `--missing ask\|fetch\|abort` en `agent :add` y `project :link`: `ask` pregunta una vez en stderr si hay terminal (`y/yes/s/si`), `fetch` clona antes de materializar y `abort` corta con `E_REPO_MISSING_CLONES`; un clon fallido da `E_REPO_FETCH_FAILED` sin materializar. Sustituye al `E_REPO_NOT_FOUND` por clon ausente. |
| 2026-11-30 | P-31 (cierre) | ADR0002 enmendado: las skills de Claude Code usan `link` (junction en Windows, symlink en Linux) por defecto con respaldo `copy`; driver, pruebas y SPEC §7.4 actualizados. Resultado del spike registrado. |
| 2026-11-30 | H-51 (registro) | En modo Worktree la app crea `<repo>/.claude/worktrees/<nombre>` con solo lo versionado; ninguna materialización de Trama (link, copy, `CLAUDE.md`, `opencode.json`) llega a esa sesión. Pendiente; posible vía `.worktreeinclude`, sin investigar. SPEC §16 y `status.md`. |
| 2026-11-30 | Destinos de proyecto | `project :new` y `project :join` rechazan un destino dentro de un working tree git (`E_PROJECT_INSIDE_REPO`) o de otro proyecto Trama (`E_PROJECT_NESTED`), comprobado antes de crear nada. Sin `--force`; SPEC §6.1 y pruebas de repo, subdirectorio, anidado y caso válido. |

## 7.1 Preguntas abiertas de M2

1. **`expose` no markdown en OpenCode**: el plan pide listar los archivos no markdown en una sección del archivo generado, pero `opencode.json` no tiene secciones y solo admite `instructions`; se omiten en OpenCode y sí se listan en `CLAUDE.md`.
2. **Códigos no previstos en el plan**: se añadieron `E_AGENT_NOT_ACTIVE` (baja de un agente inactivo) y `E_SKILL_MISSING` (una skill seleccionada no existe en el pool); el plan solo nombraba `E_AGENT_NOT_DECLARED`, `E_AGENT_UNKNOWN` y `E_AGENT_ACTIVE`.
3. **Repo del manifest sin clon** — ~~abierta~~ **resuelta (2026-11-29)**: `agent :add` y `project :link` aceptan `--missing ask|fetch|abort` (por defecto `ask`). `ask` pregunta una vez en stderr si stdin es terminal; `fetch` clona lo que falta antes de materializar; `abort` (o `ask` sin terminal/no) corta con `E_REPO_MISSING_CLONES`. Si el fetch falla, `E_REPO_FETCH_FAILED` y no se materializa nada.
4. **Ruta del spike P-31**: el plan dice `documents/spikes/M2-P31.md`; se creó `documents/spikes/M2-P31.md`, junto a los spikes existentes. El resultado sigue pendiente.
5. **Poda de carpetas vacías** — ~~abierta~~ **corregida (2026-11-29)**: `Apply` registra las carpetas padre que crea (`Kind: "dir"`, `Strategy: "mkdir"`); `Undo` elimina solo esas, en orden inverso y si siguen vacías. Una carpeta vacía preexistente del usuario se conserva.
6. **`project :doctor` y `expose`**: no comprueba archivos expuestos fuera de los targets de instrucciones/skills; se limita a las rutas declaradas por el driver.
7. **H-51 (Worktree)**: la app de escritorio en modo Worktree usa `<repo>/.claude/worktrees/<nombre>`, que solo trae lo versionado; ninguna materialización de Trama llega a esa sesión. Pendiente para cuando Trama esté más desarrollado; posible vía `.worktreeinclude`, sin investigar. Registrado en SPEC §16 y `status.md`.
