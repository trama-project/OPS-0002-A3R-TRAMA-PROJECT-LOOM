# PLN0012 — M8: servidores MCP (versión 1.1)

> **Estado:** aprobado (2026-12-01), spike hecho el 2026-12-01 (resultados en `FORMULACION-MCP.md` y SPEC 0.4.1). Autor: Claude (diseño). Ejecuta: OpenCode (T3 Code), todas las tandas seguidas; revisa Claude al final.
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
| `cmd /c` en OpenCode (Windows) | No hace falta (OpenCode 2.4.3 lanzó `npx` directo): el driver de OpenCode **nunca** envuelve. |
| Formato `mcp` de OpenCode | V2 (`mcp.servers.<nombre>`) para 2.x y versión desconocida; V1 solo si se detecta 1.x. |
| `cmd /c` en Claude | Claude 2.1.268 conectó con y sin envoltorio; se mantiene el envoltorio en Windows (SPEC §17.3). |
| Expansión de variables | Funciona en `env` en CLI, app de escritorio y OpenCode. `headers` remotos sin verificar: documentarlo en troubleshooting. |
| Seguridad (M-H17) | La pregunta de confianza dice que el comando podrá leer **todas** las variables de entorno y que su salida llega al proveedor del modelo; `docs/security.md` y `mcp.md` lo explican. |

## 3. Tandas

- **T0 — Formato canónico.** `internal/mcp` (o dentro de `canonical`): parseo estricto con `format`, `type` local/remote, referencias `${NAME}` válidas, rechazo de literales en `env`/`headers`/credenciales de URL, de `${NAME:-x}` y de `repos` desconocidos (`W_MCP_INVALID`, `W_MCP_UNKNOWN_REPO`). Pruebas por cada regla.
- **T1 — Traducción por driver.** Claude: `.mcp.json` (local con `command`+`args`, remoto `type: http`), envoltorio `cmd /c` en Windows para comandos que resuelven a `.cmd`/`.bat` (resolución por `PATHEXT` sin ejecutar nada; inyectable en pruebas). OpenCode: sección `mcp` del `opencode.json` generado, `{env:NAME}`, `command` como arreglo, layout V1/V2 por versión detectada (V2 si desconocida) y `cmd /c` solo si el spike lo exige. Modo repo y modo proyecto. Reglas de §7.6 y §8 (estado con hash, exclude, `W_TARGET_TRACKED` si el repo versiona `.mcp.json`, `W_LOCAL_EDIT`). Golden en `testdata/` por agente, SO y layout.
- **T2 — Selección y confianza.** Filtro por `repos`, opt-out personal y confianza por hash de `type+command+args` en `.trama/state.json` (campo nuevo opcional, sin cambiar `format`; si hace falta subirlo, migración registrada). Pregunta con `Confirmer` inyectable; sin terminal o con `--json` → `W_MCP_UNTRUSTED`. Órdenes `mcp :list`, `mcp :disable`, `mcp :enable` (`E_MCP_UNKNOWN`), gramática, ayuda en/es y `--json`.
- **T3 — Importación.** `knowledge :import --from repo` y `--from path` reconocen `.mcp.json` y la sección `mcp` de `opencode.json` (V1 y V2): un archivo canónico por servidor, conversión de **todo** literal de `env`/`headers`/URL a `${<SERVIDOR>_<CLAVE>}`, `{env:X}` → `${X}`, lista de variables creadas sin valores, conflicto si el nombre ya existe (`imported/`). Prueba con un fixture igual al `.mcp.json` real de Adolfo (valores falsos).
- **T4 — Seguridad y diagnóstico.** `loom :push` rechaza literales en definiciones MCP (`E_LOOM_SECRET_SUSPECT`). `project :doctor`: presencia de cada variable (`os.LookupEnv`, nunca imprime el valor), ejecutable en `PATH`, recordatorio de reabrir agentes en Windows. `repo :remove` avisa si un MCP nombra el repo. Prueba que ningún valor de variable aparece en stdout, stderr, `--json` ni archivos.
- **T5 — Integración y documentación.** E2E vía `cli.Run`: MCP local y remoto en el loom, `agent :add` de ambos, confianza aceptada/rechazada, opt-out, segundo miembro con `project :join` que debe confiar por su cuenta, importación de un `.mcp.json`. Docs en/es: `mcp.md` nuevo, `commands.md`, `errors.md`, `json.md`, `troubleshooting.md` (variables en Windows, `cmd /c`, Worktree).
- **T5b — Salida de `loom :push` (pendiente de 1.0.2).** Capturar la salida de git (no imprimir `create mode …`) y mostrar la lista de cambios **antes** de confirmar y subir, no después; con `--json` va en `data`. Prueba de salida.
- **T6 — Cierre.** SPEC §17 con lo que haya cambiado y §15 M8 ✅, `CHANGELOG.md` `[1.1.0] - unreleased`, `status.md`, tiempos de prueba y los pasos de publicación de 1.1.0 (sin ejecutarlos). Además, la guía explícita para validar M8 con las 3 bases de Posgrados (M-D12).

