# PLN0021 — revisión R1 de Claude

> **Estado:** corregido y verificado por Claude (2026-12-18). Mismos límites que PLN0021: sin commit, push, reset, clean ni `trama loom :push`, y sin tocar el perfil, la política, el `PATH`, los `rc` ni el `trama` reales del equipo.
> Cada arreglo lleva una prueba que falla antes y pasa después. Registrar el resultado como fila `R1` en PLN0021.

Comprobado por Claude: la vía `irm | iex` con `TRAMA_COMPLETION=yes`, la desinstalación por `scriptblock`, y `curl | sh` por pseudoterminal en WSL (sí, Enter, no y `rc` de solo lectura) funcionan. El estado real del equipo no cambió.

## Fallos reproducidos

1. **Windows: no se quita el bloque si el perfil solo contiene el bloque.** Es el caso normal de quien no tenía perfil. Con `TRAMA_COMPLETION=no` sale `Exception calling "WriteAllBytes" ... "Value cannot be null. Parameter name: bytes"` y el bloque se queda. Un arreglo de bytes vacío devuelto por una función de PowerShell se convierte en `$null`. Debe quedar el archivo vacío, sin borrarlo. Revisar el mismo riesgo con un perfil existente de 0 bytes (`Document.Bytes`), en las cuatro codificaciones, al rechazar y al desinstalar.
2. **Windows: `. { irm … | iex }` no hace nada y sale con 0**, por la condición `InvocationName -ne '.'`. Antes instalaba. Usar una señal explícita solo para pruebas (por ejemplo, una variable que pidan las pruebas) en lugar de deducirlo de la invocación. Probar también `irm | iex` normal y `& ([scriptblock]::Create(...)) -Uninstall`.
3. **Linux: bloqueo falso.** Si el `rc` existe y se puede escribir, pero su carpeta no (enlace a una carpeta de dotfiles), se detiene. Con el archivo existente solo importa el archivo: comprobar dueño, permiso y sonda de la carpeta solo cuando haya que crearlo. Detectar el sistema de archivos de solo lectura sobre el propio archivo.

## Fallos por lectura del código

4. **Posible pérdida del perfil y mensaje falso.** En ambos instaladores, si falla la escritura y también la restauración, se dice «the profile was restored». En Windows además se borra la copia. Conservar la copia, mostrar su ruta y no afirmar que se restauró. En `install.sh`, si `cp` de la copia previa falla, no escribir: hoy continúa con `|| true` y después puede restaurar un archivo vacío.
5. **Windows: no aceptar nunca debe impedir instalar.** Si falla `Get-EngineInfo` o no se conoce la ruta del perfil, hoy se detiene también con `no` y en modo no interactivo. Detenerse solo si se aceptó; en los demás casos, avisar y continuar. Como la pregunta depende de esa consulta, si falla en modo `ask` interactivo, avisar y seguir sin autocompletado.
6. **Windows: ejecutable equivocado.** `Get-CurrentExecutable` usa el proceso anfitrión: en ISE sería `powershell_ise.exe`. Usar `$PSHOME\powershell.exe` o `$PSHOME\pwsh.exe`, con el proceso como respaldo. Además, `Get-CurrentEngineKind -eq 'pwsh'` sin paréntesis pasa `-eq` como argumento y siempre es verdadero.
7. **Windows: una sola pregunta.** Con 5.1 y 7 instalados se pregunta dos veces. El plan pide preguntar por la consola actual y aplicar la respuesta a la otra si su entorno lo permite. La pregunta debe nombrar los archivos que se van a tocar.
8. **Linux: NixOS.** Detenerse solo porque el sistema es NixOS bloquea perfiles normales y editables. Detenerse únicamente si el destino es un enlace a `/nix/store` o no se puede escribir.
9. **Linux: sugerencia inútil con `noexec`.** Si la carpeta bloqueada es la predeterminada (`$HOME/.local/bin`), se sugiere esa misma carpeta. Proponer una ruta de ejemplo distinta e indicar que debe permitir ejecución y estar en el `PATH`. El comando debe servir también a quien instaló con `curl | sh`, sin un `install.sh` local.
10. **Linux: `ZDOTDIR` definido en `~/.zshenv` sin exportar.** El instalador escribiría en el archivo equivocado. Obtenerlo con `zsh -c` cuando zsh esté disponible, con respaldo a la variable o a `$HOME`.
11. **Mensaje de bloqueo ilegible.** Sale todo en una sola línea. Separarlo en las cuatro partes de la sección 5 del plan, una por línea, con el comando solo en la suya para poder copiarlo.

## Cierre

Repetir `gofmt`, `go vet` (host y `GOOS=windows`), `go build`, `go test ./... -count=1`, y actualizar SPEC, docs, ADR0004 y changelogs solo donde cambie el comportamiento. Entregar un resumen corto, con lo no probado.
