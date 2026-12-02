# PLN0002 — M0: pruebas técnicas (spikes) y andamiaje en Go

> **Estado:** cerrado (2026-11-29). Autor: Claude (diseño). Ejecuta: OpenCode, por tandas (salvo T0 y T3, ver cada una).
> Base: `documents/spec/SPEC.md` (borrador 0.2, aprobado el 2026-11-29) y `documents/formulation/FORMULACION.md`.
> Reemplaza a PLN0001 (andamiaje TypeScript), que queda sin ejecutar por el cambio de stack (D-48).
> Cada tanda cierra con `go vet ./...` y `go test ./...` en verde (desde T1), revisión del usuario y registro (changelog del mes y `status.md`). Al cerrar una tanda se detiene y se espera aprobación. Si algo del código contradice el plan o la SPEC, se detiene y se consulta. El agente no hace commit ni push.

## 1. Objetivo y alcance

| Incluye | No incluye |
|---|---|
| Actualizar la capa de contexto (AGENTS.md, conventions, etc.) al modelo 0.2 | Gramática completa de comandos (M1) |
| Retirar el andamiaje TypeScript | Formatos `loom.json`, `knowledge.json`, pointer, state (M1) |
| Módulo Go, binario `trama`, estructura de paquetes | `project`, `repo`, `agent`, `loom`, `skill`, `knowledge` (M1–M6) |
| i18n (`en`, `es`), errores con código estable, códigos de salida | Scripts de instalación y publicación de Releases (M7) |
| CLI mínimo: `--version`, `--help`, acción desconocida | |
| CI en Ubuntu y Windows; compilación cruzada como artefactos | |
| **Spike S1:** marcador `:` en bash, zsh, PowerShell, cmd y Git Bash | |
| **Spike S2/S3:** junctions y `@import` con Claude Code y OpenCode | |

## 2. Lugar en la arquitectura

`internal/` contiene el núcleo, que es puro y testeable; `cmd/trama` es lo único que imprime y que fija el código de salida. Sin dependencias externas: solo la biblioteca estándar de Go.

## 3. Estructura

| Ruta (en el repo) | Pieza |
|---|---|
| `go.mod` | Módulo `github.com/a-cubica-r/OPS-0001-A3R-TRAMA-PROJECT-COR` |
| `cmd/trama/main.go` | Punto de entrada: llama a `cli.Run(args, stdout, stderr) int` |
| `internal/cli/` | Despacho mínimo de M0 (`--version`, `--help`, desconocido) |
| `internal/i18n/` | `en.go`, `es.go` (mapas `map[string]string` con `{param}`), `i18n.go` (`T(key, params)`, `ResolveLang(...)`) |
| `internal/failure/` | `type Error struct { Code, Key string; Params map[string]string }` |
| `internal/version/` | `Version` (inyectada con `-ldflags "-X …"`; `dev` por defecto) |
| `spikes/argecho/main.go` | **Temporal** (S1): imprime `os.Args[1:]` como JSON |
| `.github/workflows/ci.yml` | CI y spike S1 |
| `.gitignore` | Versión para Go (reemplaza la de Node) |
| `documents/spikes/M0-RESULTADOS.md` (en la instancia, fuera del repo) | Informe de S1–S3 |

## 4. Decisiones (cerradas)

| Tema | Decisión |
|---|---|
| Lenguaje | Go, la versión estable más reciente instalada; `go.mod` con la línea `go` que genere `go mod init` (D-48). |
| Dependencias | Ninguna fuera de la biblioteca estándar. Agregar una exige consultarlo. |
| Idioma del código | Inglés en identificadores, comentarios, nombres de archivo y mensajes de commit sugeridos (D-09). La capa de contexto personal (planes, changelog) puede seguir en español. |
| Textos al usuario | Siempre por clave de diccionario; nunca texto suelto. `en` es el idioma por defecto; si falta una clave se usa `en`; si falta en `en`, se devuelve la propia clave (nunca falla). |
| Selección de idioma | `--lang` → `TRAMA_LANG` → (config global en M1) → `en`. Un idioma inválido se ignora y se pasa al siguiente origen. |
| Códigos de error | `E_<AREA>_<CAUSE>` en mayúsculas (p. ej. `E_CLI_UNKNOWN_ACTION`); clave `error.<area>.<cause>` en minúsculas. |
| Salida | Éxito 0; error de uso 2; otro error 1. |
| Procesos externos | `os/exec` con argumentos fijos, sin shell (también en las pruebas). |
| Pruebas | Paquete `testing`, un archivo `_test.go` por archivo; aserciones sobre claves y códigos, nunca sobre texto traducido. Carpetas temporales con `t.TempDir()`. |
| Plataformas de compilación | `windows/amd64`, `windows/arm64`, `linux/amd64`, `linux/arm64`, con `CGO_ENABLED=0`. |

