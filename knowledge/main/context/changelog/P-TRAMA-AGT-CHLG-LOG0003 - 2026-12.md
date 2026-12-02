# 2026-12 — Registro de cambios

## 2026-12-01 — PLN0011 T1: canónicos

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/canonical/canonical.go` | `name` opcional; un bloque anidado dentro de `claude:`/`opencode:` (`permission`) | T1 |
| `internal/materialize/materialize.go` | `name` por defecto desde el archivo; `README.md` ignorado en `commands/`/`agents/` y overrides | T1 |
| `internal/canonical/canonical_test.go`, `internal/materialize/materialize_test.go` | Sin `name`, name inseguro, name explícito, README y anidado | T1 |

Verificación: `go vet` host/Windows, `go test ./...`, `go build ./...` y `gofmt -l .` vacío.

## 2026-12-01 — PLN0011 T2: instaladores

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `install.sh`, `install.ps1` | Aviso si otro `trama` va antes en PATH, con su ruta; no borra nada | T2 |
| `.github/workflows/ci.yml` | `trama` falso anterior en Linux, pwsh y Windows PowerShell 5.1; se comprueba el aviso | T2 |

Verificación: instaladores probados en local (5.1 y sh) con aviso presente; vet/test/build/gofmt en verde.

### Corrección (2026-12-01)

| Archivo | Qué |
|---|---|
| `.github/workflows/ci.yml` | Las capturas de `install.ps1` en pwsh 7 y Windows PowerShell 5.1 usan `*>&1` en vez de `2>&1`, porque el aviso se escribe con `Write-Host` (stream de información) y `2>&1` no lo captura. |

Verificado con Windows PowerShell 5.1: `& install.ps1 *>&1` captura el aviso de un `trama` falso anterior en PATH; pwsh 7 no está instalado en el equipo.

## 2026-12-01 — PLN0011 T3: documentación y cierre

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `docs/en/getting-started.md`, `docs/es/getting-started.md` | Loom vacío en GitHub, bloques rotulados, modificadores antes del argumento, modo `repo` por defecto, H-51 y enlace a migración | T3 |
| `CHANGELOG.md` | Sección `[1.0.1] - unreleased` (Fixed/Changed) | T3 |
| `loom/documents/docs/SPEC.md` | 0.3.1: `name` por defecto, README, anidado y aviso de PATH | T3 |
| `context/status.md`, plan PLN0011 §4/§6 | 1.0.1 lista para publicar y registro | T3 |

Verificación: vet host/Windows, test completo, build y gofmt en verde. Sin commit, tag ni push.

## 2026-12-01 — PLN0012 T0: formato canónico MCP

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/mcp/mcp.go` | `Definition`, parseo estricto, `local`/`remote`, `${NAME}` en `env`/`headers`/credenciales, `repos`, overrides, `TrustHash`, `HasLiteralSecret`, `Load` y utilidades de importación | T0 |
| `internal/mcp/mcp_test.go` | Local/remoto, defaults, referencias, literales, URL `file://`, overrides, hash y nombres de variables | T0 |

Verificación: `go test ./internal/mcp` en verde.

