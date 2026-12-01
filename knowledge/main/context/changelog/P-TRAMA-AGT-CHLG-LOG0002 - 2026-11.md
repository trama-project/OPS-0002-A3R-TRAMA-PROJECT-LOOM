# Registro de cambios — 2026-11

## 2026-11-29 — PLN0002 T0: capa de contexto actualizada al modelo de la SPEC 0.2

Autor: Claude.

| Archivo | Qué | Por qué |
|---|---|---|
| `AGENTS.md` | Stack Go, código en inglés, SPEC en `../../DOC/docs/SPEC.md`, reglas 1–10 | OpenCode leía reglas de TypeScript y "código en español" |
| `.agents/project.md` | Modelo loom/project/pointer y vocabulario nuevo | La SPEC 0.2 reemplaza instancia/AGT/REP |
| `.agents/architecture.md` | Paquetes Go de M0 (`cmd/trama`, `internal/*`, `spikes/`) | Objetivo de la arquitectura de M0 |
| `.agents/conventions.md` | Convenciones de Go | Cambio de stack |
| `.agents/environment.md` | Módulo, Go 1.27.4, comandos `go` | Cambio de stack |
| `.agents/status.md` | Estado al día | Cierre de la tanda |
| `adapters/opencode/opencode.json` | Permisos: se quitan los de `npm`, se permiten `go vet/test/build/run/mod`, `gofmt`; se niegan `git commit/push/reset/clean` | Los comandos de verificación ahora son de Go |
| `plans/PLN0001` | Nota fechada: reemplazado por PLN0002 | Cambio de stack |

Sin cambios en el repo de código.

## 2026-11-29 — PLN0002 T1: TypeScript retirado y módulo Go iniciado

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `go.mod` | Módulo `github.com/a-cubica-r/OPS-0001-A3R-TRAMA-PROJECT-COR`, línea `go 1.27.4` | Inicio del stack Go (D-48) |
| `cmd/trama/main.go` | Punto de entrada mínimo: `main` vacío (sale con 0) | Andamiaje del binario `trama` |
| `internal/version/version.go` | `Version = "dev"`, inyectable con `-ldflags` | Versión de compilación |
| `spikes/argecho/main.go` | Imprime `os.Args[1:]` como JSON en una línea | Spike S1 (marcador `:`) |
| `.gitignore` | Reemplazado por la versión Go (binarios, `dist/`, `*.exe`, `coverage.out`) | La versión de Node ya no aplica |

El andamiaje TypeScript (`package.json`, `package-lock.json`, `tsconfig*.json`, `src/`, `test/`, `bin/`) **no se borró**: nunca estuvo versionado y se movió, con su estructura, a `TLS\archive\ts-scaffold\` de la instancia (ajuste aprobado por el usuario). `node_modules/` y `dist/` se borraron por ser regenerables.

Verificación: `go vet ./...`, `go test ./...` (solo "no test files"), `go build ./...` y `gofmt -l .` (vacío), todos en verde; `go run ./spikes/argecho a ":b" "c d"` imprime `["a",":b","c d"]`.

## 2026-11-29 — PLN0002 T2: CI y spike S1

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `.github/workflows/ci.yml` | Disparadores `push` y `pull_request`, `permissions: contents: read`; jobs `build-test` (matriz Ubuntu/Windows con vet, test, build y control de `gofmt`), `spike-marker` (5 shells × 2 casos) y `cross-build` (4 plataformas, `CGO_ENABLED=0`, versión `0.0.0-m0`, artefactos) | CI de M0 y spike S1 |
| `DOC/docs/spikes/M0-RESULTADOS.md` (instancia, fuera del repo) | Tabla de S1 vacía (shell × caso, pendiente) | Informe de spikes |

Acciones en su última versión mayor: `actions/checkout@v7`, `actions/setup-go@v7` (con `go-version-file: go.mod`) y `actions/upload-artifact@v7`. En `cmd` la comparación usa `fc` sobre archivos: `if "%a%"=="%b%"` se rompe con comillas y espacios dentro del JSON.

Validación local: estructura y semántica del YAML con un parser propio de subconjunto (sin dependencias nuevas) y ejecución de los 10 cuerpos de shell contra `argecho` (cmd y bash reales; pwsh aproximado con PowerShell 5.1; zsh con bash, no instalado). El resultado real en GitHub lo confirma el usuario al subirlo: no hubo commit ni push.

## 2026-11-29 — PLN0002 T2 (cierre): `.gitattributes` y resultados de S1

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `.gitattributes` | `* text=auto eol=lf`; `*.exe binary` | El checkout de Windows convertía LF a CRLF y `gofmt` fallaba |
| `DOC/docs/spikes/M0-RESULTADOS.md` (instancia, fuera del repo) | Tabla de S1 completa: los 10 casos pasan | Primera ejecución real en GitHub Actions |

La primera ejecución en GitHub Actions (2026-11-29) salió verde salvo `Check formatting` en `windows-latest`: el runner hizo checkout con `core.autocrlf=true`, convirtió LF a CRLF y `gofmt -l` listó los tres archivos `.go`. Se corrigió con `.gitattributes`; el workflow no se modificó. Índice y working tree verificados en LF con `git ls-files --eol`; no hizo falta `git add --renormalize`. Los 10 casos de `spike-marker` (bash, zsh, pwsh, cmd y Git Bash, casos A y B) pasaron.

## 2026-11-29 — PLN0002 T4: i18n y errores con código estable

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/i18n/en.go`, `internal/i18n/es.go` | Diccionarios `map[string]string` con `cli.version`, `cli.help`, `error.cli.unknown_action` y `error.cli.unknown_subject`, con parámetros `{version}`, `{action}` y `{subject}` | Textos al usuario solo por clave |
| `internal/i18n/i18n.go` | `T(lang, key, params)` con respaldo a `en` y a la propia clave; `ResolveLang(flag, env)` (flag > env > `en`, idioma inválido ignorado) | Contratos de §4 y §5 del plan |
| `internal/failure/failure.go` | `Error{Code, Key, Params}`, `New`, `Error()` e `Is(err, code)` con `errors.As`; constantes `E_CLI_UNKNOWN_ACTION` y `E_CLI_UNKNOWN_SUBJECT` | Errores con código estable |
| `internal/i18n/i18n_test.go`, `internal/failure/failure_test.go` | Tablas: sustitución, parámetro ausente literal, respaldo a `en`, clave inexistente, paridad `en`/`es`, prioridad de `ResolveLang`, idioma inválido e `Is` con errores envueltos (`%w`) | Cobertura de T4 |

Diseño sin estado global mutable: `T` es pura (recibe el idioma ya resuelto) y `ResolveLang(flag, env)` no lee el entorno; el idioma viaja explícito y las pruebas no mutan estado global. Los textos se comparan contra lo que devuelve `T`, nunca contra literales traducidos.

Verificación: `go vet ./...`, `go test ./...` (todas verdes), `go build ./...` y `gofmt -l .` vacío. `cmd/trama` no se tocó (queda para T5).

