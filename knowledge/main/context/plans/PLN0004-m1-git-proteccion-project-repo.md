# PLN0004 — M1-B: git, protección de repos, `project` y `repo`

> **Estado:** cerrado (2026-11-29). Aprobado el 2026-11-29. Autor: Claude (diseño). Ejecuta: OpenCode (T3 Code), por tandas; revisa Claude.
> Base: `documents/spec/SPEC.md` 0.2.2 (§3, §4.3, §6.1, §6.3, §8, §12) y PLN0003 cerrado.
> Cada tanda cierra con `go vet ./...`, `go test ./...`, `go build ./...` y `gofmt -l .` vacío, registro (changelog del mes, `status.md` y §7 de este plan) y parada. Si algo contradice la SPEC, se detiene y se consulta. El agente no hace commit ni push **del repo de Trama**; los commits y pushes de prueba ocurren solo dentro de `t.TempDir()`.

## 1. Objetivo y alcance

| Incluye | No incluye |
|---|---|
| Ejecutor de git seguro (`internal/gitx`) | Materialización de agentes (M2) |
| Protección de repos (`internal/guard`): lista blanca, commit acotado, candado de push, prueba de integridad | `loom :pull/:push`, `repo :check` (M3) |
| `project :new` (con y sin `--loom-remote`) y `project :join` (`--from loom\|repo`, `--dir`) | `project :link/:unlink/:status/:doctor/:migrate` (M2/M4) |
| `repo :add`, `:fetch`, `:remove`, `:list` | `knowledge :import` (M5) |

## 2. Lugar en la arquitectura

- `internal/gitx` es el **único** paquete que lanza `git`. `internal/guard` es el **único** que escribe dentro de un repo de código y el único que llama a las operaciones de escritura de `gitx` sobre ellos.
- `internal/ops` (nuevo) implementa los casos de uso (`NewProject`, `JoinProject`, `AddRepo`, `FetchRepos`, `RemoveRepo`, `ListRepos`), recibe sus dependencias inyectadas (runner de git, entorno, reloj, stdin/stdout para confirmación) y devuelve resultados; no imprime. `internal/cli` traduce y escribe.

## 3. Decisiones (cerradas)

