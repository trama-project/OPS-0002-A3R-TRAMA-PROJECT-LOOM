# Validación de M8 — las 3 bases de Posgrados desde el loom

> Criterio de aceptación de M8 (M-D12): las 3 bases de Posgrados (Railway, Aiven y Northflank) responden desde el loom del proyecto de Posgrados, en Claude Code y en OpenCode, en Windows.
> Todo se hace en **Windows PowerShell**. Ningún valor real se escribe en archivos del loom, en el chat ni en el historial de PowerShell.
> Tiempo estimado: 40–60 min.

## 0. Antes de empezar

- M8 todavía no está publicado, así que usarás un binario compilado del clon nuevo (paso 1). Tu `trama` instalado (1.0.1) no se toca.
- Ten a mano las URLs de los repos de Posgrados (backend y frontend) y los datos de conexión de las 3 bases.
- **Seguridad:** `mysql_mcp_server` puede ejecutar escrituras si el usuario de la base tiene permisos. `posgrados_ai` parece ser un usuario limitado, pero `avnadmin` (Aiven) es administrador. Durante la prueba pide **solo consultas de lectura**. Si puedes, crea un usuario de solo lectura en Aiven antes.
- Recuerda el hallazgo del spike (M-H17): estos servidores podrán leer **todas** tus variables de entorno, incluidas las de otros proyectos.

## 1. Compilar el Trama de M8 (PowerShell)

```powershell
cd "D:\USER\ADOLFO\Projects\TRAMA-PROJECT\repos\OPS-0001-A3R-TRAMA-PROJECT-COR"
New-Item -ItemType Directory -Force -Path "$env:TEMP\trama-m8" | Out-Null
go build -o "$env:TEMP\trama-m8\trama.exe" ./cmd/trama
Set-Alias trama "$env:TEMP\trama-m8\trama.exe"
trama --version
```

Debe decir `0.0.0-dev` o similar, no `1.0.1`. **El alias solo vive en esta ventana:** cada vez que abras una ventana nueva para esta guía, repite la línea `Set-Alias`.

## 2. Crear el repo del loom de Posgrados (navegador)

En GitHub, crea un repo **privado y vacío** (sin README, sin `.gitignore`, sin licencia). Por ejemplo `<TIPO>-<ID>-A3R-POSGRADOS-LOOM`, siguiendo tu convención. Copia su URL `.git`.

## 3. Crear el proyecto Trama de Posgrados (PowerShell)

En una carpeta que no sea un repo git ni esté dentro de otro proyecto Trama:

```powershell
cd "D:\USER\ADOLFO\Projects"
trama project :new --loom-remote "<URL-DEL-LOOM>.git" "POSGRADOS-UFPS"
cd "D:\USER\ADOLFO\Projects\POSGRADOS-UFPS"
trama repo :add "<URL-DEL-REPO-BACKEND>.git"
trama repo :add "<URL-DEL-REPO-FRONTEND>.git"
```

Si `POSGRADOS-UFPS` ya existe como carpeta, usa otro nombre y ajústalo en el resto de la guía. `repo :add` commitea y sube el puntero en cada repo, como pasó con el de Trama.

## 4. Definir los 3 servidores en el loom (PowerShell)

Un archivo por servidor. Solo llevan referencias, nunca valores. Este método escribe UTF-8 sin BOM, y las comillas simples evitan que PowerShell expanda `${...}`.

```powershell
$mcp = "D:\USER\ADOLFO\Projects\POSGRADOS-UFPS\loom\knowledge\main\mcp"
New-Item -ItemType Directory -Force -Path $mcp | Out-Null
foreach ($srv in 'railway','aiven','northflank') {
  $p = 'POSGRADOS_' + $srv.ToUpper()
  $json = '{"format":1,"type":"local","command":"uvx","args":["--from","mysql-mcp-server","mysql_mcp_server"],"env":{' +
    '"MYSQL_HOST":"${' + $p + '_MYSQL_HOST}",' +
    '"MYSQL_PORT":"${' + $p + '_MYSQL_PORT}",' +
    '"MYSQL_USER":"${' + $p + '_MYSQL_USER}",' +
    '"MYSQL_PASSWORD":"${' + $p + '_MYSQL_PASSWORD}",' +
    '"MYSQL_DATABASE":"${' + $p + '_MYSQL_DATABASE}"},"repos":["*"]}'
  [System.IO.File]::WriteAllText("$mcp\posgrados-$srv.json", $json)
}
Get-ChildItem $mcp
Get-Content "$mcp\posgrados-railway.json"
```

Debes ver 3 archivos, y su contenido solo debe tener `${POSGRADOS_…}`. `"repos":["*"]` los activa en todos los repos del proyecto. Si prefieres solo el backend, más adelante cambia `*` por el nombre exacto del repo de backend que muestra `trama repo :list`.

## 5. Crear las 15 variables de usuario (PowerShell)

Este bloque **pregunta** cada valor, así que nada queda en el historial de PowerShell. Las contraseñas se escriben ocultas.

