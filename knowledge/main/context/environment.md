# Entorno

| Dato | Valor |
|---|---|
| Repo | `a-cubica-r/OPS-0001-A3R-TRAMA-PROJECT-COR` (público) |
| Módulo Go | `github.com/a-cubica-r/OPS-0001-A3R-TRAMA-PROJECT-COR` |
| Nombre del comando | `trama` |
| Go instalado | 1.27.4 |
| Sistemas | Linux, Windows 10/11 |
| Agente de código | OpenCode (lanzado desde T3 Code); planifica y revisa: Claude |
| Config global de la herramienta | `%APPDATA%\trama\` o `${XDG_CONFIG_HOME:-~/.config}/trama/` (M1) |
| Variable de idioma | `TRAMA_LANG` |
| Especificación | `../../loom/documents/docs/SPEC.md` (en el loom del proyecto) |
| Spikes manuales | `../../loom/documents/docs/spikes/m0/` (en el loom del proyecto) |

## Comandos
| Comando | Hace |
|---|---|
| `go vet ./...` | Análisis estático |
| `go test ./...` | Pruebas |
| `go build ./...` | Compila todo |
| `go build -ldflags "-X github.com/a-cubica-r/OPS-0001-A3R-TRAMA-PROJECT-COR/internal/version.Version=1.0.1-dev" -o trama ./cmd/trama` | Binario con versión |
| `gofmt -l .` | Lista archivos sin formato (debe salir vacío) |