## 5. Contratos

- `i18n.T("cli.unknown_action", map[string]string{"action": ":foo"})` → texto con `{action}` sustituido.
- `cli.Run([]string{"--version"}, out, errOut)` → escribe la versión y devuelve 0.
- `cli.Run([]string{"--help"}, …)` → escribe el texto de ayuda traducido y devuelve 0.
- `cli.Run([]string{"project", ":nope"}, …)` → escribe el error `E_CLI_UNKNOWN_ACTION` traducido en `errOut` y devuelve 2. (En M0 toda acción es desconocida; la gramática real llega en M1.)
- `spikes/argecho`: `argecho a ":b" "c d"` → `["a",":b","c d"]` en una línea JSON.

## 6. Tandas

### T0 — Actualizar la capa de contexto *(la ejecuta Claude, no OpenCode)*
- Reescribir `AGENTS.md`, `context/project.md`, `context/architecture.md`, `context/conventions.md`, `context/environment.md` y `context/status.md` según la SPEC 0.2: Go, inglés en el código, la SPEC en `documents/spec/SPEC.md` (no en el repo), stack sin Node.
- Agregar a PLN0001 una nota fechada: reemplazado por PLN0002.
- Verificación: el usuario revisa que nada siga mencionando TypeScript, `npm` ni "código en español".
- **Motivo:** OpenCode lee estas reglas antes de cada tarea; si siguen hablando de TypeScript, ejecutará el plan con reglas contradictorias.

### T1 — Retirar TypeScript e iniciar el módulo Go
- Borrar del repo: `package.json`, `package-lock.json`, `tsconfig.json`, `tsconfig.build.json`, `src/`, `test/`, `bin/`, `dist/` y `node_modules/` (este último no está versionado). Antes de borrar, listar los archivos y esperar confirmación del usuario.
- `go mod init github.com/a-cubica-r/OPS-0001-A3R-TRAMA-PROJECT-COR`.
- Crear `cmd/trama/main.go` (que solo devuelve 0), `internal/version/`, `.gitignore` para Go (binarios, `dist/`, `*.exe`, `coverage.out`).
- Crear `spikes/argecho/main.go`.
- Verificación: `go vet ./...`, `go test ./...` (acepta "no test files") y `go build ./...`; `go run ./spikes/argecho a ":b" "c d"` imprime `["a",":b","c d"]`.

### T2 — CI y spike S1 (marcador `:`)
- `.github/workflows/ci.yml`, con disparadores `push` y `pull_request` y permisos `contents: read`.
- Job **build-test**: matriz `ubuntu-latest` y `windows-latest`; `actions/checkout`, `actions/setup-go` con la versión de `go.mod`; `go vet ./...`, `go test ./...`, `go build ./...`.
- Job **spike-marker**: compila `argecho` y lo ejecuta con exactamente estos argumentos:
  `project :new --loom-remote "https://x/y" "my project"` y `repo :add "a" :add "b"`
  - En Ubuntu: con `shell: bash` y con zsh (instalar `zsh` con apt; `shell: zsh {0}`).
  - En Windows: con `shell: pwsh`, `shell: cmd` y `shell: bash` (que en Windows es Git Bash).
  - Cada paso compara la salida JSON con la esperada y falla si difiere.
- Job **cross-build**: compila `./cmd/trama` para las cuatro plataformas de §4 y sube los binarios como artefactos (todavía sin Release).
- Verificación: el YAML es válido; el resultado en verde lo confirma el usuario después de subirlo. Lo que se observe en S1 se anota en `M0-RESULTADOS.md`.

### T3 — Spikes S2 y S3 con agentes reales *(los ejecuta el usuario, con una guía que prepara OpenCode)*
OpenCode genera, **fuera del repo** (en `tools/spikes/m0/` de la instancia), un script de preparación y una guía paso a paso. Lo que hay que observar:

