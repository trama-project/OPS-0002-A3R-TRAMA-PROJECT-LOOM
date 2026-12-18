# PLN0021 — revisión R2 de Claude

> **Estado:** corregido y verificado por Claude; CI de `main` en verde en a75fe5b, incluido Windows (2026-12-18). Origen: CI de `main` en 77a3153, trabajo de Windows, `go test -short ./...`.
> Mismos límites que PLN0021: sin commit, tag, push, reset, clean ni `trama loom :push`, y sin tocar el perfil, la política, el `PATH`, los `rc` ni el `trama` reales del equipo. Registrar como fila `R2` en PLN0021, solo al terminar todo.

## Causa

En Actions los pasos corren en PowerShell 7. Al lanzar `powershell.exe` 5.1 a través de otro proceso (`go test`), hereda el `PSModulePath` de PowerShell 7, encuentra primero el módulo `Microsoft.PowerShell.Utility` de la versión 7 y no puede cargarlo. `Get-FileHash`, que en 5.1 es una función de ese módulo, deja de existir.

No es solo de las pruebas: le pasa a cualquier persona que abra PowerShell 5.1 desde un programa iniciado por PowerShell 7. El instalador anterior tenía el mismo defecto. Claude lo reprodujo en local con un módulo `Microsoft.PowerShell.Utility` simulado (`PowerShellVersion='7.0'`, `CompatiblePSEditions=@('Core')`) puesto al principio de `PSModulePath`.

## Arreglos

1. **`install.ps1`:** calcular el SHA-256 con .NET (`[System.Security.Cryptography.SHA256]::Create()` sobre un `FileStream`, cerrando ambos con `finally`), sin `Get-FileHash`. Debe funcionar en 5.1 y 7. Un fallo al calcularlo detiene la instalación; nunca se omite la verificación.
2. **Resto del instalador:** revisar cada comando que dependa de la carga automática de un módulo en 5.1 y sustituirlo si falla con ese `PSModulePath`. No cambiar el `PSModulePath` del proceso del usuario: con `iex` quedaría modificado en su sesión.
3. **Prueba de regresión en `internal/installer`:** ejecutar `install.ps1` en 5.1 con el módulo simulado al principio de `PSModulePath`. Debe fallar antes del arreglo y pasar después. Cubrir instalación correcta, suma incorrecta (se detiene sin instalar el binario ni tocar el perfil) y desinstalación. No limpiar `PSModulePath` en el resto de las pruebas, porque ocultaría el fallo.
4. **Autocompletado en esa misma situación:** comprobar que el bloque del perfil y el script de `trama config :completion powershell` cargan y sugieren `:pull`, `:push` y `:relocate` en 5.1 con ese `PSModulePath`.
5. **Documentación:** SPEC §14 nombra `Get-FileHash`; corregirla. Añadir la corrección a `CHANGELOG.md` en `[1.6.0]` y al changelog del loom, y una lección breve en `workflow.md`.

## Cierre

`gofmt`, `go vet` (host y `GOOS=windows`), `go build` y `go test ./... -count=1`. Resumen corto con lo no probado.
