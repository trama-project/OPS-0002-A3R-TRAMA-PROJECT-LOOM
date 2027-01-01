# Entorno

| Dato | Valor |
|---|---|
| Organización GitHub | `trama-project` (dueño: cuenta personal `a-cubica-r`) |
| Repositorio de código | `https://github.com/trama-project/OPS-0001-A3R-TRAMA-PROJECT-COR.git` (público, MIT) |
| Loom | `https://github.com/trama-project/OPS-0002-A3R-TRAMA-PROJECT-LOOM.git` (privado) |
| Nombre del proyecto en `loom.json` | `TRAMA-PROJECT` |
| Módulo Go | `github.com/trama-project/OPS-0001-A3R-TRAMA-PROJECT-COR` |
| Máquina de Adolfo | Windows 11; el proyecto se trabaja en WSL2 (Ubuntu 26.04.1); VS Code y PowerShell 5.1/7 en Windows; copia antigua en `D:\` que no se usa |
| Proyecto local (WSL2) | `/home/a-cubica-r/dev/projects/TRAMA-PROJECT`: la carpeta que contiene `loom/`, `repos/` y `.trama/` |
| Loom local | `/home/a-cubica-r/dev/projects/TRAMA-PROJECT/loom` |
| Clon de código | `/home/a-cubica-r/dev/projects/TRAMA-PROJECT/repos/OPS-0001-A3R-TRAMA-PROJECT-COR` |
| Versión publicada e instalada | Publicada: 1.7.0 (tag `v1.7.0` en `40ac705`, 2026-12-18). Instalada en WSL2: 1.7.0 (linux/amd64) |
| Agentes | Claude Code 2.1.358 y OpenCode 2.7.0 (activos en modo `repo`) |
| Go instalado | 1.27.5 en `/usr/local/go/bin` (no está en el `PATH` por defecto; usar `/usr/local/go/bin/go` o añadirlo) |
| Sistemas soportados | Linux, Windows 10/11 (amd64 y arm64) |
| Ejecución de código | OpenCode desde T3 Code (`http://localhost:3773`, CLI en `~/.local/bin/t3`, proyecto `TRAMA-PROJECT`), solo con DeepSeek 4.1 Flash de OpenCode Go, fijado por `opencode.json` en la raíz del proyecto (sin versionar; no tocarlo), sin modelo de respaldo |
| Config global de la herramienta | En WSL2 `${XDG_CONFIG_HOME:-~/.config}/trama/`; en Windows `%APPDATA%\trama\` |
| Variable de idioma | `TRAMA_LANG` |
| Shells en WSL2 | bash; no hay `zsh`, `fish` ni `shellcheck` (las pruebas que los necesitan se omiten) |
| Pruebas de Windows | PowerShell 5.1 desde `%TEMP%` en el host Windows |
| Especificación | `../../loom/documents/spec/SPEC.md` (0.11.0, aprobada el 2026-12-31; tag `v2.0.0` publicado, release sin confirmar) |
| Logo | `../../loom/documents/brand/` (copia de los SVG en `docs/assets/` del repo) |

Las rutas y los comandos de este archivo son de **bash** en WSL2 salvo que digan
**PowerShell**; los comandos de Windows se conservan donde describen a usuarios
de Windows.

## Instalar y actualizar

| Shell | Comando |
|---|---|
| bash (WSL2/Linux) | `curl -fsSL https://raw.githubusercontent.com/trama-project/OPS-0001-A3R-TRAMA-PROJECT-COR/main/install.sh \| sh` |
| PowerShell (Windows) | `irm https://raw.githubusercontent.com/trama-project/OPS-0001-A3R-TRAMA-PROJECT-COR/main/install.ps1 \| iex` |

El instalador verifica SHA-256 y agrega Trama al PATH del usuario en Windows (con
`TRAMA_INSTALL_DIR`, si falta, muestra sin ejecutarlo un comando de PowerShell
5.1); en Linux añade la carpeta por defecto `~/.local/bin` al perfil con un
bloque `# >>> trama path >>>` si no está en `PATH`, o muestra el comando con
`TRAMA_INSTALL_DIR`, y `--uninstall` conserva ese bloque. Acepta `TRAMA_VERSION`,
`TRAMA_FAMILY` y `TRAMA_FORMATS` con una tabla de releases común a ambos
scripts. Además pregunta si activar el autocompletado y, solo con
consentimiento, escribe o quita un bloque marcado en el perfil (respetando el
resto del archivo, la codificación y los permisos; ante bloqueos se detiene sin
cambiar nada). Sin terminal o con `CI`, `TRAMA_COMPLETION=ask` (por defecto) no
toca el perfil y explica cómo activarlo; `TRAMA_COMPLETION=yes` o `no` lo
fuerza. Tras instalar, abrir una terminal nueva (o ejecutar el `source` mostrado)
y comprobar con `trama --version`.