## 4. Preguntas abiertas
- Ninguna al aprobar, salvo los resultados del spike (§2).
- **Detección de versión de OpenCode:** el CLI ejecuta `opencode --version` (sonda inyectable; en pruebas se sustituye por 0) y usa V1 solo si detecta un 1.x; si falla o es desconocida usa V2, que es la opción segura para 2.x (spike 2.4.3). Se probó V1 y V2 con golden.
- **Códigos añadidos:** la SPEC §17.9 no tenía código para el ejecutable ausente ni para el aviso de `repo :remove`; se añadieron `W_MCP_EXE_MISSING` y `W_MCP_REPO_REFERENCED` y se documentaron en `errors.md` y en la SPEC 0.4.2.
- **`format` más nuevo en un MCP:** se trata como `W_MCP_INVALID` (se omite) para cumplir «una definición inválida nunca falla el comando»; no se propaga `E_FORMAT_NEWER`.
- **`headers` remotos:** cada valor debe ser **una** referencia `${NAME}`; un prefijo como `Bearer ` se pone en el valor de la variable, no en el archivo, para no guardar un literal en el loom (M-D09/H-14).
- **Importación con conflicto:** el archivo canónico existente no se sobrescribe; el importado se escribe en `knowledge/main/context/imported/<origen>/mcp/<nombre>.json` y se reporta como conflicto.
- **`loom :push` (T5b):** la lista de cambios se muestra con un callback antes de comitear y subir; el commit usa `-q` para no imprimir `create mode`. No se añadió una pregunta nueva de confirmación.
- **`opencode.jsonc`:** no se importa (JSONC con comentarios no se puede validar sin riesgo de literales); el archivo se omite y se documenta en `mcp.md`. `.mcp.json` sí se convierte y se añade a la limpieza opcional.
- **Revisión de seguridad de overrides:** `claude:` solo admite `timeout`; `opencode:` solo `timeout`, `enabled` y `oauth`; `oauth` es `false`, `{}` o un objeto con valores de texto `${NAME}` salvo `scope` literal. Cualquier otra clave o valor (incluidos `command`, `args`, `env`, `environment`, `url`, `headers`, `type`) deja la definición inválida con `W_MCP_INVALID`. `TrustHash` incluye los overrides normalizados y `HasLiteralSecret` revisa `oauth`, para que `loom :push` rechace literales. Se actualizaron SPEC §17.2/§17.6 y `mcp.md` en/es.

## 6. Registro

