# Arquitectura

## Paquetes Go

| Ruta | Contenido |
|---|---|
| `cmd/trama/` | `main.go`: llama a `cli.Run(...)` y sale con su código. Nada más |
| `internal/cli/` | Despacho de comandos, ayuda (`help.go`), `--json`, subcomando oculto `__complete` (interceptado antes de `grammar.Parse`) y salida. Plantillas de shell embebidas en `internal/cli/scripts/`, con pruebas de comportamiento por shell que se omiten si la shell no está instalada. Único paquete que escribe en la salida |
| `internal/complete/` | Motor puro de autocompletado: palabras + lector de estado inyectable → sugerencias y directiva (`:files`, `:dirs`, `:none`); `DiskLoader` solo lee estado local |
| `internal/grammar/` | Tabla de sujetos, acciones y modificadores con `ValueKind` por argumento y modificador; alias de ayuda, `help` como sujeto y sugerencias por similitud |
| `internal/config/` | Configuración global e idioma |
| `internal/i18n/` | Diccionarios `en` y `es`, `T(key, params)` |
| `internal/failure/` | Errores con código estable (`E_<AREA>_<CAUSE>`), clave y parámetros |
| `internal/format/` | Formatos JSON (`loom.json`, `knowledge.json`, pointer, state) y validaciones |
| `internal/store/` | Lectura estricta y escritura atómica de JSON |
| `internal/gitx/` | Runner de git sin shell, con entorno saneado y timeouts |
| `internal/guard/` | Escritura acotada en repos, pointer, commits scoped y push lock |
| `internal/project/` | Localización del project desde un directorio |
| `internal/linkfs/` | Enlaces, copias de árbol y hashes |
| `internal/driver/` | Drivers declarativos de Claude Code y OpenCode |
| `internal/canonical/` | Comandos y subagentes canónicos en Markdown |
| `internal/builtin/` | Comandos embebidos en el binario (`commands/cmd-trama-normalize.md`, `source: builtin`); un archivo del loom con el mismo nombre lo reemplaza |
| `internal/ledger/` | Formato y operaciones del ledger de importaciones (`knowledge/main/context/imported/ledger.json`) |
| `internal/materialize/` | Plan, aplicación y undo de materializaciones |
| `internal/knowledge/` | Capas que llegan a un destino: `main` más la del repo; unión de skills y `expose` |
| `internal/loompath/` | Único sitio que conoce la disposición de `knowledge/<k>/` en el loom |
| `internal/mcp/` | Formato canónico MCP, traducción y conversión desde `.mcp.json`/`opencode.json` |
| `internal/migrate/` | Migraciones de formato y backups |
| `internal/ops/` | Casos de uso: project (new/join/link/builtins), repo, loom (pull/push/relocate), agent, skill (add/update/remove/enable/disable/segregate), knowledge (import/imports/settle), MCP, migrate, doctor. `MaxFileSize` (100 MiB) es el límite único de tamaño compartido por import (`W_IMPORT_TOO_LARGE`) y `loom :push`, que comprueba tamaños con `os.Lstat` antes de `git add -A` (`E_LOOM_FILE_TOO_LARGE`); ambos límites son inyectables en sus opciones para pruebas |
| `internal/ui/` | Niveles, símbolos, tablas y progreso |
| `internal/urlnorm/` | Normalización de URLs de git |
| `internal/version/` | Versión inyectada con `-ldflags` |
| `internal/installer/` (solo pruebas) | Pruebas de comportamiento de `install.ps1` e `install.sh`: perfiles y HOME temporales, políticas inyectadas, codificaciones, filas de bloqueo sin cambios, pty y extremo a extremo por shell; sin código de producto |

## Instaladores

`install.ps1` (Windows PowerShell 5.1/7) e `install.sh` (Linux, POSIX `sh`) están en la raíz del repo. Orden: validar parámetros → preguntar → evaluar el entorno (antes de descargar) → descargar y verificar SHA-256 → instalar → escribir el perfil. Solo el instalador puede editar el perfil, y solo con consentimiento, un bloque marcado entre `# >>> trama completion >>>` y `# <<< trama completion <<<` que llama al binario por ruta absoluta y pide el script en cada inicio; `config :completion` y el binario no cambian. `TRAMA_COMPLETION=yes|no|ask` controla el modo; sin terminal o con `CI`, `ask` no toca perfiles. Las escrituras conservan bytes ajenos, codificación, fin de línea, permisos y enlaces, con copia y restauración. Detalle en SPEC §6.7, §14 y ADR0004 [V2].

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
