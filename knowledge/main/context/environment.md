# Entorno

| Dato | Valor |
|---|---|
| Organización GitHub | `trama-project` (dueño: cuenta personal `a-cubica-r`) |
| Repositorio de código | `https://github.com/trama-project/OPS-0001-A3R-TRAMA-PROJECT-COR.git` (público, MIT) |
| Loom | `https://github.com/trama-project/OPS-0002-A3R-TRAMA-PROJECT-LOOM.git` (privado) |
| Nombre del proyecto en `loom.json` | `TRAMA-PROJECT` |
| Módulo Go | `github.com/trama-project/OPS-0001-A3R-TRAMA-PROJECT-COR` |
| Proyecto local | `D:\USER\ADOLFO\Projects\TRAMA-PROJECT` (rehecho el 2026-12-02 con `trama project :join`) |
| Loom local | `D:\USER\ADOLFO\Projects\TRAMA-PROJECT\loom` |
| Clon de código | `D:\USER\ADOLFO\Projects\TRAMA-PROJECT\repos\OPS-0001-A3R-TRAMA-PROJECT-COR` |
| Versión publicada e instalada | Publicada: 1.6.2 (tag `v1.6.2` en `ea84e6b`, 2026-12-18). Instalada localmente: 1.6.2 (`ea84e6b`, 2026-12-18). 1.7.0 implementada, pendiente de publicar |
| Agentes activos (modo `repo`) | Claude Code 2.1.268 y OpenCode 2.4.3 |
| Go instalado | 1.27.4 |
| Sistemas soportados | Linux, Windows 10/11 (amd64 y arm64) |
| Máquina de Adolfo | Windows 11, VS Code, PowerShell 7 y cmd |
| Ejecución de código | OpenCode desde T3 Code (app local en `http://localhost:3773`, proyecto `TRAMA-PROJECT`), modelo DeepSeek V4.1 Flash (respaldo GLM-5.3) |
| Config global de la herramienta | `%APPDATA%\trama\` o `${XDG_CONFIG_HOME:-~/.config}/trama/` |
| Variable de idioma | `TRAMA_LANG` |
| Especificación | `../../loom/documents/spec/SPEC.md` (0.10.0) |
| Logo | `../../loom/documents/brand/` (copia de los SVG en `docs/assets/` del repo) |

## Instalar y actualizar

| Shell | Comando |
|---|---|
| PowerShell | `irm https://raw.githubusercontent.com/trama-project/OPS-0001-A3R-TRAMA-PROJECT-COR/main/install.ps1 \| iex` |
| bash | `curl -fsSL https://raw.githubusercontent.com/trama-project/OPS-0001-A3R-TRAMA-PROJECT-COR/main/install.sh \| sh` |

El instalador verifica SHA-256 y agrega Trama al PATH del usuario en Windows. Además pregunta si activar el autocompletado y, solo con consentimiento, escribe o quita un bloque marcado en el perfil (respetando el resto del archivo, la codificación y los permisos; ante bloqueos se detiene sin cambiar nada). Sin terminal o con `CI`, `TRAMA_COMPLETION=ask` (por defecto) no toca el perfil y explica cómo activarlo; `TRAMA_COMPLETION=yes` o `no` lo fuerza. Tras instalar, abrir una terminal nueva y comprobar con `trama --version`.

## Comandos de desarrollo

| Comando | Hace |
|---|---|
| `go vet ./...` | Análisis estático (también `GOOS=windows go vet ./...`) |
| `go test ./...` | Pruebas; el CI de Windows usa `-short` |
| `go build ./...` | Compila todo |
| `go build -ldflags "-X github.com/trama-project/OPS-0001-A3R-TRAMA-PROJECT-COR/internal/version.Version=1.7.0-dev" -o trama ./cmd/trama` | Binario con versión |
| `gofmt -l .` | Lista archivos sin formato (debe salir vacío) |

## Publicar una versión (lo hace Adolfo)

1. Fecha en `CHANGELOG.md` (`## [x.y.z] - AAAA-MM-DD`).
2. `git add -A`, `git commit`, `git push` en el repo de código; esperar el CI en verde.
3. `trama loom :push` desde la raíz del proyecto.
4. `git tag -a vX.Y.Z -m "Trama X.Y.Z"` y `git push origin vX.Y.Z`: el workflow crea un **borrador** de release con binarios y `checksums.txt`.
5. Revisar el borrador en GitHub, publicarlo y reinstalar.

## Autocompletado en el equipo de desarrollo

Desde 1.6.0 el instalador ofrece activar el autocompletado y escribe el bloque marcado en el perfil con consentimiento; el binario `trama` sigue sin editar perfiles. Para cargarlo solo en una sesión, o a mano si se respondió que no, usar la línea en la terminal (detalle en `docs/{en,es}/completion.md` del repo). No editar perfiles a mano en el equipo real para probar: los tests usan `TRAMA_INSTALL_DIR`, base local, `HOME` temporal y perfil inyectado.

| Shell | Comando |
|---|---|
| PowerShell 5.1 / 7 | `trama config :completion powershell \| Out-String \| Invoke-Expression` |
| bash | `eval "$(trama config :completion bash)"` |
| zsh | `eval "$(trama config :completion zsh)"` |
| fish | `trama config :completion fish \| source` |

## Uso diario en el proyecto local

| Comando | Hace |
|---|---|
| `trama loom :pull` | Trae el loom y re-materializa |
| `trama loom :push` | Comitea y publica el loom (lo ejecuta Adolfo) |
| `trama project :link` | Re-materializa todos los agentes activos y poda lo obsoleto |
| `trama project :status` | Estado offline del loom, repos y agentes |
| `trama project :doctor` | Diagnóstico: pointers, versiones, archivos inesperados, variables MCP |
| `trama project :builtins` | Lista los comandos embebidos (`cmd-trama-normalize`) |
| `trama repo :check` | Comprueba el pointer de cada repo contra el loom |

Nota de shells: `Get-Content`, `$env:` e `irm` son de PowerShell; en cmd no existen (equivalente de `Get-Content` en cmd: `type`).