## 2026-11-29 — PLN0002 T5: CLI mínimo

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/cli/cli.go` | `Run(args, env, stdout, stderr)`: `--version`, `--help`, `--lang <code>` y `--lang=<code>`; sin argumentos imprime la ayuda; sujeto, acción o flag desconocidos y valores faltantes a stderr con salida 2 | CLI mínimo de M0 |
| `internal/cli/cli_test.go` | Tabla de `Run` contra `i18n.T` y códigos de salida; prueba de integración que compila el binario con `-ldflags` y verifica `--version` y una salida 2 | Verificación de T5 |
| `internal/i18n/en.go`, `internal/i18n/es.go` | `--lang` en `cli.help`; claves nuevas `error.cli.unknown_flag`, `error.cli.missing_action` y `error.cli.missing_value` | Ayuda completa y errores de uso traducidos |
| `internal/failure/failure.go` | Códigos `E_CLI_UNKNOWN_FLAG`, `E_CLI_MISSING_ACTION` y `E_CLI_MISSING_VALUE` | Distinguir flag desconocido, sujeto sin acción y valor vacío |
| `cmd/trama/main.go` | `os.Exit(cli.Run(os.Args[1:], os.Getenv, os.Stdout, os.Stderr))` | Punto de entrada definitivo |

Se creó `E_CLI_UNKNOWN_FLAG` (`error.cli.unknown_flag`) en vez de reutilizar `E_CLI_UNKNOWN_ACTION`: separa una bandera global mal escrita de una acción de sujeto y da un mensaje más claro. El entorno se inyecta (`env func(string) string`), así que las pruebas no lo mutan.

**Corrección (revisión de Claude):** un sujeto conocido sin acción ya no produce `E_CLI_UNKNOWN_ACTION` con parámetro vacío: emite `E_CLI_MISSING_ACTION` (`error.cli.missing_action`, `{subject}`) con salida 2. Además, conforme a la SPEC 0.2 §5 ("un valor vacío explícito es error"), `--lang` sin valor, `--lang=` y `--lang ""` emiten `E_CLI_MISSING_VALUE` (`error.cli.missing_value`, `{flag}`) con salida 2; un idioma no soportado (`--lang fr`) se sigue ignorando. Se añadieron los casos a la tabla y se amplió `exitCode`.

Verificación: `go vet ./...`, `go test ./...` (todas verdes, incluida la integración), `go build ./...` y `gofmt -l .` vacío. Binario con versión `0.0.0-m0`: `--version` → `trama 0.0.0-m0` (0); `--help` y `--lang es --help` → ayuda en el idioma elegido (0); `project :new` → `unknown action: :new` por stderr (2); `project` → `missing action for subject: project` (2); `--lang` y `--lang=` → `missing value for flag: --lang` (2).

## 2026-11-29 — PLN0002 T3 (preparación): montajes y guía de S2/S3

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `TLS\spikes\m0\setup.ps1` (instancia, fuera del repo) | Crea dos variantes (`plain`, `with space`) con loom (`AGENTS.md` y skill), repos demo con git, junctions en `.opencode` y `.claude`, copia de control, `CLAUDE.md` y `opencode.json`; `-Clean` seguro | Montajes de S2/S3 |
| `TLS\spikes\m0\GUIA.md` (instancia) | Pasos, preguntas literales, criterios de éxito/fallo y dónde anotar cada prueba | La ejecuta el usuario |
| `DOC/docs/spikes/M0-RESULTADOS.md` | Tabla vacía de S2/S3 (prueba, agente, versión, SO, resultado, nota) | Registro de resultados |

No se tocó el repo de código. `-Clean` elimina los repos demo y deja el `loom` intacto a propósito, para comprobar que retirar un junction no borra su destino. Verificado: setup, `-Clean` (marcadores del loom intactos) y setup dos veces más (idempotente). PowerShell 5.1, sin admin ni Modo Desarrollador. En la variante con espacio, el `@import` usa la ruta con el espacio escapado (`@../../../with\ space/...`), como documenta Claude Code. No se ejecutaron Claude Code ni OpenCode.

## 2026-11-29 — PLN0002 T6: cierre de M0

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `spikes/argecho/` | Retirado | El spike S1 ya está documentado en `M0-RESULTADOS.md` |
| `.github/workflows/ci.yml` | Job `spike-marker` retirado; `build-test` y `cross-build` intactos | S1 ya no se ejecuta en CI |
| `.agents/plans/PLN0002` | Registro §7 con una fila por tanda y nota de cierre fechada | Cierre de M0 |

Auditoría de textos: no hay `fmt.Print`/`Fprint` con literales fuera de `internal/i18n` y `internal/cli`; `cli` imprime solo `i18n.T` y `cmd/trama` solo pasa `os.Stdout`/`os.Stderr`.

ADR0001 y ADR0002 entregados en borrador (no guardados en `decisions/`). SPEC sin editar; secciones a revisar: §5 (retirar `[verify]` del marcador, añadir `--lang` y `E_CLI_MISSING_VALUE`), §7.3/§7.4 (junctions verificados, `@import` externo con aprobación y espacios escapados, skills de Claude con `link` y respaldo `copy`), §14 (retirar la nota del scaffold TypeScript), §15 (M0 cumplido) y §16 (cerrar P-27 y P-30).

Verificación: `go vet ./...`, `go test ./...`, `go build ./...` y `gofmt -l .` vacío; YAML válido con `build-test` y `cross-build`, sin referencias a `argecho`. Sin commit ni push.

## 2026-11-29 — PLN0003 T1: gramática y tabla de comandos

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/grammar/grammar.go` | `Parse`, `Invocation`, `Action`, `Globals`, `Commands` (22 acciones de SPEC §6) y las reglas de §4 | Gramática completa y tabla como dato |
| `internal/grammar/grammar_test.go` | Tablas: globales, acciones, orden, `--`, `=`/espacio, vacío, duplicado, enum, argumento faltante/sobrante, defaults con `Mod` y cobertura de §6 | Verificación de T1 |
| `internal/cli/cli.go` | Despacho con `grammar`; comandos conocidos → `E_CLI_NOT_IMPLEMENTED` (salida 1); `--help`, `--version` y `--lang` intactos | Un solo despachador |
| `internal/failure/failure.go` | Códigos `E_CLI_ARG_POSITION`, `E_CLI_TOO_MANY_ARGS`, `E_CLI_MISSING_ARG`, `E_CLI_MULTIPLE_ACTIONS`, `E_CLI_DUPLICATE_FLAG`, `E_CLI_INVALID_VALUE` y `E_CLI_NOT_IMPLEMENTED` | Errores con código estable |
| `internal/i18n/en.go`, `internal/i18n/es.go` | Claves nuevas con paridad | Textos solo por diccionario |
| `internal/i18n/i18n_test.go` | Claves nuevas en la lista requerida | Evitar que falten sin detectarse |
| `internal/cli/cli_test.go` | Acción conocida no implementada, argumento faltante, enum inválido y varias acciones; integración con `:bogus` | Nuevo comportamiento |

La tabla es dato, no un `switch`, e incluye las 22 acciones de SPEC §6. `--dir` se representa con `.` y el comando lo resolverá contra el cwd. Verificación: vet/test/build/gofmt en verde; los siete casos de binario dieron 1, 2, 2, 2, 2, 2 y 1. Sin commit ni push.

## 2026-11-29 — PLN0003 T1 (corrección)

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/grammar/grammar.go` | Argumento vacío → `E_CLI_MISSING_ARG`; valor separado de un modificador o de `--lang` que empieza por `--` o `:` → `E_CLI_MISSING_VALUE`; `--lang` ante un sujeto conocido → `E_CLI_MISSING_VALUE` | Reglas de valores revisadas |
| `internal/grammar/grammar_test.go`, `internal/cli/cli_test.go` | Casos nuevos para las tres reglas y para la forma `--mod=valor` | Cobertura |

La regla queda documentada en el comentario de `Parse`: un valor separado no puede empezar por `--` o `:`; para esos valores se usa `--mod=valor` (o `--lang=valor`).

## 2026-11-29 — PLN0003 T2: normalización y validación de URLs

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/urlnorm/urlnorm.go` | `Normalize`, `Validate`, `Policy{AllowFile}`; solo `https`, `ssh` y `git@`; rechaza `http`, `file` (salvo política), `ext::`, vacías, espacios y credenciales | Contratos de §4.5 y §12 |
| `internal/urlnorm/urlnorm_test.go` | Tablas de normalización, equivalencias, rechazos y `AllowFile` | Cobertura 100% |
| `internal/failure/failure.go` | Códigos `E_URL_INVALID` y `E_URL_SCHEME` | Errores estables |
| `internal/i18n/en.go`, `internal/i18n/es.go` | Claves `error.url.invalid` y `error.url.scheme` con paridad | Textos solo por diccionario |

Decisión de normalización: `https://host/a/b`, `ssh://git@host/a/b` y `git@host:a/b` → `host/a/b` (sin esquema), para que el manifest detecte duplicados entre transportes. Host en minúsculas, sin `.git` final ni `/` final; el puerto se conserva. `ext::` se rechaza antes de mirar espacios; `file://` solo se acepta con `Policy.AllowFile` y `Normalize` lo rechaza siempre.

Verificación: vet/test/build/gofmt en verde; cobertura `urlnorm` 100 %; los cuatro casos de binario dieron 2, 2, 2 y 1. Sin commit ni push.

## 2026-11-29 — PLN0003 T2 (corrección)

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/urlnorm/urlnorm.go` | Rechaza segmentos `.`, `..` y vacíos; controles (< 0x20 y 0x7F) en host y ruta decodificados; exige ruta no vacía en https/ssh; quita 443/22 por defecto; documenta que la ruta conserva mayúsculas | Correcciones de la revisión |
| `internal/urlnorm/urlnorm_test.go` | Casos de segmentos, controles, ruta ausente, puertos por defecto y `file://` | Cobertura |

`https://github.com/a/../b`, `git@github.com:../x`, `https://github.com/a//b` y `https://github.com/a/b%00` ahora dan `E_URL_INVALID`; `https://h:443/a/b` y `ssh://git@h:22/a/b` normalizan igual que `git@h:a/b`. Cobertura de `urlnorm`: 95.8 %.

## 2026-11-29 — PLN0003 T3: formatos y almacenamiento

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/format/format.go` | `Manifest`, `Knowledge`, `Pointer` y `State` con los tags de §4; constantes `Supported…Format`; `Validate()` por tipo (formato, rutas relativas, duplicados por nombre/URL, selección de skills, agentes y state) | Contratos de §4 y §9 |
| `internal/store/store.go` | `ReadJSON` estricto (`DisallowUnknownFields`, sin datos extra) y `WriteJSON` atómico (temporal en la misma carpeta, `Sync`, `Rename`, sin temporales) | Almacenamiento seguro |
| `internal/failure/failure.go` | `E_FORMAT_INVALID`, `E_FORMAT_NEWER`, `E_STORE_READ` y `E_STORE_WRITE` | Errores estables |
| `internal/i18n/en.go`, `internal/i18n/es.go` | Claves `error.format.*` y `error.store.*` con paridad | Textos solo por diccionario |
| `internal/format/format_test.go`, `internal/store/store_test.go` | Ida y vuelta, validaciones, campo desconocido, JSON truncado, formato ausente/mayor, rutas absolutas/`..`, duplicados, `skills`, escritura atómica y fallo de rename | Pruebas de T3 |

Decisión: `format 1` para los cuatro tipos; un `format` mayor devuelve `E_FORMAT_NEWER` con `{file}`, `{found}` y `{supported}`; 0 o ausente es `E_FORMAT_INVALID`. `ReadJSON` no valida el formato (lo hace `Validate`), pero rechaza campos desconocidos y datos extra. `WriteJSON` usa `os.Rename`, que reemplaza el destino en Windows; si el rename falla, el original queda intacto y no queda temporal. Cobertura: `format` 97.3 %, `store` 85.0 %.

Verificación: vet/test/build/gofmt en verde. Sin commit ni push.

## 2026-11-29 — PLN0003 T3 (corrección)

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/store/store.go` | `ReadFormatted(path, supported, v)`: mira `format` sin estricto y devuelve `E_FORMAT_NEWER` antes del decode estricto; `ReadRaw`/`WriteRaw`; `E_STORE_NOT_FOUND` si el archivo no existe | Un formato nuevo con campos nuevos debe pedir actualizar Trama, no dar un error de campo desconocido |
| `internal/format/format.go` | `isSafeSegment` rechaza nombres reservados de Windows (`CON`, `PRN`, `AUX`, `NUL`, `COM1-9`, `LPT1-9`, también con extensión), nombres que acaban en punto o espacio y los caracteres `< > " \| ? *` | Nombres de repo/skill usables como carpeta en Windows |
| `internal/failure/failure.go`, `internal/i18n/en.go`, `internal/i18n/es.go` | `E_STORE_NOT_FOUND` y clave `error.store.not_found` | Distinguir archivo ausente de error de lectura |

