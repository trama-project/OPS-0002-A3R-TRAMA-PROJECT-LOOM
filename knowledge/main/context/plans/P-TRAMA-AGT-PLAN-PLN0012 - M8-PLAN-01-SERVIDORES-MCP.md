# PLN0012 — M8: servidores MCP (versión 1.1)

> **Estado:** aprobado (2026-12-01), **bloqueado hasta registrar el spike** `documents/docs/spikes/M8-MCP.md` (SPEC §17.10). Autor: Claude (diseño). Ejecuta: OpenCode (T3 Code), todas las tandas seguidas; revisa Claude al final.
> Base: SPEC 0.4.0 §17 (en `loom/documents/docs/SPEC.md`), `FORMULACION-MCP.md` (M-D01…M-D13) y PLN0011 cerrado.
> Repo de trabajo: `D:\USER\ADOLFO\Projects\TRAMA-PROJECT\repos\OPS-0001-A3R-TRAMA-PROJECT-COR`. Registro en `loom/knowledge/main/context/`.
> Reglas de siempre: sin commit, tag ni push (repo y loom); pruebas en `t.TempDir()` sin red y sin lanzar ningún servidor MCP; nada que habilite `file://` en el binario; Trama nunca ejecuta un comando MCP ni lee el valor de una variable salvo para comprobar su presencia. Cada tanda cierra con `go vet ./...` (también `GOOS=windows`), `go test ./...`, `go build ./...`, `gofmt -l .` vacío y registro.

## 1. Alcance

| Incluye | No incluye |
|---|---|
| Formato canónico `knowledge/main/mcp/<nombre>.json` y validación | MCP personales y configuración de usuario de los agentes |
| Traducción a `.mcp.json` (Claude) y a `opencode.json` (OpenCode V1/V2) | Drivers nuevos |
| Confianza para servidores locales, `mcp :list/:disable/:enable` | OAuth gestionado por Trama (lo hace cada agente) |
| Importación de `.mcp.json`/`opencode.json` con conversión de secretos | Valores por defecto en referencias |
| `loom :push` y `project :doctor` ampliados | |

## 2. Decisiones

Las de la SPEC §17, sin repetirlas aquí. Ajustes según el spike (se completan antes de arrancar):

| Tema | Resultado del spike → decisión |
|---|---|
| `cmd /c` en OpenCode (Windows) | _pendiente_ |
| Formato `mcp` de OpenCode instalado | _pendiente_ (V2 por defecto si la versión es desconocida) |
| Expansión de variables en la app de escritorio | _pendiente_ (si no expande: documentar en troubleshooting y avisar en `project :doctor`) |

## 3. Tandas

- **T0 — Formato canónico.** `internal/mcp` (o dentro de `canonical`): parseo estricto con `format`, `type` local/remote, referencias `${NAME}` válidas, rechazo de literales en `env`/`headers`/credenciales de URL, de `${NAME:-x}` y de `repos` desconocidos (`W_MCP_INVALID`, `W_MCP_UNKNOWN_REPO`). Pruebas por cada regla.
- **T1 — Traducción por driver.** Claude: `.mcp.json` (local con `command`+`args`, remoto `type: http`), envoltorio `cmd /c` en Windows para comandos que resuelven a `.cmd`/`.bat` (resolución por `PATHEXT` sin ejecutar nada; inyectable en pruebas). OpenCode: sección `mcp` del `opencode.json` generado, `{env:NAME}`, `command` como arreglo, layout V1/V2 por versión detectada (V2 si desconocida) y `cmd /c` solo si el spike lo exige. Modo repo y modo proyecto. Reglas de §7.6 y §8 (estado con hash, exclude, `W_TARGET_TRACKED` si el repo versiona `.mcp.json`, `W_LOCAL_EDIT`). Golden en `testdata/` por agente, SO y layout.
- **T2 — Selección y confianza.** Filtro por `repos`, opt-out personal y confianza por hash de `type+command+args` en `.trama/state.json` (campo nuevo opcional, sin cambiar `format`; si hace falta subirlo, migración registrada). Pregunta con `Confirmer` inyectable; sin terminal o con `--json` → `W_MCP_UNTRUSTED`. Órdenes `mcp :list`, `mcp :disable`, `mcp :enable` (`E_MCP_UNKNOWN`), gramática, ayuda en/es y `--json`.
- **T3 — Importación.** `knowledge :import --from repo` y `--from path` reconocen `.mcp.json` y la sección `mcp` de `opencode.json` (V1 y V2): un archivo canónico por servidor, conversión de **todo** literal de `env`/`headers`/URL a `${<SERVIDOR>_<CLAVE>}`, `{env:X}` → `${X}`, lista de variables creadas sin valores, conflicto si el nombre ya existe (`imported/`). Prueba con un fixture igual al `.mcp.json` real de Adolfo (valores falsos).
- **T4 — Seguridad y diagnóstico.** `loom :push` rechaza literales en definiciones MCP (`E_LOOM_SECRET_SUSPECT`). `project :doctor`: presencia de cada variable (`os.LookupEnv`, nunca imprime el valor), ejecutable en `PATH`, recordatorio de reabrir agentes en Windows. `repo :remove` avisa si un MCP nombra el repo. Prueba que ningún valor de variable aparece en stdout, stderr, `--json` ni archivos.
- **T5 — Integración y documentación.** E2E vía `cli.Run`: MCP local y remoto en el loom, `agent :add` de ambos, confianza aceptada/rechazada, opt-out, segundo miembro con `project :join` que debe confiar por su cuenta, importación de un `.mcp.json`. Docs en/es: `mcp.md` nuevo, `commands.md`, `errors.md`, `json.md`, `troubleshooting.md` (variables en Windows, `cmd /c`, Worktree).
- **T6 — Cierre.** SPEC §17 con lo que haya cambiado y §15 M8 ✅, `CHANGELOG.md` `[1.1.0] - unreleased`, `status.md`, tiempos de prueba y los pasos de publicación de 1.1.0 (sin ejecutarlos). Además, la guía explícita para validar M8 con las 3 bases de Posgrados (M-D12).

## 4. Preguntas abiertas
- Ninguna al aprobar, salvo los resultados del spike (§2).

## 6. Registro

| Fecha | Tanda | Resultado |
|---|---|---|
| 2026-12-01 | — | Plan aprobado; espera el spike. |