| Tema | Decisión |
|---|---|
| Credenciales [cerrada con Adolfo] | Trama **nunca** lee, pide ni guarda credenciales. Las operaciones de red (`clone`, `fetch`, `push`) heredan stdin/stdout/stderr para que el helper de git (GCM, ssh-agent, askpass) pida lo que necesite. Si stdin no es una terminal (detección sin cgo: `os.Stdin.Stat()` y `ModeCharDevice`), se fija `GIT_TERMINAL_PROMPT=0`; un fallo de autenticación → `E_GIT_AUTH` con la sugerencia de configurar un helper. |
| Autor y mensaje del commit acotado [cerrada con Adolfo] | Autor y committer = identidad git del usuario (`user.name`/`user.email` efectivos en ese repo). Si falta alguno → `E_GIT_IDENTITY`; Trama no inventa una. Mensajes fijos en inglés: `chore(trama): add loom pointer` (alta o cambio) y `chore(trama): remove loom pointer` (baja), con el trailer `Trama-Generated: true` como segundo párrafo (`-m <asunto> -m "Trama-Generated: true"`, sin depender de `--trailer`). |
| `project :new` sobre carpeta no vacía [cerrada con Adolfo] | Destino = `<cwd>/<name>`. Si existe y no está vacío → `E_PROJECT_DIR_NOT_EMPTY` sin tocar nada. Sin `--force` en v1. `<name>` debe ser un segmento seguro (`format.isSafeSegment`, exportado como `format.SafeName`). |
| `project :join` destino | Destino = `<--dir>/<loom.json.name>`; `--dir` por defecto `.`. Misma regla de carpeta no vacía. El loom se clona primero en una carpeta temporal hermana y se mueve al leer el nombre; si algo falla, no queda nada a medias. |
| Entorno de git | Se ejecuta sin shell, con argumentos fijos y `-c protocol.ext.allow=never`. Los hooks del usuario se respetan (no se toca `core.hooksPath`, SPEC §8.3.4). Se eliminan del entorno heredado `GIT_DIR`, `GIT_WORK_TREE`, `GIT_INDEX_FILE`, `GIT_OBJECT_DIRECTORY`, `GIT_ALTERNATE_OBJECT_DIRECTORIES`, `GIT_CEILING_DIRECTORIES`, `GIT_NAMESPACE` y `GIT_CONFIG_*` de parámetros, para que nada externo redirija una operación. Toda URL va después de `--`. `LC_ALL=C` para poder interpretar mensajes. |
| Versión de git | Mínimo **2.30**. `git` ausente → `E_GIT_MISSING`; más viejo → `E_GIT_TOO_OLD` con `{found}` y `{min}`. Se comprueba una vez por invocación. |
| Tiempos máximos | Operaciones locales: 30 s. Operaciones de red: 10 min. Excedido → `E_GIT_TIMEOUT`. |
| Estado del repo | Antes de cualquier escritura acotada se rechaza si hay merge, rebase, cherry-pick, revert o bisect en curso, o HEAD desacoplado (`E_REPO_BUSY` con `{state}`). |
| Commit acotado | `guard` escribe el pointer de forma atómica, luego `git add -- .trama-loomref.json` y `git commit --only -m … -m … -- .trama-loomref.json`. Nunca `--no-verify`. Los cambios del usuario en el índice no se incluyen ni se alteran. Si un hook falla → `E_GIT_HOOK_FAILED`; el pointer queda escrito sin comitear y se informa. Para la baja se borra el archivo y se usa `git commit --only` sobre la ruta (registra la eliminación). |
| Propiedad del pointer | Solo se reescribe un pointer existente si es de Trama (decodifica como `format.Pointer` y valida). Si apunta a **otro** loom → `E_POINTER_FOREIGN` (no se toca). Si ya apunta a este loom → no se comitea nada. Si existe pero no es de Trama → `E_POINTER_NOT_OURS`. |
| Candado de push | Solo se hace push si la rama tiene upstream y **todos** los commits de `@{u}..HEAD` llevan el trailer `Trama-Generated: true` (leído con `git log --format=%(trailers:key=Trama-Generated,valueonly)` o equivalente). Si no hay upstream o hay commits ajenos → no se hace push y se avisa (`W_PUSH_SKIPPED` con la razón); el comando termina con éxito. Nunca `--force`. |
| Integridad | Función de prueba `guard.TreeHash(repo)`: hash del árbol de trabajo y del índice menos la lista blanca. Las pruebas de integración la comparan antes y después de cada comando. |
| Rama del repo | `repo :add` guarda en el manifest la rama por defecto del clon (`git symbolic-ref --short HEAD` tras clonar). |
| Nombre del repo | `--name` o el último segmento de la URL normalizada; debe ser `format.SafeName`; duplicado (por nombre o por URL normalizada) → `E_REPO_EXISTS`. |
| Aviso repo público / loom privado [G-7] | Heurística sin credenciales, solo para URLs https (en ssh no se puede saber sin credenciales): `git ls-remote` con `GIT_TERMINAL_PROMPT=0` y `-c credential.helper=`. Si el repo responde sin credenciales y el loom no → aviso `W_PUBLIC_REPO_PRIVATE_LOOM`. Si no se puede determinar, no se avisa. Nunca bloquea. |
| `repo :remove` | Quita el pointer (commit acotado y push bajo candado) y la entrada del manifest; **no** borra el clon y lo dice. Si el clon no existe, solo actualiza el manifest. |
| Manifest del loom | Los cambios al manifest se escriben en `loom/` de forma atómica pero **no** se comitean ni se empujan en M1-B (eso es `loom :push`, M3); el comando lo recuerda al final. |
| `--loom-remote` | Configura `origin` en el loom recién creado; no hace push. La URL se valida con `urlnorm`. |
| Confirmaciones | M1-B no pide confirmaciones interactivas; las advertencias van a stderr. |
| Pruebas con red | Ninguna prueba sale a internet. Los remotos son repos *bare* locales en `t.TempDir()`, accesibles con `file://` solo mediante `urlnorm.Policy{AllowFile: true}` inyectada desde la prueba. La identidad de git de las pruebas se fija con `GIT_AUTHOR_*`/`GIT_COMMITTER_*` o `-c user.*` en el repo temporal, nunca en la config global. |