Pruebas: `{"format":2,"newField":true}` → `E_FORMAT_NEWER`; `{"format":1,"newField":true}` → `E_FORMAT_INVALID`; archivo ausente → `E_STORE_NOT_FOUND`; nombres reservados y caracteres prohibidos. Cobertura: `format` 98.3 %, `store` 86.0 %.

## 2026-11-29 — PLN0003 T4: migraciones y localización del project

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/migrate/migrate.go` | `Migration{From, Apply}`, `Registry` (tabla por tipo), `Check`, `Run` (cadena N→N+1) y `RunFile` (escribe con `WriteRaw` solo si cambió); registro v1 vacío | Migraciones numeradas e idempotentes |
| `internal/project/project.go` | `Locate(start)` sube por los padres hasta `.trama/state.json`; gana el más cercano; `E_PROJECT_NOT_FOUND` | Localizar el project desde el cwd |
| `internal/failure/failure.go`, `internal/i18n/en.go`, `internal/i18n/es.go` | `E_PROJECT_NOT_FOUND`, `E_MIGRATE_MISSING` y sus claves | Errores estables |

Decisión: `Check` distingue al día, necesita migrar y formato más nuevo; un hueco en la cadena da `E_MIGRATE_MISSING`; `RunFile` no reescribe si no cambió. Pruebas con `t.TempDir`: orden, idempotencia, hueco, archivo ausente, escritura atómica y `Locate` en raíz, anidado y más cercano. Cobertura: `migrate` 84.2 %, `project` 93.3 %.

Verificación: vet/test/build/gofmt en verde. Sin commit ni push.

## 2026-11-29 — PLN0003 T4 (corrección)

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/migrate/migrate.go` | Tras cada `Apply`, relee el `format` y exige `current+1`; si no, `E_MIGRATE_BROKEN` con `{kind}` y `{from}` | Una migración que no sube el formato o salta versiones no puede pasar en silencio |
| `internal/migrate/migrate_test.go` | Casos de migración que no avanza y que salta dos versiones | Cobertura |

## 2026-11-29 — PLN0003 T5: configuración global y `config :lang`

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/config/config.go` | `Dir(goos, env)`, `Load`, `Save`, `Default` y `ResolveLang` con `Origin`; ruta Windows/Linux; `ReadFormatted`/`WriteJSON` | Config global y orden de idioma |
| `internal/cli/cli.go` | Carga la config, resuelve `flag → env → config → en` con origen y ejecuta `config :lang` (mostrar/guardar) | Primer comando real |
| `internal/i18n/i18n.go` | `Supported(lang)`; `ResolveLang` usa el helper | Reutilizar la lista de idiomas |
| `internal/failure/failure.go`, `internal/i18n/en.go`, `internal/i18n/es.go` | `E_CONFIG_INVALID_LANG`, `E_CONFIG_NO_DIR`, `E_MIGRATE_BROKEN` y sus claves | Errores estables y textos |

`config :lang` sin argumento muestra el idioma y el origen traducido; con `en|es` guarda y confirma en el idioma nuevo; otro valor da `E_CONFIG_INVALID_LANG` (salida 2: valor de uso inválido). `E_CONFIG_NO_DIR` sale 1. Config ausente = valores por defecto; `format` mayor da `E_FORMAT_NEWER`; un `lang` inválido en la config se ignora. Pruebas: rutas Windows/Linux, cuatro orígenes, config ausente/mayor, guardado y lectura, y CLI en `en`/`es`. Cobertura: `config` 96.9 %, `cli` 90.2 %, `migrate` 85.2 %.

Verificación: vet/test/build/gofmt en verde; binario con `config :lang`, `config :lang es`, `config :lang`, `--lang en config :lang` y `config :lang fr` (0, 0, 0, 0, 2). Sin commit ni push.

## 2026-11-29 — PLN0003 T5 (corrección)

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/cli/cli.go` | Si `config.Load` falla, usa `config.Default()`, escribe una advertencia traducida (`cli.config.ignored`) y sigue; `--help`/`--version` no fallan. Al escribir, `E_FORMAT_NEWER` si la config es más nueva y `E_CONFIG_UNREADABLE` si está dañada | Una config rota no puede inutilizar el binario ni el comando que la repara |
| `internal/failure/failure.go`, `internal/i18n/*` | `E_CONFIG_UNREADABLE` y claves `error.config.unreadable`/`cli.config.ignored`; `error.format.invalid` pasa a "invalid file format" / "formato de archivo no válido" | Errores y textos claros |
| `internal/cli/cli_test.go` | Config truncada y `format 2` × `--help`, `--version`, `config :lang` (advertencia, exit 0) y `config :lang en` (rechazo) | Cubre el error real |

Advertencia y error son mensajes separados: la advertencia no cambia el código de salida del comando.

## 2026-11-29 — PLN0003 T6: cierre de M1-A

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `DOC\docs\SPEC.md` | 0.2.2: tabla completa de códigos `E_CLI_*`, `E_URL_*`, `E_FORMAT_*`, `E_STORE_*`, `E_MIGRATE_*`, `E_PROJECT_*`, `E_CONFIG_*`; valores separados `--`/`:`; URL normalizada `host/path`; nombres reservados de Windows; origen de idioma y config ignorada | Registrar lo que M1-A fijó |
| `PLN0003` | Estado cerrado, filas T5 (corrección) y T6, nota de cierre y cobertura de §4 | Cierre del plan |

Verificación: `go vet`, `go test ./... -cover` (sin `-race`: el entorno no tiene gcc), `go build`, `gofmt -l` vacío y cross-build `CGO_ENABLED=0` para `linux/amd64`, `linux/arm64`, `windows/amd64` y `windows/arm64`, todos en verde. Sin commit ni push.

## 2026-11-29 — PLN0003 (ajuste cosmético): advertencia de config sin ruta repetida

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/cli/cli.go` | `configReason` traduce la razón sin `{file}`; `warnConfigIgnored` usa esa razón | Evitar `ignoring configuration X: invalid file format: X` |
| `internal/i18n/en.go`, `internal/i18n/es.go` | Claves `cli.config.reason.*` | Razones cortas y traducidas |
| `internal/cli/cli_test.go` | `TestConfigReason` y advertencia sin ruta en `TestConfigLoadIgnored` | Prueba del ajuste |

## 2026-11-29 — PLN0004 T1: ejecutor de git seguro

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/gitx/gitx.go` | `Runner`, `Opts`, `Result`, `New`/`NewWithTimeouts`, entorno saneado, `-c protocol.ext.allow=never`, `LC_ALL=C`, timeouts 30 s/10 min, versión mínima 2.30, mapeo de errores y `State` | Único paquete que lanza git |
| `internal/gitx/gitx_test.go` | Versión (incluida `2.45.1.windows.1`), entorno saneado, `GIT_TERMINAL_PROMPT`, timeouts, URL tras `--` y cada estado con repos reales | Pruebas de T1 |
| `internal/failure/failure.go`, `internal/i18n/en.go`, `internal/i18n/es.go` | `E_GIT_MISSING`, `E_GIT_TOO_OLD`, `E_GIT_TIMEOUT`, `E_GIT_AUTH` y `E_GIT_FAILED` | Errores estables |

El entorno parte de una lista blanca (PATH, HOME/APPDATA, helpers SSH/GIT, identidad de test) y elimina `GIT_DIR`, `GIT_WORK_TREE`, `GIT_INDEX_FILE`, `GIT_OBJECT_DIRECTORY`, `GIT_ALTERNATE_OBJECT_DIRECTORIES`, `GIT_CEILING_DIRECTORIES`, `GIT_NAMESPACE` y `GIT_CONFIG_*` de parámetros; `Opts.Env` también se filtra. `State` usa `rev-parse --git-path` (worktrees) y `rev-parse --abbrev-ref HEAD` para detached. Las pruebas usan repos en `t.TempDir`, identidad local y ningún acceso a red.

Verificación: vet/test/build/gofmt en verde; `internal/gitx` 87.4 % de cobertura. Sin commit ni push del repo de Trama.

## 2026-11-29 — PLN0004 T1 (corrección): entorno completo inyectado

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/gitx/gitx.go` | `New(environ func() []string)` / `NewWithTimeouts`; el hijo hereda todo el entorno inyectado, se eliminan solo las variables prohibidas y se reemplazan `LC_ALL`/`GIT_TERMINAL_PROMPT` sin duplicados | Proxies, certificados, DBus y GCM deben llegar a git |
| `internal/gitx/gitx_test.go` | Proxies, CA, DBUS y GCM intactos; cada prohibida en mayúsculas y minúsculas; `LC_ALL`/`GIT_TERMINAL_PROMPT` del usuario sobrescritos sin duplicados | Cobertura |

El contrato de §4 (`New(env func(string) string)`) queda sustituido por `New(environ func() []string)`; en producción se pasa `os.Environ`.

## 2026-11-29 — PLN0004 T2: protección de repos

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/guard/guard.go` | `WritePointer`, `CommitPointer`, `RemovePointer`, `PushIfLocked` y `TreeHash`; lista blanca solo `.trama-loomref.json` | Único punto de escritura dentro de un repo |
| `internal/guard/guard_windows.go`, `guard_other.go` | Detección de symlink/junction con `Lstat` y atributos de Windows | `E_GUARD_PATH` |
| `internal/guard/guard_test.go` | Integridad de cambios del usuario, hook, estados, propiedad del pointer, baja, candado de push, symlinks e identidad | Pruebas con git real y remoto bare local |
| `internal/failure/failure.go`, `internal/i18n/*` | `E_GUARD_PATH`, `E_REPO_BUSY`, `E_GIT_IDENTITY`, `E_GIT_HOOK_FAILED`, `E_POINTER_FOREIGN`, `E_POINTER_NOT_OURS` y claves de `W_PUSH_SKIPPED` | Errores y avisos estables |

El commit acotado usa exactamente `git add -- .trama-loomref.json` y `git commit --only -m '<asunto>' -m 'Trama-Generated: true' -- .trama-loomref.json`, sin `--no-verify`. El candado no fuerza: sin upstream o con commits ajenos devuelve `no-upstream`/`foreign-commits`; si todo es de Trama, hace `git push` con `Opts.Network`. `TreeHash` cubre el árbol de trabajo (sin `.git` ni el pointer); la integridad del índice se comprueba además con `git diff --cached`, como pide la revisión.

