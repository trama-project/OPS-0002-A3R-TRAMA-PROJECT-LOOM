# PLN0003 — M1-A: gramática, formatos, migraciones y configuración

> **Estado:** cerrado (2026-11-29). Autor: Claude (diseño). Ejecuta: OpenCode (T3 Code), por tandas; revisa Claude.
> Base: `documents/spec/SPEC.md` 0.2.1 (§4, §5, §6.7, §9, §11) y ADR0001.
> Cada tanda cierra con `go vet ./...`, `go test ./...`, `go build ./...` y `gofmt -l .` vacío, registro (changelog del mes y `status.md`) y parada. Si algo contradice la SPEC, se detiene y se consulta. El agente no hace commit ni push.
> M1 se divide en dos planes: **PLN0003 (este, sin git ni red)** y PLN0004 (operaciones con git, protección de repos, `project`, `repo`).

## 1. Objetivo y alcance

| Incluye | No incluye |
|---|---|
| Gramática completa de §5 y tabla de comandos de §6 | Clonar, comitear, hacer push (PLN0004) |
| Formatos `loom.json`, `knowledge.json`, pointer y `state.json` con `format` | Materialización de agentes (M2) |
| Escritura atómica y validación estricta | `loom :pull/:push` (M3) |
| Normalización y validación de URLs (§4.5, §12) | Migraciones reales (M4) |
| Motor de migraciones vacío y rechazo de formato más nuevo (§9) | |
| Localizar el project hacia arriba desde el cwd | |
| Configuración global y el primer comando real: `config :lang` | |

## 2. Lugar en la arquitectura

`internal/` sigue siendo puro: no imprime, no llama a `os.Exit` y no lee el entorno (se inyecta). `internal/cli` despacha con la tabla de comandos y es el único que escribe.

## 3. Estructura

| Ruta | Pieza |
|---|---|
| `internal/grammar/` | `Parse(args) (Invocation, error)`; tipos `Invocation`, `Action`; tabla `Commands` (sujeto → acción → modificadores, valores, default, argumento) |
| `internal/urlnorm/` | `Normalize(raw) (string, error)`, `Validate(raw, policy)`; `Policy` con `AllowFile bool` (solo pruebas) |
| `internal/format/` | Tipos `Manifest`, `Knowledge`, `Pointer`, `State`; constantes `Supported…Format`; `Validate()` por tipo |
| `internal/store/` | `ReadJSON(path, v)` estricto y `WriteJSON(path, v)` atómico (temporal + rename, LF, indentación 2, salto final) |
| `internal/migrate/` | `Migration{From int; Apply func([]byte) ([]byte, error)}`, registro por tipo de archivo, `Run(kind, data)`, `Check(kind, found)` |
| `internal/project/` | `Locate(cwd string) (root string, error)` |
| `internal/config/` | `Dir(goos string, env func(string) string)`, `Load`, `Save`; archivo `config.json` `{ "format": 1, "lang": "es" }` |
| `internal/cli/` | Despacho con `grammar`; `config :lang` |

## 4. Decisiones (cerradas)