## Comandos de desarrollo

Go está en `/usr/local/go/bin`, así que en una shell nueva usar
`export PATH="/usr/local/go/bin:$PATH"` o la ruta absoluta.

| Comando | Hace |
|---|---|
| `go vet ./...` | Análisis estático (también `GOOS=windows go vet ./...`) |
| `go test ./...` | Pruebas; el CI de Windows usa `-short`; en WSL2 no hay red en las pruebas |
| `go build ./...` | Compila todo sin dejar binarios versionados |
| `go build -ldflags "-X github.com/trama-project/OPS-0001-A3R-TRAMA-PROJECT-COR/internal/version.Version=<x.y.z>-dev" -o trama ./cmd/trama` | Binario con versión |
| `gofmt -l .` | Lista archivos sin formato (debe salir vacío) |

## Publicar una versión (lo hace Adolfo)

1. Fecha en `CHANGELOG.md` (`## [x.y.z] - AAAA-MM-DD`).
2. `git add -A`, `git commit`, `git push` en el repo de código; esperar el CI en verde.
3. `trama loom :push` desde la raíz del proyecto.
4. `git tag -a vX.Y.Z -m "Trama X.Y.Z"` y `git push origin vX.Y.Z`: el workflow crea un **borrador** de release con binarios y `SHA256SUMS`.
5. Revisar el borrador en GitHub, publicarlo y reinstalar.

`TRAMA_FAMILY=cherenkov` en el instalador solo funciona tras publicar la release
2.0.0 (antes no existe la descarga de esa versión); la fila `2.0.0` de la tabla de
los instaladores ya está puesta.

## Autocompletado en el equipo de desarrollo

Desde 1.6.0 el instalador ofrece activar el autocompletado y escribe el bloque
marcado en el perfil con consentimiento; el binario `trama` sigue sin editar
perfiles. Para cargarlo solo en una sesión, o a mano si se respondió que no,
usar la línea en la terminal (detalle en `docs/{en,es}/completion.md` del repo).
No editar perfiles a mano en el equipo real para probar: los tests usan
`TRAMA_INSTALL_DIR`, base local, `HOME` temporal y perfil inyectado.

| Shell | Comando |
|---|---|
| bash (WSL2/Linux) | `eval "$(trama config :completion bash)"` |
| PowerShell 5.1 / 7 (Windows) | `trama config :completion powershell \| Out-String \| Invoke-Expression` |
| zsh (no instalado en WSL2) | `eval "$(trama config :completion zsh)"` |
| fish (no instalado en WSL2) | `trama config :completion fish \| source` |

En WSL2 no hay `zsh`, `fish` ni `shellcheck`: las pruebas de autocompletado de
esas shells y el `shellcheck` de `install.sh` se omiten allí (se ejecutan en el
CI de Ubuntu). Las pruebas de Windows se ejecutan en el host con PowerShell 5.1
desde `%TEMP%`.

## Uso diario en el proyecto local

| Comando | Hace |
|---|---|
| `trama loom :pull` | Trae el loom y re-materializa |
| `trama loom :push` | Comitea y publica el loom (lo ejecuta Adolfo) |
| `trama project :link` | Re-materializa todos los agentes activos y poda lo obsoleto |
| `trama project :status` | Estado offline del loom, repos y agentes |
| `trama project :doctor` | Diagnóstico: pointers, versiones, archivos inesperados, variables MCP |
| `trama project :migrate --dry-run` | Muestra el plan de migración sin escribir ni usar la red |
| `trama project :builtins` | Lista los comandos embebidos (`cmd-trama-normalize`) |
| `trama repo :check` | Comprueba el pointer de cada repo contra el loom |

Nota de shells: en WSL2 se usa bash y las rutas son `/home/a-cubica-r/...`. Los
comandos de PowerShell (`Get-Content`, `$env:`, `irm`) son del host Windows; en
cmd no existen (equivalente de `Get-Content` en cmd: `type`).