## 4. Contratos

```go
// gitx
type Runner interface {
    Run(ctx context.Context, dir string, opts Opts, args ...string) (Result, error)
}
type Opts struct {
    Network     bool      // timeout de red y terminal heredada si es interactivo
    Interactive bool      // stdin es terminal
    Env         []string  // extras ya saneados
}
type Result struct { Stdout, Stderr string; ExitCode int }
func New(env func(string) string) (Runner, error) // comprueba versión
func State(r Runner, dir string) (RepoState, error) // Clean, Merge, Rebase, CherryPick, Revert, Bisect, Detached

// guard
type Guard struct { /* runner, raíz del repo */ }
func (g *Guard) WritePointer(p format.Pointer) (changed bool, err error)
func (g *Guard) RemovePointer() (changed bool, err error)
func (g *Guard) CommitPointer(subject string) error
func (g *Guard) PushIfLocked() (pushed bool, reason string, err error)
func TreeHash(dir string) (string, error) // solo pruebas
```

## 5. Tandas

### T1 — `internal/gitx`
- Runner real con `exec.CommandContext`, sin shell, entorno saneado, `protocol.ext.allow=never`, `LC_ALL=C`, tiempos máximos; comprobación de versión; `State`.
- Mapeo de errores: `E_GIT_MISSING`, `E_GIT_TOO_OLD`, `E_GIT_TIMEOUT`, `E_GIT_FAILED` (con stderr resumido), `E_GIT_AUTH` (patrones `Authentication failed`, `could not read Username`, `Permission denied (publickey)`).
- Pruebas con repos temporales: versión, entorno saneado (un `GIT_DIR` falso en el entorno inyectado no redirige nada), cada estado de `State`, timeout con un contexto corto, URL tras `--`.

### T2 — `internal/guard`
- Lista blanca (en M1-B solo `.trama-loomref.json`), `Lstat` (un symlink o junction en la ruta → `E_GUARD_PATH`), escritura atómica del pointer, propiedad del pointer, commit acotado, baja, candado de push, `TreeHash`.
- Pruebas: cambios del usuario sin indexar e indexados quedan intactos tras el commit acotado; hook `pre-commit` que falla → `E_GIT_HOOK_FAILED` y pointer sin comitear; estados ocupados → `E_REPO_BUSY`; pointer ajeno; candado con commit ajeno, sin upstream y todo de Trama; integridad antes/después.

### T3 — `project :new`
- Estructura SPEC §3.1–§3.2, `loom.json`, `knowledge/main/knowledge.json`, `AGENTS.md` base, `.gitignore` base (H-33), `documents/`, `tools/`, `skills/` (con `.gitkeep`), `git init` del loom, `.trama/state.json`, `--loom-remote`.
- Pruebas: estructura exacta, formatos válidos con `Validate`, carpeta no vacía, nombre inseguro, `--loom-remote` inválido, `--loom-remote` válido (origin configurado, sin push). Binario: `project :new demo` dos veces.

### T4 — `repo :add`, `repo :list`, `repo :remove`
- Flujo de §3 con commit acotado, push bajo candado y aviso G-7; `repo :list` muestra nombre, URL, rama y si el clon existe.
- Pruebas de integración con remotos *bare* locales: alta completa (pointer comiteado y empujado, manifest actualizado, integridad), repo con commits ajenos sin empujar (no push, aviso), pointer ajeno, duplicado, baja (pointer eliminado con commit, clon intacto), identidad ausente.

### T5 — `project :join` y `repo :fetch`
- `--from loom` (clona el loom, valida formatos y `E_FORMAT_NEWER`, crea el project, clona todos los repos) y `--from repo` (clona el repo en temporal, lee su pointer, sigue con el loom). `repo :fetch` clona los que falten.
- Pruebas: join completo, join con un repo inaccesible (continúa con los demás e informa; termina con código 1), loom con formato mayor, `--from repo` sin pointer (`E_POINTER_MISSING`), carpeta destino no vacía.