```powershell
foreach ($srv in 'RAILWAY','AIVEN','NORTHFLANK') {
  foreach ($key in 'MYSQL_HOST','MYSQL_PORT','MYSQL_USER','MYSQL_PASSWORD','MYSQL_DATABASE') {
    $name = "POSGRADOS_${srv}_$key"
    if ($key -eq 'MYSQL_PASSWORD') {
      $secure = Read-Host "$name (oculto)" -AsSecureString
      $bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
      $value = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr)
      [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
    } else {
      $value = Read-Host $name
    }
    [Environment]::SetEnvironmentVariable($name, $value, 'User')
  }
}
Remove-Variable value, secure -ErrorAction SilentlyContinue
```

Ahora **cierra todas** las ventanas de PowerShell y la app de Claude por completo (clic derecho en el icono de la bandeja → Quit). Abre una ventana nueva de PowerShell y repite el `Set-Alias` del paso 1.

## 6. Revisar antes de activar (PowerShell)

```powershell
Set-Alias trama "$env:TEMP\trama-m8\trama.exe"
cd "D:\USER\ADOLFO\Projects\POSGRADOS-UFPS"
trama mcp :list
trama project :doctor
```

- `mcp :list` debe mostrar `posgrados-railway`, `posgrados-aiven` y `posgrados-northflank`, de tipo `local` y sin confiar todavía.
- `project :doctor` no debe mostrar `W_MCP_VAR_MISSING` ni `W_MCP_EXE_MISSING` (comprueba que `uvx` esté en el PATH). Ningún valor debe aparecer en pantalla.

## 7. Activar los agentes y confiar (PowerShell)

```powershell
trama agent :add "claude"
trama agent :add "opencode"
```

Por cada servidor, Trama muestra el comando (`uvx --from mysql-mcp-server mysql_mcp_server`), las variables que usa y la advertencia sobre el entorno, y pregunta `Trust MCP server …? [y/N]`. Responde `y` en los tres.

Comprueba qué quedó en el repo de backend. Cambia `<carpeta-backend>` por el nombre que aparece en `repos\`:

```powershell
cd "D:\USER\ADOLFO\Projects\POSGRADOS-UFPS\repos\<carpeta-backend>"
Get-Content .mcp.json
Get-Content opencode.json
git status --short
```

- **`.mcp.json`:** comando `uvx` sin `cmd /c`, porque `uvx` es un `.exe`, y `env` con `${POSGRADOS_…}`.
- **`opencode.json`:** `mcp.servers` con `{env:POSGRADOS_…}`.
- **`git status`:** no debe listar `.mcp.json`, `opencode.json` ni `CLAUDE.md`.

## 8. Probar en Claude Code (PowerShell)

```powershell
cd "D:\USER\ADOLFO\Projects\POSGRADOS-UFPS\repos\<carpeta-backend>"
claude
```

1. Acepta los servidores del proyecto si Claude lo pide.
2. Escribe `/mcp` y anota si los 3 aparecen **connected**.
3. Escribe: `Usando solo consultas de lectura, lista las tablas de cada una de las 3 bases de Posgrados (railway, aiven y northflank) y dime cuántas hay en cada una.`
4. Sal con `/exit`.

Repite la prueba en la **app de escritorio**: pestaña **Code**, sesión nueva en la carpeta del backend y **Worktree desactivado**.

## 9. Probar en OpenCode (PowerShell)

```powershell
cd "D:\USER\ADOLFO\Projects\POSGRADOS-UFPS\repos\<carpeta-backend>"
opencode mcp list
opencode
```

Anota el estado de los 3 servidores, repite el mismo mensaje del paso 8 y sal.

## 10. Comprobar la regla de secretos (PowerShell)

Pon un literal falso a propósito y comprueba que `loom :push` lo rechaza:

```powershell
Set-Alias trama "$env:TEMP\trama-m8\trama.exe"
cd "D:\USER\ADOLFO\Projects\POSGRADOS-UFPS"
$f = "loom\knowledge\main\mcp\posgrados-railway.json"
$orig = [System.IO.File]::ReadAllText((Resolve-Path $f))
[System.IO.File]::WriteAllText((Resolve-Path $f), $orig.Replace('"${POSGRADOS_RAILWAY_MYSQL_PORT}"', '"3306"'))
trama loom :push
```

Debe fallar con `E_LOOM_SECRET_SUSPECT` y no subir nada. Restaura el archivo y publica de verdad:

```powershell
[System.IO.File]::WriteAllText((Resolve-Path $f), $orig)
trama loom :push
```

## 11. Resultados (rellena y pégame)

| Prueba | Resultado |
|---|---|
| `doctor`: variables y `uvx` | |
| `.mcp.json` / `opencode.json` sin valores reales | |
| `git status` limpio en el repo | |
| Claude CLI: railway / aiven / northflank | |
| App de escritorio (Code): railway / aiven / northflank | |
| OpenCode: railway / aiven / northflank | |
| `loom :push` rechazó el literal | |
| Observaciones | |

## 12. Si algo falla

- **Un servidor no conecta:** revisa `trama project :doctor` y que el agente se haya abierto **después** de crear las variables. Prueba la conexión con `uvx --from mysql-mcp-server mysql_mcp_server` en una ventana con las variables puestas, sin pegar valores en el chat.
- **La pregunta de confianza no aparece:** en `trama mcp :list`, el servidor debe salir como no confiado y no deshabilitado.
- **Para deshacer todo:**
  - Borra las variables con `[Environment]::SetEnvironmentVariable('<NOMBRE>', $null, 'User')`, una por cada una de las 15.
  - Desactiva un servidor con `trama mcp :disable "<nombre>"`.