Verificación: vet/test/build/gofmt en verde; `internal/guard` 75.5 % de cobertura (los symlinks se saltan en Windows sin privilegio). Sin commit ni push del repo de Trama.

## 2026-11-29 — PLN0004 T2 (corrección)

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/guard/guard.go` | Push explícito al upstream (`git push -- <remote> HEAD:<merge>`), `WritePointer` devuelve `needsCommit`, `RemovePointer(loom)` con propiedad y sin commit si el pointer no está en HEAD, detección de hook con `{stderr}` y `E_GIT_FAILED` para fallos que no son de hook | Los cuatro errores de la revisión |
| `internal/gitx/gitx.go` | Deduplicación del entorno sin distinguir mayúsculas en Windows (`goos` inyectable en el runner) | `PATH`/`Path` no deben duplicarse en Windows |
| `internal/guard/guard_test.go`, `internal/gitx/gitx_test.go` | `push.default=matching` con `feat` intacta, reintento tras hook, baja de pointer ajeno, baja de pointer no comiteado (sin indexar y indexado), fallo no-hook y deduplicación Windows | Regresiones de la revisión |

El candado resuelve `symbolic-ref --short HEAD`, `branch.<rama>.remote` y `branch.<rama>.merge`, y empuja solo `HEAD:<merge>`; no usa `--force`. Tras un fallo de hook, un nuevo `WritePointer` devuelve `needsCommit=true` y el commit se reintenta. Un pointer que nunca estuvo en HEAD se quita del índice (`git rm --cached --quiet`) y se borra sin commit.

Verificación: vet/test/build/gofmt en verde; `internal/gitx` 88.2 %, `internal/guard` 76.2 %. Sin commit ni push del repo de Trama.

## 2026-11-29 — PLN0004 T2 (ajuste de hook)

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/guard/guard.go` | El commit fallido se clasifica como `E_GIT_HOOK_FAILED` solo si el directorio efectivo de hooks (`git rev-parse --git-path hooks`, que respeta `core.hooksPath`) tiene un `pre-commit` o `commit-msg` ejecutable; si no, se devuelve el `E_GIT_FAILED` de gitx | Git no escribe la palabra "hook" cuando el hook falla |
| `internal/guard/guard_windows.go`, `guard_other.go` | `isExecutable` por SO (en Windows cualquier archivo; en el resto, bit de ejecución) | Un hook no ejecutable no lo corre git |
| `internal/guard/guard_test.go` | Hook que solo imprime `lint failed`; segundo caso con `commit-msg` en `core.hooksPath` | Regresión de la revisión |

El stderr resumido de gitx sigue yendo en `{stderr}` tanto en el error de hook como en el de git.

Verificación: `TestCommitPointerHookFailure` y `TestCommitPointerHooksPath` en verde; suite completa en verde.

## 2026-11-29 — PLN0004 T3 (`project :new`)

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/ops/ops.go` | `NewProject`: valida nombre y URL, rechaza un destino no vacío sin tocarlo, crea `.trama/{state.json,backup}`, `repos/`, el loom con `loom.json`, `knowledge/main/{knowledge.json,AGENTS.md,context/imported,commands,agents,templates,adapters/{claude,opencode}}`, `documents/`, `tools/`, `skills/.gitkeep`, `.gitignore` base y `git init -b main`; `--loom-remote` configura `origin` sin push | T3 |
| `internal/ops/ops_test.go` | Estructura exacta, `Validate` de los tres formatos, carpeta no vacía, nombres inseguros, `--loom-remote` inválido y válido (origin, sin refs) | T3 |
| `internal/cli/cli.go`, `internal/cli/cli_test.go` | `project :new` conectado; pruebas en proceso y de binario (`project :new demo` dos veces) | T3 |
| `internal/format/format.go`, `format_test.go` | `SafeName` exportado sobre `isSafeSegment`, con pruebas | Nombre de proyecto como segmento seguro |
| `internal/failure/failure.go`, `internal/i18n/en.go`, `es.go`, `i18n_test.go` | `E_PROJECT_DIR_NOT_EMPTY` (salida 1), `E_PROJECT_INVALID_NAME` (salida 2) y mensajes de alta y remoto | Errores y mensajes estables por clave |

`knowledge.json` nace con `skills: ["*"]` y `agents: ["claude", "opencode"]` (los drivers de la v1) para que el loom sirva sin editar el descriptor. El proyecto no es un repo git: solo se inicializa el loom, sin commit; el primer commit del loom es de `loom :push` (M3).

Verificación: vet/test/build/gofmt en verde; `internal/ops` 74.6 %, `internal/cli` 90.8 %, `internal/format` 98.3 %, `internal/guard` 76.7 %. Sin commit ni push del repo de Trama.

## 2026-11-29 — PLN0004 T3 (ajuste `.gitkeep`)

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/ops/ops.go` | `.gitkeep` en `skills`, `documents`, `tools`, `knowledge/main/{context,context/imported,commands,agents,templates,adapters/claude,adapters/opencode}` | Git no versiona carpetas vacías: sin el archivo, el clon del loom las perdería |
| `internal/ops/ops_test.go` | Comprueba los diez `.gitkeep` y que `git add -A` + `git ls-files` los versiona | Regresión de la revisión |

## 2026-11-29 — PLN0004 T4 (`repo :add`, `:list`, `:remove`)

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/ops/repos.go` | `AddRepo` (clon o adopción del clon existente, rama por defecto, pointer con commit acotado, manifest atómico, push bajo candado, G-7), `ListRepos` (nombre, URL, rama y clon) y `RemoveRepo` (pointer con commit, manifest, clon intacto) | T4 |
| `internal/ops/repos_test.go`, `repos_internal_test.go` | Alta completa con push, commits ajenos sin push, pointer ajeno, duplicado, identidad ausente, nombre inseguro, URL inválida, loom sin origin, listado con y sin clon, baja con y sin clon, baja con pointer ajeno y heurística G-7 | Pruebas de la tanda con remotos bare locales |
| `internal/cli/cli.go`, `cli_test.go` | `repo :add`, `:list` y `:remove`; avisos a stderr, recordatorio del manifest local, detección de terminal para credenciales y `E_REPO_INVALID_NAME` con salida 2 | T4 |
| `internal/guard/guard.go` | `AllowPrompt(bool)` para que el push de red herede la terminal | Credenciales de git (§3) |
| `internal/urlnorm/urlnorm.go`, `format/format.go` | `NormalizeWith` y `Manifest.ValidateWith` con política de URL | `file://` solo en pruebas, sin relajar producción |
| `internal/failure/failure.go`, `internal/i18n/*` | `E_REPO_EXISTS`, `E_REPO_NOT_FOUND`, `E_REPO_INVALID_NAME`, `E_LOOM_NO_REMOTE`, `W_PUBLIC_REPO_PRIVATE_LOOM` y mensajes de add/list/remove | Códigos y textos estables |

El pointer usa el `origin` del clon del loom; sin origin, el alta falla con `E_LOOM_NO_REMOTE` antes de clonar. Un `repos/<nombre>` que ya es un clon de la misma URL se adopta (no se vuelve a clonar); así un alta a medias se puede reintentar y el caso de commits ajenos se prueba sin red. La identidad se comprueba antes de clonar, para no dejar un clon huérfano. `repo :remove` nunca borra el clon y lo dice; si el clon falta, solo edita el manifest. Los códigos y el aviso nuevos se registrarán en la SPEC en T6. Todo lo que escribe en el repo de código pasa por `guard`.

Verificación: vet/test/build/gofmt en verde; `internal/ops` 78.5 %, `internal/cli` 88.1 %, `internal/guard` 76.3 %, `internal/urlnorm` 95.0 %, `internal/format` 98.3 %. Sin commit ni push del repo de Trama.

