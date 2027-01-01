# Arquitectura

## Paquetes Go

| Ruta | Contenido |
|---|---|
| `cmd/trama/` | `main.go`: llama a `cli.Run(...)` y sale con su código. Nada más |
| `internal/cli/` | Despacho de comandos, ayuda (`help.go`), `--json`, subcomando oculto `__complete` (interceptado antes de `grammar.Parse`) y salida; `mcpadd.go` implementa el texto y los prompts de `mcp :add/:show/:remove` (aviso de fin de pegado, selección de bloque, elección de opción y preguntas de opcionales de `server.json`, confirmación con ruta) y `cli`, `json` y la i18n en/es recogen los datos y avisos nuevos. Un guard central de migraciones pendientes bloquea todo comando de proyecto salvo las excepciones (`doctor`/`status` avisan, `loom :pull`, `loom :push` avisa, `project :join/:migrate`, `help`, `--version`, `config` y autocompletado). Plantillas de shell embebidas en `internal/cli/scripts/`, con pruebas de comportamiento por shell que se omiten si la shell no está instalada. Único paquete que escribe en la salida |
| `internal/complete/` | Motor puro de autocompletado: palabras + lector de estado inyectable → sugerencias y directiva (`:files`, `:dirs`, `:none`); `DiskLoader` solo lee estado local |
| `internal/grammar/` | Tabla de sujetos, acciones y modificadores con `ValueKind` por argumento y modificador; alias de ayuda, `help` como sujeto y sugerencias por similitud |
| `internal/config/` | Configuración global e idioma |
| `internal/i18n/` | Diccionarios `en` y `es`, `T(key, params)` |
| `internal/failure/` | Errores con código estable (`E_<AREA>_<CAUSE>`), clave y parámetros |
| `internal/formatid/` | Paquete hoja con `ID{Familia, Versión}`: JSON numérico histórico o texto `<familia>-<versión>`, `String()`, orden y registro de familias con su predecesora inmediata; registra `cherenkov` tras la familia numérica |
| `internal/formaterr/` | Único lugar que construye los errores de formato (`E_FORMAT_INVALID`, `E_FORMAT_NEWER` y `error.format.family_unknown`) |
| `internal/format/` | Formatos JSON (`loom.json`, `knowledge.json`, pointer, state) y validaciones; los formatos soportados son `formatid.ID` |
| `internal/store/` | Lectura estricta y escritura atómica de JSON |
| `internal/gitx/` | Runner de git sin shell, con entorno saneado y timeouts |
| `internal/guard/` | Escritura acotada en repos, pointer, preflight de punteros migrados, comprobación del puntero remoto (`git fetch` + `git show @{u}`) para `project :migrate`, commits scoped y push lock (`W_PUSH_SKIPPED`/`W_PUSH_FAILED` con el repo en `project :migrate`) |
| `internal/project/` | Localización del project desde un directorio |
| `internal/linkfs/` | Enlaces, copias de árbol y hashes |
| `internal/driver/` | Drivers declarativos de Claude Code y OpenCode |
| `internal/canonical/` | Comandos y subagentes canónicos en Markdown |
| `internal/builtin/` | Comandos embebidos en el binario (`commands/cmd-trama-normalize.md`, `source: builtin`); un archivo del loom con el mismo nombre lo reemplaza |
| `internal/ledger/` | Formato y operaciones del ledger de importaciones (`knowledge/main/context/imported/ledger.json`); `migrate` lo revisa como `KindLedger` y el respaldo lo incluye como `ledger.json` |
| `internal/materialize/` | Plan, aplicación y undo de materializaciones |
| `internal/knowledge/` | Capas que llegan a un destino: `main` más la del repo; unión de skills y `expose` |
| `internal/loompath/` | Único sitio que conoce la disposición de `knowledge/<k>/` en el loom |
| `internal/mcp/` | Formato canónico MCP (`${NOMBRE}` en `env`, `headers` con `Bearer`, `args` y `url`; `oauth` común y `timeout` de OpenCode; `References()`), traducción por agente (Claude y OpenCode V1/V2 con `{env:NOMBRE}` también en `args` y `url`), revisión estructural y de secretos para `loom :push` (nombres sensibles, `args`, cabeceras, `Bearer`, URLs y consultas/fragmentos) y conversión desde `.mcp.json`/`opencode.json` (prefijo `Bearer`, `${env:}`, `${X:-defecto}` sin guardar el defecto, secretos literales, omisión de SSE/WS/`cwd`/`envFile`/`inputs`/`headersHelper`/`${input:}`, `oauth`/`timeout`/`enabled` y avisos `W_IMPORT_MCP_*`); además `mcp :add` (`add.go`: lectura de terminal por líneas sin leer de más, normalización UTF-8/UTF-16/CRLF, selección de bloques Markdown, detección de formas completas/fragmento/única y `server.json` del registro (`serverjson.go`: esquemas aceptados/rechazados, metadatos ignorados, opciones npm/remotas con preguntas, variables `{x}`, opcionales y P26), parser estricto de campos, referencias y defectos por servidor sin guardar valores, rechazo de secretos literales sin imprimirlos, `cmd /c npx|pnpm|yarn`) y enmascarado de `:show` (`mask.go`, `MaskDefinition`/`MaskReason`) |
| `internal/migrate/` | Migraciones de formato por familia y versión (solo al sucesor inmediato; rechaza saltos y duplicados): `-1 → -2 → cherenkov-1` para `loom.json` y MCP, y `-1 → cherenkov-1` para knowledge, pointer, state, ledger y config; el paso a Cherenkov solo cambia el valor de `format` de primer nivel sobre los bytes originales (clave repetida que usa Go, salto final conservado). Detección de pendientes (estado, manifiesto, `knowledge.json` de todas las capas, ledger, punteros, MCP válidos y config); omite MCP dañados, que no son migración pendiente, y `EnsureNoPending` distingue el puntero actual con loom pendiente (`error.migrate.pending_pull`) |
| `internal/ops/` | Casos de uso: project (new/join/link/builtins), repo, loom (pull/push/relocate), agent, skill (add/update/remove/enable/disable/segregate), knowledge (import/imports/settle), MCP, migrate, doctor. El plan MCP avisa `W_MCP_VAR_MISSING` (presencia inyectable en `MCPOptions.EnvPresent`, sin duplicados) y `W_MCP_OPTION_UNSUPPORTED` con OpenCode 1.x activo; `MigrateProject` migra también la config global (`kind: config`, `config.json.bak`, `W_CONFIG_WRITE_FAILED`), avisa `W_MCP_ARGS_REF` por MCP pendiente con `${` inválido en `args` (también en `--dry-run`), comprueba el puntero remoto antes de respaldar y re-materializa; `loom :push` usa la revisión estructural y de secretos de `internal/mcp` (`E_FORMAT_INVALID`/`E_LOOM_SECRET_SUSPECT`, nunca muestra valores); `Doctor` ignora la config dañada. `MaxFileSize` (100 MiB) es el límite único de tamaño compartido por import (`W_IMPORT_TOO_LARGE`) y `loom :push`, que comprueba tamaños con `os.Lstat` antes de `git add -A` (`E_LOOM_FILE_TOO_LARGE`); ambos límites son inyectables en sus opciones para pruebas. `mcpadd.go` implementa `AddMCP` (validación, capa, `E_MCP_EXISTS` sin seguir enlaces, creación exclusiva `O_EXCL` con limpieza, variables agregadas, presencia inyectable, comandos Bash/PowerShell, `W_MCP_VAR_CLAUDE_EMPTY`, `next_command`, opciones/opcionales de `server.json` con callbacks inyectables), `ShowMCP` (por capa, enmascarado, traducciones con `TRAMA_LOOM` resuelto, inválido solo con motivo) y `RemoveMCP` (única capa, archivo regular con `os.Lstat`, confirmación inyectable) |
| `internal/ui/` | Niveles, símbolos, tablas y progreso |
| `internal/urlnorm/` | Normalización de URLs de git |
| `internal/version/` | Versión inyectada con `-ldflags` |
| `internal/installer/` (solo pruebas) | Pruebas de comportamiento de `install.ps1` e `install.sh`: perfiles y HOME temporales, políticas inyectadas, codificaciones, filas de bloqueo sin cambios, pty y extremo a extremo por shell; pruebas de la tabla de releases (idéntica en ambos scripts, última fila contra formatos soportados y `CHANGELOG.md`), resolución de `TRAMA_VERSION`/`TRAMA_FAMILY`/`TRAMA_FORMATS` con `curl` falso local sin red, errores sin cambios, bloque de PATH de Linux (dos ejecuciones, línea manual, ya en `PATH`, carpeta propia, perfil no escribible, `sudo`, Nix, inmutable, shell no soportado, desinstalación y `source`/`which trama`), y resolución, mensajes y comando de PATH de Windows con `TRAMA_TEST_LOAD_ONLY`; sin código de producto |