## 2026-12-01 — PLN0012 T1: traducción por driver

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/mcp/translate.go` | Claude `.mcp.json`, OpenCode `opencode.json` V2/V1, `{env:NAME}`, comando en arreglo y `cmd /c` por `PATHEXT` inyectable | T1 |
| `internal/mcp/import.go` | Conversión de `.mcp.json` y `mcp` de `opencode.json` con referencias | T3 |
| `internal/materialize/materialize.go` | `PlanWithMCP`, `addMCP`, merge de la sección `mcp`, `UndoMCP` y `Entry.MCP` para no tocar un `.mcp.json` versionado | T1/T2 |
| `internal/mcp/testdata/*.json` | Golden Claude Linux/Windows y OpenCode V1/V2 | T1 |

Verificación: golden y pruebas de traducción en verde.

## 2026-12-01 — PLN0012 T2: selección, confianza y órdenes

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/ops/mcp.go` | Plan por repo/proyecto, opt-out, confianza con `Confirmer`, `ListMCP`, `SetMCPEnabled`, secretos y avisos | T2 |
| `internal/format/format.go`, `internal/ops/ops.go` | `mcpTrust` y `mcpDisabled` opcionales en `state.json` | T2 |
| `internal/grammar/grammar.go`, `internal/cli/mcp.go`, `internal/cli/{cli,json,help}.go` | `mcp :list/:disable/:enable`, ayuda, JSON y pregunta de confianza | T2 |
| `internal/failure/failure.go`, `internal/i18n/{en,es}.go` | `E_MCP_UNKNOWN` y textos en/es | T2 |

Verificación: ops y CLI de MCP en verde.

## 2026-12-01 — PLN0012 T3: importación

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/ops/mcpimport.go`, `internal/ops/importer.go` | Canónicos desde `.mcp.json`/`opencode.json`, conflicto en `imported/mcp`, variables sin valores, sin copiar el `.mcp.json` crudo y `opencode.json` saneado | T3 |
| `internal/ops/mcp_test.go` | Fixture tipo Posgrados, conflicto, variables y comprobación de que ningún literal llega al loom | T3 |

Verificación: importación y ausencia de literales en el loom en verde.

## 2026-12-01 — PLN0012 T4: seguridad y diagnóstico

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/ops/loom.go` | Chequeo de literales MCP antes del commit | T4 |
| `internal/ops/doctor.go`, `internal/ops/repos.go` | Presencia de variables y ejecutable, recordatorio de Windows y aviso en `repo :remove` | T4 |
| `docs/en/errors.md`, `docs/es/errors.md` | Códigos `W_MCP_*` y `E_MCP_UNKNOWN` | T4 |

Verificación: ninguna prueba imprime valores; doctor y push en verde.

## 2026-12-01 — PLN0012 T5: integración y documentación

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/cli/mcp_test.go`, `internal/ops/mcp_test.go` | E2E de confianza, opt-out, segundo miembro, importación y prompt | T5 |
| `docs/en/mcp.md`, `docs/es/mcp.md` (nuevos) | Servidores MCP: formato, traducción, confianza, import, doctor y seguridad | T5 |
| `docs/{en,es}/{commands,json,errors,security,troubleshooting}.md`, `README*.md` | Órdenes, `data`, códigos, seguridad y solución de problemas | T5 |

Verificación: enlaces y documentación en verde.

## 2026-12-01 — PLN0012 T5b: salida de `loom :push`

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/ops/loom.go` | `OnChanges` antes del commit/push y `git commit -q` | T5b |
| `internal/cli/cli.go` | La lista se imprime desde el callback, no después | T5b |
| `internal/cli/mcp_test.go` | Orden de la lista y ausencia de `create mode` | T5b |

Verificación: salida y `--json` en verde.

## 2026-12-01 — PLN0012 T6: cierre

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `CHANGELOG.md` | `[1.1.0] - unreleased` | T6 |
| `loom/documents/docs/SPEC.md` | 0.4.2: `state.json`, `loom :push`, §15 M8 ✅, códigos y criterio de aceptación | T6 |
| `loom/knowledge/main/context/status.md`, plan PLN0012 §4/§6/§7 | 1.1.0 lista y guía de validación de Posgrados | T6 |

## 2026-12-01 — PLN0012 Revisión: overrides MCP seguros

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/mcp/mcp.go` | `claude:` solo `timeout`; `opencode:` solo `timeout`, `enabled`, `oauth`; `oauth` `false`/`{}`/objeto con `${NAME}` salvo `scope`; `TrustHash` con overrides normalizados; `HasLiteralSecret` revisa `oauth` | Revisión |
| `internal/mcp/translate.go` | `overlay` rechaza claves no permitidas; render valida los overrides | Revisión |
| `internal/mcp/mcp_test.go`, `internal/ops/mcp_test.go` | Override con `command`/`args`/`env`/`environment`/`url`/`headers`/`type` inválido; `oauth` literal y `${NAME}`; cambio de `timeout` cambia el hash; `loom :push` rechaza `oauth` literal | Revisión |
| `docs/en/mcp.md`, `docs/es/mcp.md`, `CHANGELOG.md` | Reglas de overrides y hash de confianza | Revisión |
| `loom/documents/docs/SPEC.md` | §17.2 y §17.6 con la restricción y el hash ampliado | Revisión |

Verificación final: `go vet ./...` host y `GOOS=windows` en verde; `go test ./... -count=1 -p 2` en verde (ops 128,1 s; cli 92,0 s; guard 45,7 s; gitx 10,3 s; materialize 9,1 s; mcp 1,0 s; migrate 1,2 s; format 1,2 s; store 1,1 s; grammar 0,8 s; canonical 0,9 s; config 1,0 s; driver 1,2 s; failure 0,9 s; i18n 0,9 s; linkfs 1,0 s; project 0,8 s; ui 0,9 s; urlnorm 0,9 s); `go build ./...` en verde; `gofmt -l .` vacío. Sin commit, tag ni push.

## 2026-12-02 — PLN0012 cierre: validación real (D-15)

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `internal/mcp/mcp.go`, `translate.go` | OpenCode acepta `enabled`/`disabled` (nunca ambos); V2 escribe `disabled`, V1 `enabled`; V2 traduce `oauth.clientId`/`clientSecret` a `client_id`/`client_secret` y mantiene `{env:NAME}` | Validación |
| `internal/mcp/{mcp_test.go,golden_test.go}`, `testdata/opencode-v1.json`, `testdata/opencode-v2.json` | Golden y pruebas de V1/V2, enabled/disabled y claves oauth; `enabled` + `disabled` inválido | Validación |
| `internal/i18n/en.go`, `es.go` | Recordatorio de doctor: reabrir el agente; en OpenCode 2.x detener el servicio o reiniciar | Validación |
| `docs/en|es/{mcp,troubleshooting,security}.md`, `CHANGELOG.md` | Servicio/reinicio de OpenCode, el agente lee el entorno, `permission bash: ask`, usuario de BD de solo lectura y contraseñas alfanuméricas por `{env:}` | Validación |
| `loom/documents/docs/FORMULACION-MCP.md` | H-19, H-20, H-21; D-15; ronda 5 | Validación |
| `loom/documents/docs/SPEC.md` | 0.4.3, §17.2/§17.3, §17.10 y §15 con D-15 | Validación |
| `loom/knowledge/main/context/plans/P-TRAMA-AGT-PLAN-PLN0012 - M8-PLAN-01-SERVIDORES-MCP.md`, `context/status.md` | Fila de validación y estado 1.1.0 | Validación |

Verificación final: `go vet ./...` host y `GOOS=windows` en verde; `go test ./... -count=1 -p 2` en verde (ops 119,4 s; cli 85,5 s; guard 42,0 s; gitx 9,2 s; materialize 9,0 s; mcp 1,0 s; migrate 1,1 s; format 1,1 s; store 1,2 s; grammar 0,8 s; canonical 0,7 s; config 1,2 s; driver 1,2 s; failure 0,9 s; i18n 1,2 s; linkfs 0,9 s; project 0,8 s; ui 0,8 s; urlnorm 0,9 s); `go build ./...` en verde; `gofmt -l .` vacío. Sin commit, tag ni push.

### Ajuste previo: oauth de OpenCode

| Archivo | Qué |
|---|---|
| `internal/mcp/translate.go` | `openCodeOAuth` convierte cada referencia de `oauth` a `{env:NAME}`; `scope` y `false`/`{}` quedan igual |
| `internal/mcp/golden_test.go`, `testdata/opencode-v1.json`, `testdata/opencode-v2.json` | Golden con `oauth.clientId`/`clientSecret` referenciados |

Verificación: `go test ./internal/mcp` en verde.