| Tema | Decisión |
|---|---|
| Flags globales | Solo antes del sujeto: `--help`, `--version`, `--lang`. Después del sujeto, un `--x` es modificador de la acción. |
| Acción | Token que empieza por `:`. Un sujeto sin acción → `E_CLI_MISSING_ACTION`. |
| Varias acciones | Se **parsean** (el formato las admite, D-37) pero la v1 las rechaza con `E_CLI_MULTIPLE_ACTIONS` (salida 2). |
| Orden | `:<acción>`, luego modificadores (`--mod valor` o `--mod=valor`), luego **un** argumento. Un modificador después del argumento → `E_CLI_ARG_POSITION`. Más de un argumento → `E_CLI_TOO_MANY_ARGS`. |
| Argumento literal | `--` hace que el token siguiente sea el argumento aunque empiece por `:` o `-`. |
| Modificadores | Cada uno tiene valor por defecto o es obligatorio; los enumerados validan su valor (`E_CLI_INVALID_VALUE`); desconocido → `E_CLI_UNKNOWN_FLAG`; vacío → `E_CLI_MISSING_VALUE`; repetido → `E_CLI_DUPLICATE_FLAG`. |
| Argumento | Cada acción declara `none`, `optional` o `required`; falta → `E_CLI_MISSING_ARG`; sobra → `E_CLI_TOO_MANY_ARGS`. |
| Comandos no implementados | Están en la tabla (todo §6) pero responden `E_CLI_NOT_IMPLEMENTED` (salida 1) hasta su plan. |
| JSON | Decodificación estricta (`DisallowUnknownFields`); claves en el orden de los structs; LF; indentación de 2 espacios; salto de línea final. |
| Escritura | Atómica: archivo temporal en la misma carpeta, `Sync`, `Rename`. Nunca deja un archivo a medias. |
| Formato más nuevo | `format` mayor que el soportado → `E_FORMAT_NEWER` con `{file}`, `{found}`, `{supported}`; no se toca nada. |
| Rutas en formatos | El manifest no admite rutas absolutas ni `..` (`E_FORMAT_INVALID`). |
| URLs | Solo `https://`, `ssh://` y `git@host:ruta`. Se rechazan `http://`, `file://` (salvo `Policy.AllowFile`, solo en pruebas), `ext::` y cualquier otro. Normalización: host en minúsculas, sin usuario en https, sin `.git` final, sin `/` final; `git@host:a/b` y `ssh://git@host/a/b` → `host/a/b`. |
| Config global | `%APPDATA%\trama\config.json` en Windows; `${XDG_CONFIG_HOME:-~/.config}/trama/config.json` en Linux. Idioma: `--lang` → `TRAMA_LANG` → config → `en`. |
| Project | `Locate` sube desde el cwd buscando `.trama/state.json`; gana el más cercano. No encontrado → `E_PROJECT_NOT_FOUND`. |

## 5. Contratos

```go
// grammar
type Invocation struct {
    Global  Globals    // Help, Version bool; Lang string
    Subject string
    Actions []Action   // v1: len == 1 after validation
}
type Action struct {
    Name      string            // without ":"
    Modifiers map[string]string // explicit values only
    Arg       *string
}
func Parse(args []string) (Invocation, error) // *failure.Error on usage errors
func (a Action) Mod(name string) string        // explicit value or the default from the table
```

Tabla de comandos (datos, en `grammar`), exactamente la de SPEC §6:
- `project`: `:new` (arg requerido; `--loom-remote` libre, sin default), `:join` (arg requerido; `--from loom|repo` default `loom`; `--dir` libre, default cwd), `:link`, `:unlink`, `:status`, `:doctor`, `:migrate` (sin arg).
- `loom`: `:pull` (sin arg), `:push` (sin arg; `--message` libre).
- `repo`: `:add` (arg requerido; `--name` libre), `:fetch`, `:list`, `:check` (sin arg), `:remove` (arg requerido).
- `agent`: `:add` (arg requerido; `--mode repo|project`, default del driver → en M1 `repo`; `--repos` libre, default `all`), `:remove` (arg requerido), `:list`.
- `skill`: `:add` (arg requerido; `--from git|path` default `git`), `:list`, `:remove` (arg requerido).
- `knowledge`: `:import` (arg requerido; `--from repo|path` default `repo`).
- `config`: `:lang` (arg opcional).

`config :lang` sin argumento imprime el idioma efectivo y su origen (`flag`, `env`, `config`, `default`); con argumento valida (`en|es`, si no `E_CONFIG_INVALID_LANG`) y lo guarda. Funciona fuera de un project.

## 6. Tandas

### T1 — Gramática y tabla de comandos
- `internal/grammar` con `Parse`, `Commands` y las reglas de §4; `internal/cli` pasa a despachar con `grammar` (todo comando conocido → `E_CLI_NOT_IMPLEMENTED`, salvo los de M0).
- Nuevos códigos en `failure` con sus claves en `en`/`es` (paridad).
- Pruebas table-driven: cada regla de §4 (acción, varias acciones, orden, `--`, `--mod=v`, vacío, duplicado, enumerado inválido, arg faltante o sobrante, default con `Mod`), y un recorrido de toda la tabla que verifique que cada acción de SPEC §6 existe.

### T2 — URLs
- `internal/urlnorm` con `Normalize` y `Validate(raw, Policy)`.
- Pruebas: equivalencias de §4.5, rechazo de `http`, `file` (y aceptación con `AllowFile`), `ext::`, URLs vacías o con espacios, usuario y contraseña embebidos en https (se rechazan: nunca credenciales en una URL).

### T3 — Formatos y almacenamiento
- `internal/format` (structs de SPEC §4.1–§4.4 con `json` tags y `Validate`) e `internal/store`.
- Pruebas: ida y vuelta de cada formato con `t.TempDir()`; campo desconocido → error; `format` ausente o 0 → error; rutas absolutas o con `..` en el manifest → error; repo duplicado (por URL normalizada o por nombre) → error; `skills` acepta `["*"]` o lista; escritura atómica (si el rename falla, el original queda intacto).