### T6 — Integración y cierre
- Recorrido de punta a punta con el binario: `new` → `repo :add` ×2 → borrar un clon → `repo :fetch` → `join` desde otra carpeta → `repo :remove`; integridad de cada repo verificada.
- CI: el job `build-test` ya tiene git en Ubuntu y Windows; verificar que las pruebas de integración corren en ambos.
- SPEC: añadir los códigos `E_GIT_*`, `E_GUARD_*`, `E_REPO_*`, `E_POINTER_*`, `E_PROJECT_DIR_NOT_EMPTY` y las advertencias `W_*`; registrar las decisiones de §3 que la SPEC dejaba abiertas. Nota de cierre.

## 6. Riesgos
- Diferencias de git entre Windows y Linux (fin de línea en el pointer: se escribe con LF y `.gitattributes` del repo ajeno puede convertirlo; el hash de integridad debe ignorar esa ruta).
- Mensajes de git en otros idiomas: mitigado con `LC_ALL=C`.
- `git commit --only` con la ruta borrada: cubierto con prueba explícita en T2.

## 7. Registro

| Fecha | Tanda | Resultado |
|---|---|---|
| 2026-11-29 | — | Plan detallado y aprobado; decisiones de credenciales, autor/mensaje y carpeta no vacía cerradas con Adolfo. |
| 2026-11-29 | T1 | `internal/gitx`: runner sin shell, entorno saneado, `-c protocol.ext.allow=never`, `LC_ALL=C`, timeouts, versión mínima, errores y `State`; pruebas con git real. |
| 2026-11-29 | T1 (corrección) | `gitx` recibe `environ func() []string` (`os.Environ` en producción), hereda todo y elimina solo la lista negra; `LC_ALL`/`GIT_TERMINAL_PROMPT` reemplazados sin duplicados. Sustituye el contrato `New(env func(string) string)` de §4. |
| 2026-11-29 | T2 | `internal/guard`: pointer atómico, propiedad, estado, identidad, commit acotado, baja, candado de push y `TreeHash`; pruebas con repo y remoto bare locales. |
| 2026-11-29 | T2 (corrección) | Push explícito al upstream (`git push -- <remote> HEAD:<merge>`, sin `--force`), `WritePointer` devuelve `needsCommit`, `RemovePointer(loom)` con propiedad y sin commit si el pointer no está en HEAD, detección de hook con stderr y deduplicación de entorno por SO. |
| 2026-11-29 | T2 (ajuste) | Un commit fallido es `E_GIT_HOOK_FAILED` solo si el directorio efectivo de hooks (`git rev-parse --git-path hooks`, con `core.hooksPath`) tiene un `pre-commit` o `commit-msg` ejecutable; si no, `E_GIT_FAILED` con el stderr de gitx. |
| 2026-11-29 | T3 | `internal/ops.NewProject` y `project :new`: estructura §3.1–§3.2, `loom.json`, `knowledge/main/knowledge.json`, `AGENTS.md`, `.gitignore` base, `git init -b main` del loom, `.trama/state.json` y `--loom-remote` (origin configurado, sin push). |
| 2026-11-29 | T3 (ajuste) | `.gitkeep` en cada carpeta vacía del loom (`documents`, `tools`, `knowledge/main/{context,context/imported,commands,agents,templates,adapters/claude,adapters/opencode}` y `skills`), con prueba de que git las versiona. |
| 2026-11-29 | T4 | `internal/ops.AddRepo/ListRepos/RemoveRepo` y `repo :add/:list/:remove`: clon en `repos/`, pointer con commit acotado, push bajo candado con aviso, manifest atómico, rama del clon, baja sin borrar el clon y aviso G-7; pruebas con remotos bare locales. |
| 2026-11-29 | T5 | `internal/ops.JoinProject` y `repo :fetch` con `project :join --from loom\|repo`: construcción en carpeta temporal hermana, validación de formatos, `E_POINTER_MISSING`, alta de todos los repos del manifest, fallo por repo sin abortar el resto (salida 1) y clonado de los que falten. |
| 2026-11-29 | T6 | Recorrido de punta a punta como prueba de Go con `cli.runWithPolicy` y `file://` inyectado (`new` → `repo :add` ×2 → borrar clon → `repo :fetch` → `join` → `repo :remove`, integridad `TreeHash` de cada repo), SPEC 0.2.3 con códigos/advertencias/decisiones y nota de cierre, status de M1-B cerrado. Vet Linux/Windows, test, build, gofmt y cross-build de 4 plataformas en verde. |
| 2026-11-29 | T6 (corrección) | `TestSanitizedEnvDoesNotRedirect` compara el toplevel por identidad de carpeta (`os.SameFile`, helper `sameDir`), tolerante a las rutas cortas 8.3 de Windows, y comprueba que no es la carpeta del `GIT_DIR` falso. Sin cambios de producción. |