| Fecha | Tanda | Resultado |
|---|---|---|
| 2026-12-01 | — | Plan aprobado; espera el spike. |
| 2026-12-01 | — | Spike registrado (§2); plan desbloqueado. |
| 2026-12-01 | T0 | `internal/mcp`: parseo estricto, `format`, `local`/`remote`, `${NAME}` solo en `env`/`headers`/credenciales de URL, rechazo de literales y `${NAME:-x}`, `repos` con default `["*"]`, `W_MCP_INVALID`/`W_MCP_UNKNOWN_REPO`, `TrustHash`, `HasLiteralSecret` y `Load`. Pruebas por regla. |
| 2026-12-01 | T1 | Traducción Claude `.mcp.json` y OpenCode `opencode.json` (V2/V1, `{env:NAME}`, comando en arreglo), envoltorio `cmd /c` en Windows por `PATHEXT` inyectable, modo repo/proyecto, estado/hash/exclude y golden en `testdata/`. |
| 2026-12-01 | T2 | Selección por `repos`, `state.mcpDisabled`, confianza por hash de `type+command+args` con `Confirmer` inyectable, `W_MCP_UNTRUSTED` sin terminal/JSON, `mcp :list/:disable/:enable`, gramática, ayuda en/es y `--json`. |
| 2026-12-01 | T3 | `knowledge :import` reconoce `.mcp.json` y `mcp` de `opencode.json` (V1/V2), escribe un canónico por servidor, convierte todo literal a `${<SERVIDOR>_<CLAVE>}`, conserva `${NAME}`, convierte `{env:NAME}`, lista variables sin valores, conflicto en `imported/` y no copia el `.mcp.json` crudo (sanitiza `opencode.json`). |
| 2026-12-01 | T4 | `loom :push` rechaza literales MCP (`E_LOOM_SECRET_SUSPECT`); `project :doctor` comprueba presencia de variables (`os.LookupEnv`, sin valor) y ejecutable en `PATH`, con recordatorio de Windows; `repo :remove` avisa si un MCP nombra el repo. Prueba de que ningún valor llega a stdout/stderr/JSON/loom. |
| 2026-12-01 | T5 | E2E: MCP local y remoto, `agent :add` de ambos agentes, confianza aceptada/rechazada, opt-out y segundo miembro con `project :join` que confía por su cuenta; importación. Docs `mcp.md` en/es y actualización de commands/errors/json/security/troubleshooting. |
| 2026-12-01 | T5b | `loom :push` captura la lista de cambios y la muestra antes de comitear/subir; `git commit -q` evita `create mode`; con `--json` sigue en `data.changes`. Prueba de orden y de salida. |
| 2026-12-01 | T6 | SPEC 0.4.2 (§4.4, §6, §15 M8 ✅, §17.9 y §17.10), `CHANGELOG` `[1.1.0] - unreleased`, `status.md`, este registro y la guía de validación de Posgrados (§7). Verificación completa en verde. |
| 2026-12-01 | Revisión | Overrides `claude:`/`opencode:` restringidos (`timeout`; `enabled`/`oauth`), `oauth` solo `false`/`{}`/objeto con `${NAME}` salvo `scope`, `TrustHash` con overrides normalizados y `HasLiteralSecret` revisando `oauth`. SPEC §17.2/§17.6 y `mcp.md` en/es actualizados; pruebas de override inválido, `oauth` literal/referencia, cambio de `timeout` y `loom :push`. |
| 2026-12-02 | Validación | **D-15:** M8 aceptado con la validación real de JL_LOOM (Postgres local respondió por el MCP en Claude CLI y OpenCode). Las 3 bases de Posgrados quedan para después por decisión de Adolfo y no bloquean 1.1. Ajustes de validación: OpenCode V2 usa `disabled` y `oauth` en snake_case; el recordatorio de `project :doctor` y la documentación cubren el servicio/reinicio de OpenCode, que el agente también lee el entorno, `permission bash: ask`, usuario de BD de solo lectura y contraseñas alfanuméricas por `{env:}`. |

## 7. Guía de validación manual con las 3 bases de Posgrados (M-D12)

Objetivo: que las **3 bases** de Posgrados respondan consultas de solo lectura desde el
loom del proyecto de Posgrados, en **Claude Code** y en **OpenCode**, en Windows.
No se escribe ningún valor real en el loom, en este plan ni en la terminal compartida.