| Prueba | Montaje | Qué se observa |
|---|---|---|
| S2a: skill por junction en OpenCode | `loom/skills/demo-skill/SKILL.md` (con una frase marcadora); en `repos/demo/`, `.opencode/skills/demo-skill` como junction hacia ella | ¿OpenCode la lista y la carga? |
| S2b: skill por junction en Claude Code | Igual, en `.claude/skills/demo-skill` | ¿Aparece en `/skills`? ¿Se puede invocar? |
| S2c: skill copiada en Claude Code (control) | Copia real en lugar de junction | Debe funcionar; confirma el respaldo `copy` |
| S3a: `@import` con ruta relativa fuera del repo | `repos/demo/CLAUDE.md` con `@../../loom/knowledge/main/AGENTS.md` (con una frase marcadora) | ¿Claude cita la frase sin leer el archivo a mano? |
| S3b: lo mismo con espacios en la ruta | Carpeta del project con un espacio, escapado con `\` | Igual |
| S3c: `instructions` de OpenCode fuera del repo | `repos/demo/opencode.json` con `"instructions": ["../../loom/knowledge/main/AGENTS.md"]` | ¿OpenCode conoce la frase marcadora? |

- Todo se hace en Windows (y en Linux si hay acceso), sin Modo Desarrollador.
- Verificación: `M0-RESULTADOS.md` con una tabla de resultados (funciona / no funciona / parcial) por prueba, versión de cada agente y sistema operativo.

### T4 — i18n y errores
- `internal/i18n` con las claves `cli.version`, `cli.help`, `error.cli.unknown_action`, `error.cli.unknown_subject`.
- `internal/failure` con `Error` e `Is(code)`.
- Pruebas: sustitución de parámetros, respaldo a `en`, clave inexistente, **paridad de claves `en`/`es`**, prioridad de `ResolveLang` (flag > env > por defecto) e idioma inválido ignorado.
- Verificación: vet y test en verde.

### T5 — CLI mínimo
- `trama --version`, `trama --help`, `--lang en|es`, y sujeto o acción desconocidos → error traducido y salida 2.
- La versión se inyecta en la compilación: `go build -ldflags "-X <módulo>/internal/version.Version=0.0.0-m0" ./cmd/trama`.
- Pruebas: `cli.Run` con `bytes.Buffer` (comparando con `i18n.T(...)`), más una prueba de integración que compila el binario en `t.TempDir()` y lo ejecuta con `os/exec`.
- Verificación: vet, test, build y `./trama --version` (o `trama.exe --version`).

### T6 — Cierre de M0
- Retirar `spikes/argecho` y su job (S1 ya está documentado en `M0-RESULTADOS.md`).
- Revisar que no quede texto suelto fuera de `internal/i18n/`.
- Proponer (sin crearlos) los borradores de ADR0001 "Go como lenguaje y binario único" y ADR0002 "Estrategia de materialización por driver, con los resultados de S2 y S3". Esperar aprobación.
- Si S1, S2 o S3 contradicen la SPEC, listar qué secciones deben cambiar (no las cambia el agente).
- Registro final, `status.md` y marcar el plan como cerrado con nota fechada.

## 7. Registro

| Fecha | Tanda | Resultado |
|---|---|---|
| 2026-11-29 | T0 | Capa de contexto actualizada al modelo de la SPEC 0.2 (Claude). |
| 2026-11-29 | T1 | Andamiaje TypeScript archivado; módulo Go, `cmd/trama`, `internal/version` y `spikes/argecho`; vet/test/build/gofmt en verde. |
| 2026-11-29 | T2 | CI (`build-test`, `spike-marker`, `cross-build`) y tabla S1; S1 10/10; CRLF corregido con `.gitattributes`. |
| 2026-11-29 | T3 | Montajes S2/S3 en `tools\spikes\m0`; el usuario ejecutó 6/6 (Claude Code 2.1.268, OpenCode v2.4.1). |
| 2026-11-29 | T4 | `internal/i18n` y `internal/failure`; pruebas table-driven en verde. |
| 2026-11-29 | T5 | CLI mínimo (`--version`, `--help`, `--lang`) con `E_CLI_*`; unitarias e integración en verde. |
| 2026-11-29 | T6 | Cierre de M0: `spikes/argecho` y job `spike-marker` retirados; ADR en borrador; SPEC a revisar. |

> **Nota de cierre (2026-11-29).** Las tandas T0–T6 están cerradas. M0 queda listo para
> cerrar: faltan la aprobación de ADR0001/ADR0002 y el verde de CI tras retirar
> `spikes/argecho` y el job `spike-marker`.

> **Nota (2026-11-29, Claude).** M0 cerrado. CI verde tras el commit `47c2647`. ADR0001 y ADR0002 aceptados con dos ajustes del revisor: ADR0001 incluye C# como alternativa descartada; ADR0002 deja `copy` por defecto para las skills de Claude Code (S2b solo probó la CLI). La SPEC pasó a 0.2.1 con los resultados de M0. Siguiente: PLN0003 (M1-A).
