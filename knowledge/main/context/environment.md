# Entorno

| Dato | Valor |
|---|---|
| Repositorio | `trama-project/OPS-0001-A3R-TRAMA-PROJECT-COR` (público) |
| Módulo Go | `github.com/trama-project/OPS-0001-A3R-TRAMA-PROJECT-COR` |
| Proyecto local | `D:\USER\ADOLFO\Projects\TRAMA-PROJECT` |
| Loom | `D:\USER\ADOLFO\Projects\TRAMA-PROJECT\loom` |
| Clon de código | `D:\USER\ADOLFO\Projects\TRAMA-PROJECT\repos\OPS-0001-A3R-TRAMA-PROJECT-COR` |
| Instancia vieja (solo lectura) | `D:\USER\ADOLFO\Projects\TRAMA PROJECT` |
| Nombre del comando | `trama` |
| Go instalado | 1.27.4 |
| Sistemas | Linux, Windows 10/11 |
| Flujo de trabajo | Claude planifica y revisa; OpenCode ejecuta desde T3 Code |
| Config global de la herramienta | `%APPDATA%\trama\` o `${XDG_CONFIG_HOME:-~/.config}/trama/` |
| Variable de idioma | `TRAMA_LANG` |
| Especificación | `../../loom/documents/spec/SPEC.md` |
| Spikes documentados | `../../loom/documents/spikes/` |
| Spikes ejecutables M0 | `../../loom/tools/spikes/m0/` |

## Comandos

| Comando | Hace |
|---|---|
| `go vet ./...` | Análisis estático (también `GOOS=windows go vet ./...`) |
| `go test ./...` | Pruebas |
| `go build ./...` | Compila todo |
| `go build -ldflags "-X github.com/trama-project/OPS-0001-A3R-TRAMA-PROJECT-COR/internal/version.Version=1.2.1-dev" -o trama ./cmd/trama` | Binario con versión |
| `gofmt -l .` | Lista archivos sin formato (debe salir vacío) |

## Proyecto local

| Comando | Hace |
|---|---|
| `trama project :link` | Re-materializa todos los agentes activos |
| `trama project :status` | Estado offline del loom, repos y agentes |
| `trama project :doctor` | Diagnóstico: pointers, versiones, archivos inesperados, variables MCP |
| `trama loom :push` | Publica el loom (lo ejecuta Adolfo) |

El proyecto se creó con `trama project :new`; el loom tiene su propio remoto. La instancia vieja no se toca salvo para consultar contenido.