### T4 — Migraciones y localización del project
- `internal/migrate` (registro vacío por tipo, `Run`, `Check`) e `internal/project.Locate`.
- Pruebas: `Check` con formato igual (ok), menor (necesita migrar), mayor (`E_FORMAT_NEWER`); `Run` con una migración de prueba registrada solo en el test (orden, idempotencia); `Locate` en el cwd, en un ancestro, el más cercano gana, no encontrado.

### T5 — Configuración global y `config :lang`
- `internal/config`; `ResolveLang` pasa a considerar la config; `config :lang` real.
- Pruebas con directorio de config inyectado (`t.TempDir()`): mostrar con cada origen, guardar `es`, valor inválido, la config se crea si no existe, y una prueba de integración con el binario.

### T6 — Cierre
- Auditoría de textos fuera de `internal/i18n`; lista de diferencias con la SPEC (sin editarla); propuesta (sin crearlo) de ADR0003 "Gramática de la CLI" si alguna regla de §4 resultó no obvia.
- Registro final y nota de cierre.

## 7. Registro

| Fecha | Tanda | Resultado |
|---|---|---|
| 2026-11-29 | T1 | Gramática y tabla de comandos: 22 acciones de SPEC §6, reglas de §4 y despacho a `E_CLI_NOT_IMPLEMENTED`; vet/test/build/gofmt en verde. |
| 2026-11-29 | T1 (corrección) | Argumento vacío → `E_CLI_MISSING_ARG`; valor separado que empieza por `--` o `:` → `E_CLI_MISSING_VALUE`; `--lang` ante sujeto conocido → `E_CLI_MISSING_VALUE`; forma `--mod=valor` documentada. |
| 2026-11-29 | T2 | `internal/urlnorm` (`Normalize`, `Validate`, `Policy`); https/ssh/scp comparables; `E_URL_INVALID`/`E_URL_SCHEME`; pruebas table-driven. |
| 2026-11-29 | T2 (corrección) | Rechazo de segmentos `.`, `..` y vacíos; controles en host/ruta; ruta obligatoria en https/ssh; puertos 443/22 por defecto fuera; ruta con mayúsculas documentada. |
| 2026-11-29 | T3 | `internal/format` e `internal/store`: formatos §4, validación, JSON estricto y escritura atómica; pruebas con `t.TempDir`. |
| 2026-11-29 | T3 (corrección) | `ReadFormatted` detecta `format` mayor antes del decode estricto; `E_STORE_NOT_FOUND`; `isSafeSegment` rechaza nombres reservados de Windows y caracteres prohibidos. |
| 2026-11-29 | T4 | `internal/migrate` (registro, `Check`, `Run`, `RunFile` atómico) e `internal/project.Locate`; pruebas con `t.TempDir`. |
| 2026-11-29 | T4 (corrección) | `Run` exige que cada migración suba el `format` exactamente a N+1; si no, `E_MIGRATE_BROKEN`. |
| 2026-11-29 | T5 | `internal/config`, orden `--lang` → `TRAMA_LANG` → config → `en` con origen y `config :lang`; pruebas y binario. |
| 2026-11-29 | T5 (corrección) | La config ilegible se ignora con una advertencia; `--help`/`--version` no fallan; la escritura rechaza `E_FORMAT_NEWER` o `E_CONFIG_UNREADABLE`; texto de `E_FORMAT_INVALID` ajustado. |
| 2026-11-29 | T6 | Cierre de PLN0003: verificación completa, cross-build de 4 plataformas, SPEC 0.2.2, cobertura de §4 y nota de cierre. |

> **Cierre de PLN0003 (2026-11-29).** M1-A cerrado: gramática, formatos, almacenamiento, migraciones, `Locate` y configuración. Siguiente: PLN0004 (M1-B: git, protección de repos, `project`, `repo`), pendiente de cerrar decisiones, y después M2–M7.
>
> **Cobertura de §4.** Todas las decisiones tienen prueba salvo dos que no son observables o no aplican: (a) "cada modificador tiene default o es obligatorio": §6 no tiene modificadores obligatorios, así que esa rama no aplica en M1; (b) `Sync` no es observable en una prueba de caja negra. La atomicidad, el original intacto y la ausencia de temporales sí están probados.