1. En el proyecto de Posgrados, crea un archivo canónico por base en
   `loom/knowledge/main/mcp/`. Ejemplo para una base (repite con otro nombre y
   otras variables para las otras dos):

   ```json
   {
     "format": 1,
     "type": "local",
     "command": "npx",
     "args": ["-y", "@hovecapital/read-only-postgres-mcp-server"],
     "env": {
       "DB_HOST": "${POSGRADOS_BD1_HOST}",
       "DB_PORT": "${POSGRADOS_BD1_PORT}",
       "DB_USER": "${POSGRADOS_BD1_USER}",
       "DB_PASSWORD": "${POSGRADOS_BD1_PASSWORD}",
       "DB_NAME": "${POSGRADOS_BD1_NAME}"
     },
     "repos": ["<repo-de-posgrados>"]
   }
   ```

   Si el servidor real es MySQL, usa su comando y sus variables (`MYSQL_HOST`,
   etc.) y los mismos nombres `POSGRADOS_BD1_*`/`POSGRADOS_BD2_*`/`POSGRADOS_BD3_*`.

2. Define los valores **solo** en tu máquina, en una terminal de PowerShell, y
   no los pegues en el chat ni en el loom. Para la sesión actual:

   ```powershell
   $env:POSGRADOS_BD1_HOST = "<host>"
   $env:POSGRADOS_BD1_PORT = "<puerto>"
   $env:POSGRADOS_BD1_USER = "<usuario>"
   $env:POSGRADOS_BD1_PASSWORD = "<contraseña>"
   $env:POSGRADOS_BD1_NAME = "<base>"
   # repite con BD2 y BD3
   ```

   Para que sobrevivan al cierre de la terminal, usa variables de **usuario** y
   luego abre una terminal nueva (y un agente nuevo):

   ```powershell
   [Environment]::SetEnvironmentVariable("POSGRADOS_BD1_HOST", "<host>", "User")
   [Environment]::SetEnvironmentVariable("POSGRADOS_BD1_PORT", "<puerto>", "User")
   [Environment]::SetEnvironmentVariable("POSGRADOS_BD1_USER", "<usuario>", "User")
   [Environment]::SetEnvironmentVariable("POSGRADOS_BD1_PASSWORD", "<contraseña>", "User")
   [Environment]::SetEnvironmentVariable("POSGRADOS_BD1_NAME", "<base>", "User")
   # repite con BD2 y BD3
   ```

3. Desde la raíz del proyecto de Posgrados:

   ```powershell
   trama mcp :list
   trama project :doctor
   ```

   `mcp :list` debe mostrar los 3 servidores, sus repos y las referencias.
   `project :doctor` no debe mostrar `W_MCP_VAR_MISSING` ni `W_MCP_EXE_MISSING`
   (sí puede recordar reabrir agentes en Windows).

4. Activa los agentes y acepta la confianza de cada servidor local:

   ```powershell
   trama agent :add "claude"
   trama agent :add "opencode"
   trama project :link
   ```

   La pregunta de confianza muestra el comando y las variables referenciadas;
   responde `y` solo si reconoces el comando. Trama nunca ejecuta el servidor.

5. En **Claude Code**, abre el proyecto, revisa `/mcp` (los 3 servidores deben
   estar conectados) y pide una consulta de solo lectura contra cada base (por
   ejemplo, listar tablas o contar filas de una tabla conocida). En **OpenCode**,
   abre el proyecto y comprueba el mismo listado de MCP y las mismas consultas.

6. Registra el resultado por base y por agente en la §6 de este plan o en el
   changelog: `BD1/Claude OK`, `BD1/OpenCode OK`, etc. Si una base falla, revisa
   `project :doctor`, que el ejecutable esté en `PATH`, que la variable exista
   en la sesión del agente y, en Windows, que el agente se haya abierto después
   de crear la variable.

7. Si todo funciona, M8 queda aceptado según M-D12. Si algo falla, no cambies
   las definiciones canónicas para meter valores: corrige la variable o el
   comando y vuelve a ejecutar `trama project :link`.