## 2026-11-29 — PLN0004 T5 (`project :join` y `repo :fetch`)

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/ops/join.go` | `JoinProject`: proyecto en carpeta temporal hermana, validación de manifest y `knowledge/main/knowledge.json`, nombre seguro, destino vacío, state local, clon de todos los repos y movimiento atómico al destino; `--from repo` descubre el loom con un clon temporal y `E_POINTER_MISSING` | T5 |
| `internal/ops/repos.go` | `FetchRepos`: clona solo los repos cuyo directorio falta, sin abortar por un fallo; `readLoom` y `cloneRepo` compartidos | T5 |
| `internal/ops/join_test.go` | Join completo, repo inaccesible, formato mayor, destino no vacío, nombre inseguro, `--from repo` con y sin pointer, pointer ilegible, knowledge ausente, URL inválida, destino vacío aceptado, fetch con altas, fallos y todo presente | Pruebas con remotos bare locales |
| `internal/cli/cli.go`, `cli_test.go` | `project :join` y `repo :fetch`; informe por repo, resumen de fallos con salida 1 y `printFailure` compartido | T5 |
| `internal/failure/failure.go`, `internal/i18n/*` | `E_POINTER_MISSING` y mensajes de join/fetch | Contrato estable |

El proyecto se construye en `.trama-join-*` dentro de `--dir` y se renombra al destino al final: un fallo fatal no deja nada a medias. Si un repo no se puede clonar, se informa y el comando termina con 1 conservando el proyecto y los demás clones. `repo :fetch` clona solo los que faltan y hace lo mismo con los fallos. Los pointers de los repos clonados vienen del remoto; join y fetch no los reescriben. `E_POINTER_MISSING` se registrará en la SPEC en T6.

Verificación: vet/test/build/gofmt en verde; `internal/ops` 79.5 %, `internal/cli` 86.3 %, `internal/guard` 76.3 %, `internal/urlnorm` 95.0 %, `internal/format` 98.3 %. Sin commit ni push del repo de Trama.

## 2026-11-29 — PLN0004 T6 (integración y cierre de M1-B)

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/cli/e2e_test.go` | Recorrido `new` → `repo :add` ×2 → borrar clon → `repo :fetch` → `join` → `repo :remove` con remotos bare locales, `runWithPolicy` y `Policy{AllowFile: true}`, `TreeHash` de cada repo alrededor de cada comando | T6; sin flags ni variables de entorno en el binario |
| `internal/cli/cli.go` | `Run` delega en `runWithPolicy` (política cero en producción) y la propaga a `new`, `join`, `add`, `fetch`, `list` y `remove`; `stdinIsTerminal` es una variable para forzar el camino no interactivo en pruebas | Seam de pruebas pedido |
| `internal/ops/ops.go`, `internal/guard/guard.go`, `internal/format/format.go` | `ProjectNewOptions.URLPolicy`, `Guard.SetURLPolicy` y `Pointer.ValidateWith` | Que el `file://` inyectado llegue también al pointer, solo en pruebas |
| `DOC/docs/SPEC.md` | 0.2.3: códigos `E_GIT_*`, `E_GUARD_*`, `E_REPO_*`, `E_LOOM_NO_REMOTE`, `E_POINTER_*`, `E_PROJECT_*`; §5.2 con `W_PUSH_SKIPPED` y `W_PUBLIC_REPO_PRIVATE_LOOM`; §6.8 con las decisiones de §3; §8.2/§8.3 con push explícito y hooks; §8.4 remotos de prueba; §12 entorno/tiempos; M1 cerrado y nota de cierre | Registro pedido por T6 |
| `.agents/plans/PLN0004`, `status.md` | Plan cerrado y estado de M1-B | Cierre |

CI no cambia: el job `build-test` ya ejecuta `go test ./...` en `ubuntu-latest` y `windows-latest`; la prueba de punta a punta no usa shell ni rutas POSIX (HOME temporal, remotos `file://` en `t.TempDir`, `TreeHash`). Se comprobó además `go vet` con `GOOS=linux` y `GOOS=windows`.

Verificación: vet host/Linux/Windows en verde; test completo en verde; `internal/cli` 90.8 %, `internal/ops` 79.6 %, `internal/guard` 76.0 %, `internal/format` 98.3 %, `internal/urlnorm` 95.0 %; build local y cross-build `windows/amd64`, `windows/arm64`, `linux/amd64` y `linux/arm64` con `CGO_ENABLED=0`; `gofmt -l .` vacío. Sin commit ni push del repo de Trama.

## 2026-11-29 — Corrección de prueba (CI Windows, rutas 8.3)

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/gitx/gitx_test.go` | `TestSanitizedEnvDoesNotRedirect` compara el toplevel con `os.SameFile` mediante el helper `sameDir`, y añade que el toplevel **no** sea la carpeta del `GIT_DIR` falso | En el runner de Windows `TEMP` es una ruta corta 8.3 (`RUNNER~1`) y git devuelve la larga: la carpeta es la misma, la comparación de cadenas no |

Se revisaron las demás pruebas: las de `remote get-url` comparan URLs configuradas literales, `project.Locate` parte de la misma ruta absoluta y no hay otras salidas de git con forma de ruta. Sin cambios de producción.

Verificación: vet host/Linux/Windows, test completo, build y `gofmt -l .` en verde. Sin commit ni push del repo de Trama.

## 2026-11-29 — PLN0005 T1 (`internal/linkfs` y spike P-31)

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/linkfs/linkfs.go`, `link_windows.go`, `link_other.go` | `Capabilities`, `LinkDir` (junction con `FSCTL_SET_REPARSE_POINT` en Windows, symlink relativo en Linux), `RemoveLink`, `CopyTree`, `HashTree`, `LinkTarget` | Primitivas de §4 |
| `internal/linkfs/linkfs_test.go` | Junction real y quitado sin tocar el destino, rechazo de archivos/carpetas reales, copia con subcarpetas y LF intacto, hash estable, capacidad | T1 |
| `DOC/docs/spikes/M2-P31.md` | Guía manual para que Adolfo pruebe un junction de skill con la app de escritorio de Claude (pasos, qué observar, cómo revertir) | Spike P-31 |

El junction se crea sin `mklink`, `cmd` ni shell: `CreateFile` + `DeviceIoControl` con `REPARSE_DATA_BUFFER`. `RemoveLink` solo quita enlaces; nunca sigue ni borra el destino. `HashTree` es determinista (rutas relativas ordenadas, sin fechas) y `CopyTree` conserva los bytes (LF incluido).

Verificación: vet host/Windows, test completo, build y gofmt en verde. Sin commit ni push del repo de Trama.

## 2026-11-29 — PLN0005 T2 (`internal/driver`)

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/driver/driver.go` | Drivers declarativos de Claude Code y OpenCode (rutas por modo y pieza, cadena de estrategias, sonda de versión), `RenderInstructions` para `CLAUDE.md` y `opencode.json`, `expose` con globs `**`, escape de espacios y `SelectedSkills` | T2 |
| `internal/driver/driver_test.go`, `internal/driver/testdata/*` | Golden de los cuatro archivos, rutas con espacios, adapters en orden alfabético, selección `*` y lista | T2 |

Claude importa `AGENTS.md`, los adapters y los markdown expuestos con `@` y escapa espacios; los no markdown van a “Exposed files”. OpenCode genera solo `instructions`; los no markdown no se listan (JSON sin secciones), lo que queda como pregunta abierta.

Verificación: vet host/Windows, test completo, build y gofmt en verde. Sin commit ni push del repo de Trama.

## 2026-11-29 — PLN0005 T3 (`internal/materialize` y `guard`)

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/guard/write.go` | `AllowPaths`, `WriteFile`, `RemovePath`/`RemoveTree` (nunca siguen enlaces), `LinkDir`, `CopyTree`, `Tracked`, `ExcludePath` y `WriteExclude` | Toda escritura en un repo de código sigue pasando por `guard` |
| `internal/materialize/materialize.go` | `Manager` con `Plan`/`Apply`/`Undo`; estrategia con respaldo y `W_STRATEGY_FALLBACK`; omisión de rutas versionadas/existentes (`W_TARGET_TRACKED`, `W_TARGET_EXISTS`); edición local (`W_LOCAL_EDIT`); registro en `state.materialized`; bloque de exclusión atómico y `state.excludeBlocks`; modo proyecto sin `guard` y con comprobación de enlaces en los padres | T3 |
| `internal/materialize/materialize_test.go`, `internal/guard/write_test.go` | Alta completa, archivo versionado, archivo existente, copia editada, fallback, bloque creado/actualizado/quitado con líneas del usuario, modo proyecto, `Undo`, allow-list y escape por junction | T3 |
| `internal/failure/failure.go`, `internal/i18n/*` | `E_AGENT_*`, `E_SKILL_MISSING`, `W_TARGET_*`, `W_LOCAL_EDIT`, `W_STRATEGY_FALLBACK` | Contrato estable |

`Apply` es idempotente: una referencia o copia sin edición no se reescribe si el origen no cambió; una copia editada se conserva y no se borra. El bloque de exclusión se reescribe completo entre marcadores, sin tocar el resto del archivo, y se elimina cuando el repo se queda sin materializaciones.

Verificación: vet host/Windows, test completo, build y gofmt en verde. Sin commit ni push del repo de Trama.

## 2026-11-29 — PLN0005 T4 (`agent :add/:remove/:list`)

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/ops/agents.go` | `AddAgent` (driver, declaración en `knowledge.json`, no duplicado, `--mode`, `--repos` solo en repo, clones presentes), `RemoveAgent` y `ListAgents` | T4 |
| `internal/cli/cli.go`, `cli_test.go` | `agent :add/:remove/:list`, avisos de materialización, nota de imports de Claude y modos traducidos | T4 |
| `internal/ops/agents_test.go` | Repo con todos y con lista, modo project, `--repos` en project, no declarado, desconocido, activo, inactivo, clon ausente, skill ausente, baja y listado | T4 |
| `internal/failure/failure.go`, `internal/i18n/*` | `E_AGENT_NOT_DECLARED`, `E_AGENT_UNKNOWN`, `E_AGENT_ACTIVE`, `E_AGENT_NOT_ACTIVE`, `E_SKILL_MISSING` y textos de agente | Contrato estable |

`--repos` en modo project es `E_CLI_INVALID_VALUE` (solo si se escribió explícitamente). Un repo del manifest sin clon es `E_REPO_NOT_FOUND` antes de escribir nada. La nota de aprobación de imports de Claude se imprime al activar `claude`.

Verificación: vet host/Windows, test completo, build y gofmt en verde. Sin commit ni push del repo de Trama.

## 2026-11-29 — PLN0005 T5 (`project :link/:unlink/:status`)

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/ops/projectlink.go` | `LinkProject` (re-materializa agentes activos, idempotente), `UnlinkProject` (deshace todo y conserva `state.agents`) y `StatusProject` (rama y cambios del loom, repos presentes, ok/faltantes/editadas/enlaces rotos por agente) | T5 |
| `internal/ops/projectlink_test.go` | Link dos veces, origen cambiado (skill y adapter), copia editada conservada, unlink con `TreeHash` igual al inicial, status con cada estado y sin agentes | T5 |
| `internal/cli/cli.go`, `cli_test.go` | `project :link/:unlink/:status` con salidas traducidas; flujo add → link → status → unlink → remove | T5 |

`:unlink` elimina las carpetas `.claude`/`.opencode` que quedan vacías (nunca un directorio del usuario con contenido) y deja `state.agents` intacto. La prueba de "acción no implementada" del CLI pasa a `skill :list` porque `project :status` ya existe.

Verificación: vet host/Windows, test completo, build y gofmt en verde. Sin commit ni push del repo de Trama.

## 2026-11-29 — PLN0005 T6 (`project :doctor`, integración y cierre de M2)

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/ops/doctor.go` | `Doctor`: capacidad de enlace, pointers contra el manifest, versiones de agentes con sonda inyectable (`ok`/`newer`/`older`/`unknown`, 10 s, sin shell), archivos de agente inesperados/versionados, migraciones pendientes y nota H-47; los hallazgos no fallan | T6 |
| `internal/ops/doctor_test.go`, `doctor_internal_test.go` | Doctor completo, pointer ausente/ajeno, repo ausente, sin agentes y comparación de versiones | T6 |
| `internal/cli/cli.go`, `cli_test.go` | `project :doctor`, `doctorProbe` inyectable y prueba de la salida | T6 |
| `internal/cli/e2e_test.go` | `TestEndToEndM2` con `runWithPolicy`/`file://`: `new` → `repo :add` ×2 → `agent :add --mode project claude` → `agent :add opencode` → `:status` → `:doctor` (sonda inyectada) → `:unlink` → `:link` → `agent :remove opencode`, con `TreeHash` por repo | T6 |
| `internal/guard/guard.go` | `TreeHash` trata un junction como enlace (usa `linkfs.LinkTarget`) en vez de intentar leerlo | Lo encontró la prueba e2e en Windows |
| `DOC/docs/SPEC.md` | 0.2.4: `E_AGENT_*`, `E_SKILL_MISSING`, los cuatro avisos nuevos, §7.6 con las decisiones de §3, §8.3 punto 8, M2 cerrado y nota de cierre | T6 |
| `.agents/plans/PLN0005`, `status.md` | Plan cerrado y estado de M2 | Cierre |

P-31 sigue pendiente de la prueba manual con la app de escritorio de Claude; la guía está en `DOC/docs/spikes/M2-P31.md` y Claude mantiene `copy` para skills. Preguntas abiertas de M2 registradas en §7 del plan.

Verificación: vet host/Windows en verde; test completo; `internal/cli` 83.4 %, `internal/ops` 81.7 %, `internal/guard` 75.8 %, `internal/materialize` 77.8 %, `internal/linkfs` 70.4 %, `internal/driver` 78.1 %; build local y cross-build `windows/amd64`, `windows/arm64`, `linux/amd64` y `linux/arm64` con `CGO_ENABLED=0`; `gofmt -l .` vacío. Sin commit ni push del repo de Trama.

## 2026-11-29 — Corrección de M2 (poda de carpetas)

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/materialize/materialize.go` | `Apply` registra cada carpeta padre que crea como entrada `Kind: "dir"`, `Strategy: "mkdir"` en `state.materialized`; `Undo` las procesa en orden inverso y solo borra las que siguen vacías, quitándolas del state; se elimina la poda por ancestros | Una carpeta vacía preexistente del usuario no debe borrarse |
| `internal/guard/write.go` | `RemoveEmptyDir` sustituye a `PruneEmptyParents`: solo borra una carpeta real y vacía de la allow-list | Misma regla dentro de un repo |
| `internal/materialize/materialize_test.go`, `internal/ops/agents_test.go`, `internal/guard/write_test.go` | Entradas `mkdir`, repo con `.claude/` vacía preexistente que sobrevive a `agent :add`/`:remove`, carpeta creada que sí se elimina, `RemoveEmptyDir` con carpeta llena | Regresión de la revisión |
| `DOC/docs/SPEC.md` §7.6 | Precisión: solo se podan carpetas creadas y registradas por Trama | La SPEC decía “empty `.claude`/`.opencode` folders are pruned” sin matiz |

`Entries` de `project :link` y el recuento de `:status` ignoran las entradas `mkdir` (son contabilidad, no contenido). Verificación: vet host/Windows, test completo, build y gofmt en verde; `internal/guard` 75.2 %, `internal/materialize` 78.6 %, `internal/ops` 81.7 %, `internal/cli` 83.4 %. Sin commit ni push del repo de Trama.

## 2026-11-29 — M2 · Política de clones ausentes (`--missing`)

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/grammar/grammar.go` | `--missing ask\|fetch\|abort` (**ask**) en `agent :add` y `project :link`; pruebas de parseo y valor inválido | Pedido de Adolfo |
| `internal/ops/missing.go` | `ensureClones`: lista los repos sin clon, `ask`/`fetch`/`abort`, `E_REPO_MISSING_CLONES` y `E_REPO_FETCH_FAILED`; `FetchRepos` acepta `Only`; el fetch ocurre antes de planificar/materializar | Nada se escribe si el clon falta o falla |
| `internal/ops/agents.go`, `projectlink.go` | `agent :add` comprueba antes de tocar el state; `project :link` resuelve todos los agentes, aplica la política y solo después planifica y aplica | Sin materialización parcial |
| `internal/cli/cli.go` | `stdinReader` inyectable, `confirmMissing` (lista + pregunta en stderr, `y/yes/s/si`), `Interactive`/`Confirm` a ops | La lectura no usa `os.Stdin` dentro de ops |
| `internal/ops/missing_test.go`, `internal/cli/cli_test.go` | ask sí, ask no, sin terminal, fetch, abort, fetch con clon que falla, link abort/fetch, CLI con `strings.Reader` | Pruebas pedidas |
| `DOC/docs/SPEC.md` | 0.2.5: `E_REPO_MISSING_CLONES`, `E_REPO_FETCH_FAILED`, `--missing` en §6.1/§6.4 y decisión en §7.6 | Registro |

La pregunta va a stderr y se hace una sola vez; sin terminal, `ask` aborta. `fetch` reutiliza `repo :fetch` solo para los repos que el agente necesita. Si algún clon falla, se informa con `E_REPO_FETCH_FAILED` y no se materializa ningún repo. Esto sustituye al `E_REPO_NOT_FOUND` que se devolvía por un clon ausente (ese código queda para nombres que no están en el manifest).

Verificación: vet host/Windows, test completo, build y gofmt en verde; `internal/cli` 83.4 %, `internal/ops` 82.5 %, `internal/guard` 75.2 %, `internal/materialize` 78.6 %. Sin commit ni push del repo de Trama.

## 2026-11-30 — P-31, H-51 y destinos de proyecto

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `.agents/decisions/ADR0002` | Enmienda 2026-11-30: las skills de Claude Code usan `link` (junction en Windows, symlink en Linux) por defecto con respaldo `copy`; P-31 positivo sin Worktree | Decisión de Adolfo |
| `internal/driver/driver.go`, `driver_test.go` | Claude `Prefer[Skills] = [link, copy]`; prueba de datos actualizada | ADR0002 |
| `internal/materialize/materialize_test.go`, `internal/ops/projectlink_test.go` | Copia editada probada con `DirLink=false`; la edición local se prueba sobre `CLAUDE.md`; `:status` ya no escribe a través de un enlace | Link por defecto |
| `DOC/docs/spikes/M2-P31.md` | Guía reescrita (carpeta fuera de repos, repo `repos\demo` con commit, bloques PowerShell/cmd marcados, `$PWD`, `SKILL.md` con frontmatter, app Code → Local → Open folder… → Worktree off) y resultado 2026-11-30 | P-31 |
| `DOC/docs/SPEC.md` | 0.2.6: §7.4 Claude con link por defecto, §16 P-31 resuelto y H-51, §6.1/§6.8 destinos de proyecto, §5.1 códigos | Registro |
| `internal/ops/destination.go`, `ops.go`, `join.go` | `checkProjectDestination`: desde la carpeta padre existente más cercana, rechaza dentro de un working tree git (`E_PROJECT_INSIDE_REPO`) o de otro proyecto Trama (`E_PROJECT_NESTED`), antes de crear nada | Pedido de Claude/Adolfo |
| `internal/failure/failure.go`, `internal/i18n/*` | `E_PROJECT_INSIDE_REPO`, `E_PROJECT_NESTED` y mensajes | Contrato |
| `internal/ops/destination_test.go`, `internal/cli/cli_test.go` | Dentro de un repo, subdirectorio, proyecto anidado, caso válido fuera de ambos y CLI | Pruebas |
| `.agents/plans/PLN0005`, `status.md` | P-31 cerrado, H-51 registrado y destinos anotados | Cierre |

H-51: en modo Worktree la app crea `<repo>/.claude/worktrees/<nombre>` con solo lo versionado; ninguna materialización de Trama llega a esa sesión. Queda pendiente (posible vía `.worktreeinclude`, sin investigar) y no se implementa nada.

Verificación: vet host/Windows/Linux, test completo, build y gofmt en verde; `internal/cli` 83.4 %, `internal/ops` 82.3 %, `internal/materialize` 80.7 %, `internal/guard` 75.2 %; cross-build `windows/amd64`, `windows/arm64`, `linux/amd64` y `linux/arm64` con `CGO_ENABLED=0`. Sin commit ni push del repo de Trama.

## 2026-11-30 — PLN0006 T1 (`internal/ui` y flags)

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/ui/ui.go`, `color_windows.go`, `color_other.go` | Niveles `ok`/`warn`/`error`/`info`/`detail`, símbolos `[ok]`/`[warn]`/`[error]` sin color, tabla alineada por runa, progreso en stderr y VT en Windows con `syscall` | T1 |
| `internal/cli/cli.go` | `ui.Printer` en todos los handlers; errores y avisos con marcador; `--colorfull`/`--offcolor`, `NO_COLOR` y color por stream solo en terminal | T1 |
| `internal/grammar/grammar.go`, `grammar_test.go` | Flags globales, `E_CLI_FLAG_CONFLICT` (exit 2) y pruebas | T1 |
| `internal/failure/failure.go`, `internal/i18n/*` | Código y textos del conflicto; ayuda con los flags | T1 |
| `internal/cli/cli_test.go` | Errores/avisos esperados con `[error]`/`[warn]`; tabla y conflicto de flags | T1 |

Sin color, los símbolos se reemplazan por sus etiquetas; con terminal y color se usan ✓/⚠/✗. El progreso solo se enciende con color en stderr y no se usa antes de operaciones git interactivas (lo decide cada handler).

Verificación: vet host/Windows, test completo, build y gofmt en verde. Sin commit ni push del repo de Trama.

## 2026-11-30 — PLN0006 T2 (`loom :push`)

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/ops/loom.go` | `PushLoom`: origin e identidad, cambios (`--untracked-files=all`), patrones de secretos, `add -A`, commit con trailer, fetch, `E_LOOM_BEHIND`, push explícito y sin `--force` | T2 |
| `internal/cli/cli.go` | Despacho `loom :push` y `runLoomPush` (cambios, commit, push, al día) | T2 |
| `internal/i18n/*` | Textos de `loom :push` y de los errores `E_LOOM_*` | T2 |
| `internal/ops/loom_test.go`, `internal/cli/cli_test.go` | Remoto bare local: push, `--message`, al día, commits pendientes, remoto adelantado, sin origin, sin identidad, secreto; CLI sin origin | T2 |

`git status --porcelain --untracked-files=all` es necesario para que un secreto dentro de una carpeta sin seguimiento no quede oculto tras `?? carpeta/`. El commit del loom usa el asunto del plan (`chore(loom): update via trama`) y el trailer `Trama-Generated: true`; el push va a `HEAD:refs/heads/<rama>` y usa `-u` cuando no hay upstream.

Verificación: vet host/Windows, test completo, build y gofmt en verde. Sin commit ni push del repo de Trama.

## 2026-11-30 — PLN0006 T3 (`loom :pull`)

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/ops/loompull.go` | `PullLoom`: sucio, fetch, formatos remotos con `git show`, `merge --ff-only`, re-materialización, altas sin clon y bajas | T3 |
| `internal/ops/projectlink.go` | `SkipMissing`, `TolerateMissingRepos` y resolución tolerante de repos | T3 |
| `internal/ops/loompull_test.go` | Fast-forward con skill nueva, al día, sucio, divergido, formato mayor, repo nuevo y repo quitado | T3 |
| `internal/materialize/materialize.go` | `UndoRepo` (entradas de `repos/<repo>`, sin tocar el clon) | T3 |
| `internal/store/store.go` | `DecodeFormatted` para validar bytes remotos sin escribir archivos temporales | T3 |

Un repo quitado del manifest deshace solo sus materializaciones registradas y conserva el clon. Un repo nuevo sin clon se avisa y no se clona. El formato remoto se valida antes del merge, así que `E_FORMAT_NEWER` deja HEAD y el árbol intactos.

Verificación: vet host/Windows, test completo, build y gofmt en verde. Sin commit ni push del repo de Trama.

## 2026-11-30 — PLN0006 T4 (`repo :check`)

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/ops/repocheck.go` | `CheckRepos`: fetch de la URL/rama del manifest a `FETCH_HEAD`, `cat-file`/`show`, estados y `OK` | T4 |
| `internal/cli/cli.go` | Despacho `repo :check`, tabla y exit 1 si algún estado no es `ok`/`no-clone` | T4 |
| `internal/ops/repocheck_test.go`, `internal/cli/cli_test.go` | Cada estado, pointer remoto frente a uno local sucio, `TreeHash`, no-clonado y exit codes | T4 |

La comprobación usa la URL y la rama del manifest (no el `origin` del clon) y deja el pointer local como esté: lee `FETCH_HEAD` sin tocar el árbol de trabajo.

Verificación: vet host/Windows, test completo, build y gofmt en verde. Sin commit ni push del repo de Trama.

## 2026-11-30 — PLN0006 T5 (decoración)

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/cli/cli.go` | Tablas en `repo :list`, `agent :list`, `project :status`, `project :doctor` y `repo :check`; progreso en clone/fetch/push/pull/check | T5 |
| `internal/i18n/*` | Cabeceras de tabla y textos de progreso | T5 |
| `internal/cli/cli_test.go`, `internal/cli/e2e_test.go` | Salida esperada con tablas y color apagado | T5 |

El progreso solo se enciende si stderr es terminal y hay color, y nunca cuando la operación git puede pedir credenciales (stdin interactivo).

Verificación: vet host/Windows, test completo, build y gofmt en verde. Sin commit ni push del repo de Trama.

## 2026-11-30 — PLN0006 T6 (integración y cierre de M3)

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/cli/e2e_test.go` | `TestEndToEndM3`: A crea proyecto, añade repo y publica; B se une, edita `AGENTS.md`, añade skill y publica; A hace pull y ve la skill; `repo :check` en ambos | T6 |
| `../../DOC/docs/SPEC.md` | 0.2.7: `E_CLI_FLAG_CONFLICT`, `E_LOOM_SECRET_SUSPECT`/`_BEHIND`/`_DIRTY`/`_DIVERGED`, `W_NEW_REPOS`/`W_REPO_REMOVED_UPSTREAM`, flags de color, §6.2 y §12 ajustados, plantilla `chore(loom): update via trama`, §15 M3 ✅ y nota de cierre | T6 |
| `.agents/status.md`, plan PLN0006 §5 y §4 | M3 cerrado, registro de T6 y preguntas abiertas (`--json`, `NO_COLOR` vacío, plantilla) | T6 |

La prueba de punta a punta usa `runWithPolicy` con `AllowFile` y solo remotos bare en `t.TempDir()`; no hay red ni `file://` en el binario. Verificación final: vet host/Windows, `go test ./...`, build, gofmt vacío y cross-build `windows/amd64`, `windows/arm64`, `linux/amd64`, `linux/arm64` con `CGO_ENABLED=0`, todo en verde. Sin commit ni push del repo de Trama.

## 2026-11-30 — PLN0007 (M4: migraciones)

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/migrate/migrate.go` | `KindConfig`, `Status Newer`, `SetDefault`/`Default`, `Pending`/`PendingProject`, `EnsureNoPending` | T1, T3, T4 |
| `internal/cli/cli.go` | Bloqueo de comandos de escritura con `E_MIGRATE_PENDING`, avisos en `:status`, findings en `:doctor`, `project :migrate [--dry-run]` | T1, T3 |
| `internal/grammar/grammar.go`, `grammar_test.go` | Modificador booleano (`--dry-run`) con `--flag` y `--flag=true|false` | T3 |
| `internal/ops/migrate.go` | `CreateBackup`/`RestoreBackup` (retención de 5, solo respaldos propios) y `MigrateProject` (P-28, plan en memoria, atomicidad, pointers por `guard`, restauración) | T2, T3 |
| `internal/guard/guard.go` | `WriteMigratedPointer`, `RestorePointer`, `SubjectMigrate`; staged best-effort al restaurar | T2, T3 |
| `internal/config/config.go`, `config_test.go` | Migración en memoria y `config.json.bak` antes de guardar | T4 |
| `internal/format/format.go` | Los `Supported*` pasan a variables para que las pruebas simulen un binario nuevo | T3, T5 |
| `internal/ops/migrate_test.go`, `migratecommand_test.go`, `internal/cli/e2e_test.go` | Respaldo/retención/restauración, migraciones 1→2 y 1→3, hueco, roto, sucio, atrasado, fallo de pointer, dry-run, al día, `TreeHash`, E2E de dos binarios | T2, T3, T5 |
| `../../DOC/docs/SPEC.md` | 0.2.8: §9 completa, `E_MIGRATE_PENDING`/`E_MIGRATE_FAILED`, `--dry-run` en §6.1, §12, §15 M4 ✅ y P-28 resuelto | T6 |

Los registros de producción siguen vacíos (todo en format 1); la maquinaria se prueba con un registro ficticio 1→2→3. El respaldo conserva los cinco más recientes y solo borra carpetas con el patrón de fecha y un `manifest.json` legible. Ante un fallo de escritura o commit, se restaura el respaldo y se devuelve `E_MIGRATE_FAILED` con la ruta.

Decisión de T5: `loom :pull` queda exento de `E_MIGRATE_PENDING` para romper el interbloqueo (pull bloqueado / migrar deja el loom sucio / push falla por `E_LOOM_BEHIND`); sigue validando los formatos remotos antes de tocar el árbol y exige el loom limpio.

Verificación: vet host/Windows, `go test ./...`, build y gofmt en verde. Sin commit ni push del repo de Trama.

## 2026-11-30 — PLN0008 T0 (pruebas más rápidas)

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/gitx/gitx.go`, `gitx_test.go` | `-c gc.auto=0` y `-c maintenance.auto=false` en cada invocación | Evitar mantenimiento de git en los repos de prueba |
| `internal/ops/*_test.go` | `t.Parallel()` salvo las pruebas de migración (mutan el registro global) | Solapar pruebas independientes |
| `internal/ops/fixture_test.go`, `repos_test.go`, `loom_test.go` | `TestMain` con fixtures de bare, bare vacío y proyecto; cada prueba copia | No reconstruir el mismo historial de git |
| `internal/cli/cli_test.go` | `t.Parallel()` en las pruebas sin `Chdir`/`Setenv` ni estado global | Aprovechar los núcleos |

Tiempos locales (Windows, `go test` por paquete): `internal/ops` 219,7 s → 94,0 s; `internal/cli` 54,0 s → 52,8 s; `internal/guard` 40,4 s → 39,8 s. No se quitó ningún caso. La meta de CI (<60 s ops, <30 s cli) no se alcanzó localmente y queda como pregunta abierta.

Verificación: vet host/Windows, test completo, build y gofmt en verde.

## 2026-11-30 — PLN0008 T1–T5 (skills, comandos y subagentes)

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/ops/skills.go`, `skills_test.go` | `AddSkill` (git/path, `--path`, `--ref`, `git archive` sin checkout), `RemoveSkill`, `ListSkills`; copia sin enlaces, scripts avisados, selección y manifest con `commit` | T1, T2 |
| `internal/grammar/grammar.go`, `format/format.go` | Modificadores `--path`/`--ref`, campo `commit` del skill y validación de orígenes path absolutos | T1 |
| `internal/canonical/canonical.go`, `canonical_test.go`, `testdata/` | Frontmatter mínimo (`name`, `description`, mapas `claude`/`opencode`), render por agente y golden; `SkillMeta` tolerante | T3 |
| `internal/materialize/materialize.go`, `materialize_test.go` | Comandos y subagentes en `.claude`/`.opencode`, overrides, `copy` generada con hash, `W_CANONICAL_INVALID`, reglas M2 y `UndoSkill` | T4 |
| `internal/driver/driver.go` | Destinos `commands`/`agents` por driver | T4 |
| `internal/cli/cli.go`, `e2e_test.go` | `skill :add/:list/:remove`, avisos nuevos y E2E de dos miembros | T5 |
| `internal/failure/failure.go`, `internal/i18n/*` | `E_SKILL_INVALID`/`_EXISTS`/`_SOURCE`, avisos de scripts/origen local/enlace omitido/canónico inválido y textos de CLI | T1–T5 |

Seguridad: las skills se copian desde `git archive` o desde una carpeta local; nunca se sigue ni copia un enlace, nunca se ejecuta nada de la skill y los scripts solo se listan con `W_SKILL_SCRIPTS`. El clon temporal vive en `.trama/tmp` y se borra al terminar; el `--ref` se resuelve a un commit y se guarda en el manifest. Los comandos/subagentes inválidos se omiten con `W_CANONICAL_INVALID` y no rompen la materialización.

Verificación: vet host/Windows, `go test ./...`, build y gofmt en verde. Sin commit ni push del repo de Trama.

### Revisión de Claude (2026-11-30)

| Archivo | Qué |
|---|---|
| `internal/ops/skills.go` | `extractTar` rechaza el nombre exacto `..` y cualquier nombre con `:`; `--path` de `--from git` valida con `safeRelative` (sin absolutas, `..` ni `:`) y responde `E_SKILL_SOURCE` |
| `internal/ops/skills_internal_test.go` | Tar con `..`, `../x`, `..\x`, `C:/x`, `a:b` y `a/../../..` rechazado; nombre seguro aceptado |
| `internal/ops/skills_test.go` | `skill :add` con `--path ../outside` y `pack:stream` devuelve `E_SKILL_SOURCE` |

Verificación: vet host/Windows, test completo, build, gofmt y cross-build de 4 plataformas en verde. Sin commit ni push.

## 2026-11-30 — PLN0009 (M6: importar conocimiento)

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/ops/importer.go`, `importer_test.go`, `importercleanup_test.go` | Descubrir → planear → aplicar; copia segura; mapeo v0.0.0; skills al pool; conflictos a `imported/`; limpieza | T0–T4 |
| `internal/guard/guard.go` | `RemoveImported` con lista exacta permitida, `git rm` + commit acotado + push lock | T2 |
| `internal/cli/cli.go`, `e2e_test.go` | `knowledge :import` con `--from`, `--as`, `--clean`, `--dry-run`, `Confirmer`, resumen y avisos; E2E de dos miembros | T1, T4 |
| `internal/grammar/grammar.go` | Modificadores del import y flag booleano `--dry-run` | T1 |
| `internal/format/format.go` | Skills `source: import` con `repo`/`path` | T1 |
| `internal/failure/failure.go`, `internal/i18n/*` | `E_REPO_MISSING`, `E_IMPORT_*`, avisos `W_IMPORT_*` y textos | T1–T4 |
| `DOC/docs/MIGRATING-FROM-V0.md` | Guía de migración v0.0.0 con PowerShell y bash | T5 |
| `DOC/docs/SPEC.md` | 0.2.10: §3.2, §6.6, §8.1/8.2, §10, códigos/avisos, §12 y §15 M6 ✅ | T6 |

Seguridad: la copia solo acepta archivos regulares, omite enlaces, secretos y archivos de más de 1 MiB, y nunca ejecuta nada. La limpieza solo borra archivos versionados, sin cambios y con el hash copiado, con un commit acotado y push bajo candado; sin terminal conserva y avisa. `--dry-run` no escribe. Las pruebas usan `t.TempDir`, remotos bare y `Confirmer` inyectado; nunca leen la terminal.

Tiempos locales finales (Windows, `go test` por paquete): `internal/ops` 126,0 s (107 s antes de M6, por los casos nuevos de import, ya paralelizados), `internal/cli` 80,5 s, `internal/guard` 47,3 s. No se quitó ningún caso.

Verificación: vet host/Windows, `go test ./...`, build, gofmt y cross-build de 4 plataformas en verde. Sin commit ni push.

### Revisión de Claude (2026-11-30)

| Archivo | Qué |
|---|---|
| `internal/ops/importer.go` | `ls-files` y `status` con `--literal-pathspecs` en `trackedUnmodified` |
| `internal/guard/guard.go` | `rm` y `commit` con `--literal-pathspecs`; si el commit falla, `restore --source=HEAD --staged --worktree` de las rutas y se devuelve el error original; si la restauración falla, error con rutas y comando |
| `internal/i18n/*` | `error.git.restore_failed` |
| `internal/ops/importercleanup_test.go` | Prueba `a[1].md`/`a1.md` (solo se borra el confirmado) y hook `pre-commit` (árbol e índice restaurados) |
| `DOC/docs/SPEC.md` | §8.2 documenta el `restore` acotado |

Verificación: vet host/Windows, test completo, build y gofmt en verde. Sin commit ni push.

## 2026-12-01 — PLN0010 (M7: versión 1.0)

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/cli/json.go`, `json_test.go` | `--json` global, envoltorio `schema:1`, `data` por orden, errores/avisos y no interactivo | T0 |
| `internal/cli/help.go`, `help_test.go`, `grammar` | Ayuda por sujeto y acción, `--help` tras sujeto/acción, cobertura en/es | T1 |
| `.github/workflows/release.yml`, `ci.yml` | Release por etiqueta con borrador, `SHA256SUMS`, versión de dev y job de instaladores | T2 |
| `install.ps1`, `install.sh` | Instalación/desinstalación sin admin, SHA-256, `TRAMA_DOWNLOAD_BASE` restringido y PATH de usuario solo en la carpeta por defecto | T3 |
| `README.md`, `docs/en/*` | Documentación de usuario en inglés y pruebas de códigos, acciones y enlaces | T4 |
| `README.es.md`, `docs/es/*` | Documentación equivalente en español | T5 |
| `LICENSE`, `CHANGELOG.md`, `CONTRIBUTING.md`, `SECURITY.md`, `.github/ISSUE_TEMPLATE/*`, `.github/pull_request_template.md` | Comunidad y MIT | T6 |
| `internal/version/version.go` | `Commit` y `Date` por `-ldflags` | T0 |
| `internal/i18n/*`, `internal/grammar/grammar.go` | Textos de ayuda, `--json`, versión completa y conflicto `--help --json` | T0/T1 |
| `DOC/docs/SPEC.md` | 0.3.0: §5, §14, §15 M7 ✅ y §16 licencia resuelta | T6 |

Instaladores probados localmente en Windows con una carpeta temporal: `install.ps1` instaló, verificó `--version`, rechazó un SHA alterado, reinstaló y desinstaló; `install.sh` se probó con bash/WSL y un binario linux en carpeta temporal. No se tocó el PATH de máquina; con `TRAMA_INSTALL_DIR` temporal el PATH de usuario no se modifica. El flujo de release no se ejecutó.

Tiempos locales finales (Windows): `internal/ops` 121,8 s, `internal/cli` 80,0 s, `internal/guard` 45,6 s. Verificación: vet host/Windows, test completo, build, gofmt y cross-build de 4 plataformas en verde. Sin commit, tag ni push.

## 2026-12-01 — Revisión de instaladores (M7)

Autor: OpenCode.

| Archivo | Qué |
|---|---|
| `install.ps1` | Sin `exit`: `Fail` lanza y un `catch` final muestra el mensaje sin cerrar la sesión (con `exit 1` solo si se ejecuta como archivo); TLS 1.2 al inicio; PATH de usuario por registro (`DoNotExpandEnvironmentNames`/`ExpandString`) preservando `%VARIABLES%`; difunde `WM_SETTINGCHANGE` y actualiza `$env:Path` de la sesión; descarga local con `Copy-Item` y HTTPS con `Invoke-WebRequest`; la carpeta solo se borra si es la de por defecto y quedó vacía |
| `install.sh` | `TRAMA_DOWNLOAD_BASE` local se convierte a ruta absoluta; la desinstalación ya no borra la carpeta |
| `README.md`, `README.es.md`, `docs/en/getting-started.md`, `docs/es/getting-started.md` | Desinstalación con `& ([scriptblock]::Create((irm <url>))) -Uninstall` y `sh -s -- --uninstall` |
| `CONTRIBUTING.md` | Antes de etiquetar, cambiar `[1.0.0] - unreleased` por la fecha en `CHANGELOG.md` |

Pruebas: instalación/desinstalación en carpeta temporal, checksum alterado rechazado, PATH de usuario con `%USERPROFILE%\trama-reg-test` intacto y restaurado al terminar (se tocó y restauró el PATH de usuario; no el de máquina), carpeta personalizada conservada, y `install.sh` con `TRAMA_DOWNLOAD_BASE=dist` relativo. Verificación: vet host/Windows, test completo, build y gofmt en verde. Sin commit, tag ni push.

## 2026-11-29 - Cierre de M0 y planes de M1

Autor: Claude.

| Archivo | Qué | Por qué |
|---|---|---|
| `.agents/decisions/P-TRAMA-AGT-DECI-ADR0001 - GO-COMO-LENGUAJE-Y-BINARIO-UNICO.md` | ADR aceptado (incluye C# como alternativa descartada) | Aprobación del usuario con los ajustes del revisor |
| `.agents/decisions/P-TRAMA-AGT-DECI-ADR0002 - MATERIALIZACION-POR-DRIVER.md` | ADR aceptado (`copy` por defecto para skills de Claude Code) | S2b solo probó la CLI; la app de escritorio tiene bugs con enlaces |
| `.agents/decisions/README.md` | Índice con ADR0001 y ADR0002 | Registro |
| `DOC/docs/SPEC.md` | 0.2.1: resultados de M0 en §5, §7.3, §7.4, §14, §15, §16 | Cerrar las marcas `[verify]` |
| `.agents/plans/PLN0002` | Cerrado con nota | Fin de M0 |
| `.agents/plans/PLN0003` | Plan aprobado de M1-A | Siguiente hito |
| `.agents/plans/PLN0004` | Borrador de M1-B | Se detalla al cerrar PLN0003 |
| `.agents/status.md` | Estado al día | Cierre |