> **Corrección de T2 (2026-11-29).** El push es explícito al upstream
> (`git push -- <remote> HEAD:<refs/heads/rama>`), nunca `git push` a secas, para
> que `push.default=matching` no suba otras ramas. `RemovePointer` recibe el loom
> y no toca un pointer ajeno.
>
> **Ajuste de T2 (2026-11-29).** Git no escribe la palabra "hook" cuando un hook
> falla, así que la clasificación no depende del stderr: el commit se marca como
> `E_GIT_HOOK_FAILED` si el directorio efectivo de hooks tiene un `pre-commit` o
> `commit-msg` ejecutable. El stderr resumido va en `{stderr}` en ambos casos.
>
> **T4 (2026-11-29).** El pointer toma el loom del `origin` del clon del loom; si
> no hay origin, `repo :add` falla con `E_LOOM_NO_REMOTE` antes de clonar. Un
> `repos/<nombre>` que ya es un clon de la misma URL se adopta en vez de clonarse
> otra vez, lo que hace reintentable un alta a medias y permite probar el candado
> con commits ajenos. Los códigos nuevos (`E_REPO_EXISTS`, `E_REPO_NOT_FOUND`,
> `E_REPO_INVALID_NAME`, `E_LOOM_NO_REMOTE`) y el aviso
> `W_PUBLIC_REPO_PRIVATE_LOOM` se registran en la SPEC en T6. Los remotos
> `file://` solo existen en pruebas, con `urlnorm.Policy{AllowFile: true}` y
> `format.Manifest.ValidateWith`.
>
> **T5 (2026-11-29).** `project :join` construye el proyecto entero en una
> carpeta temporal hermana dentro de `--dir` y la mueve al destino al final; un
> fallo fatal no deja nada. Con `--from repo`, el repo se clona en una carpeta
> temporal solo para leer el pointer (`E_POINTER_MISSING` si falta) y luego se
> vuelve a clonar con el manifest. Un clon de repo que falla se informa por repo
> y el comando termina con 1, conservando el proyecto. `repo :fetch` clona solo
> los que faltan.
>
> **Cierre de M1-B (2026-11-29).** El recorrido de punta a punta es una prueba
> de Go que llama a `cli.runWithPolicy` con `Policy{AllowFile: true}` (sin flags
> ni variables de entorno en el binario): `new`, `repo :add` ×2, borrado de un
> clon, `repo :fetch`, `join` desde otra carpeta y `repo :remove`, con
> `TreeHash` de cada repo alrededor de cada comando. La SPEC 0.2.3 documenta
> todos los códigos `E_GIT_*`, `E_GUARD_*`, `E_REPO_*`, `E_LOOM_*`,
> `E_POINTER_*`, `E_PROJECT_*`, las advertencias `W_*` y las decisiones §3.
> CI ya ejecutaba `go test ./...` en Ubuntu y Windows; la prueba no usa shell ni
> rutas POSIX. Vet Linux/Windows, test, build, gofmt y cross-build de las cuatro
> plataformas en verde.