## Instaladores

`install.ps1` (Windows PowerShell 5.1/7) e `install.sh` (Linux, POSIX `sh`) están en la raíz del repo. Orden: validar y resolver pines (`TRAMA_VERSION`, `TRAMA_FAMILY`, `TRAMA_FORMATS` y la tabla de releases común, antes de preguntar o escribir; `--uninstall` los ignora) → preguntar → evaluar el entorno (antes de descargar) → descargar y verificar SHA-256 → instalar → escribir el perfil. Solo el instalador puede editar el perfil: para el autocompletado, con consentimiento, un bloque marcado entre `# >>> trama completion >>>` y `# <<< trama completion <<<` que llama al binario por ruta absoluta y pide el script en cada inicio; para `PATH` en Linux, si la carpeta no está en `PATH` y es la predeterminada, añade sin preguntar un bloque `# >>> trama path >>>`/`# <<< trama path <<<` (independiente de `TRAMA_COMPLETION`, nunca dos veces ni si una línea activa ya añade `.local/bin`, y no bloquea la instalación: avisa y muestra el comando si no puede; con `TRAMA_INSTALL_DIR` no edita el perfil y muestra el comando; `--uninstall` lo conserva). `config :completion` y el binario no cambian. `TRAMA_COMPLETION=yes|no|ask` controla el modo; sin terminal o con `CI`, `ask` no toca perfiles. Las escrituras conservan bytes ajenos, codificación, fin de línea, permisos y enlaces, con copia y restauración. En Windows, `TRAMA_INSTALL_DIR` fuera del PATH de usuario imprime sin ejecutarlo un comando de PowerShell 5.1 que la añade sin duplicar y con `DoNotExpandEnvironmentNames`/`ExpandString`. Detalle en SPEC §6.7, §14 y ADR0004 [V2].

## Flujo

1. `cli` intercepta `__complete` (solo lectura: `internal/complete` + `DiskLoader`, sin red, git, MCP ni escritura), o si no parsea, carga la configuración y elige el caso de uso.
2. `ops` lee el manifest, knowledge y state, y decide qué materializar.
3. `driver` traduce instrucciones, skills, comandos, subagentes y MCP a la forma de cada agente.
4. `materialize` escribe a través de `guard` en repos, o directamente en la raíz del project, registrando targets y hashes en state.
5. `guard` y `gitx` son los únicos que escriben en repos y ejecutan git.

## Reglas

- `internal/*` no imprime ni llama a `os.Exit`; devuelve valores o `*failure.Error`. `cli` traduce y fija el código de salida.
- Ningún paquete de `internal/` importa `internal/cli`.
- Todo lo que Trama escribe en un repo pasa por `guard`; nunca se sobrescribe un archivo versionado o ajeno.
- Los archivos generados se registran en `state.json` con hash y se excluyen con `.git/info/exclude`.
- Los valores de variables de entorno nunca se leen para salida, logs o archivos; solo se comprueba su presencia.
- La especificación y las decisiones viven en `../../loom/documents/spec/SPEC.md` y `../../loom/knowledge/main/context/decisions/`.
