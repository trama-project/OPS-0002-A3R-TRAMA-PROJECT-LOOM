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

## 2026-12-01 — PLN0011 T3: documentación y cierre

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `docs/en/getting-started.md`, `docs/es/getting-started.md` | Loom vacío en GitHub, bloques rotulados, modificadores antes del argumento, modo `repo` por defecto, H-51 y enlace a migración | T3 |
| `CHANGELOG.md` | Sección `[1.0.1] - unreleased` (Fixed/Changed) | T3 |
| `loom/documents/docs/SPEC.md` | 0.3.1: `name` por defecto, README, anidado y aviso de PATH | T3 |
| `context/status.md`, plan PLN0011 §4/§6 | 1.0.1 lista para publicar y registro | T3 |

Verificación: vet host/Windows, test completo, build y gofmt en verde. Sin commit, tag ni push.
