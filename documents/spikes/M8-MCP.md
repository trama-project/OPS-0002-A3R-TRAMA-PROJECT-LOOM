# Spike M8 — MCP en Claude Code y OpenCode (Windows)

> Objetivo: verificar antes de implementar M8 (SPEC §17.10):
> 1. Que los agentes expanden una **variable de entorno de usuario** en la configuración MCP del proyecto.
> 2. Que Claude Code en Windows **necesita `cmd /c`** para `npx`.
> 3. Si OpenCode también lo necesita.
> 4. Qué formato de `mcp` lee tu versión de OpenCode (V2 `mcp.servers.<nombre>` o V1 `mcp.<nombre>`).
>
> Tiempo estimado: 20–30 min. Nada de esto toca tus repos ni tu proyecto Trama.
> Servidor de prueba: `@modelcontextprotocol/server-everything` (oficial, de prueba). Tiene una herramienta que imprime las variables de entorno del servidor (se llama `printEnv` o `get-env` según la versión).

## 0. Requisitos (PowerShell)

Abre **Windows PowerShell** desde el menú Inicio y ejecuta:

```powershell
node --version
npx --version
claude --version
opencode --version
```

Anota las cuatro versiones en la tabla del final. Si alguno falla, detente y avísame.

## 1. Crear la carpeta del spike (PowerShell)

Es una carpeta nueva, **fuera** de cualquier repo y de cualquier proyecto Trama:

```powershell
New-Item -ItemType Directory -Path "D:\USER\ADOLFO\Projects\SPIKE-MCP"
cd "D:\USER\ADOLFO\Projects\SPIKE-MCP"
```

## 2. Crear la variable de entorno de usuario (PowerShell)

```powershell
[Environment]::SetEnvironmentVariable('TRAMA_SPIKE_VALUE', 'hola-spike-123', 'User')
```

Ahora **cierra todas** las ventanas de PowerShell y también la app de Claude por completo (clic derecho en su icono de la bandeja → Quit). Los programas abiertos antes no ven la variable nueva.

Abre una ventana **nueva** de PowerShell y comprueba:

```powershell
$env:TRAMA_SPIKE_VALUE
```

Debe imprimir `hola-spike-123`.

## 3. Caso A — Claude Code CLI con `cmd /c` (PowerShell)

Crea el archivo `.mcp.json`. Usa exactamente este comando: escribe UTF-8 sin BOM, y las comillas simples evitan que PowerShell expanda `${...}`.

```powershell
cd "D:\USER\ADOLFO\Projects\SPIKE-MCP"
$json = '{"mcpServers":{"spike":{"command":"cmd","args":["/c","npx","-y","@modelcontextprotocol/server-everything"],"env":{"SPIKE_VALUE":"${TRAMA_SPIKE_VALUE}"}}}}'
[System.IO.File]::WriteAllText("D:\USER\ADOLFO\Projects\SPIKE-MCP\.mcp.json", $json)
claude
```

Dentro de Claude Code:
1. Si pregunta si confías en la carpeta o en el servidor `spike` del proyecto, acepta.
2. Escribe `/mcp`. Anota si `spike` aparece **connected** o **failed**.
3. Escribe: `Usa la herramienta del servidor spike que imprime las variables de entorno y dime el valor exacto de SPIKE_VALUE.`
4. Anota la respuesta: `hola-spike-123`, `${TRAMA_SPIKE_VALUE}` literal, vacío u otro.
5. Sal con `/exit`.

## 4. Caso B — Claude Code CLI **sin** `cmd /c` (PowerShell)

```powershell
cd "D:\USER\ADOLFO\Projects\SPIKE-MCP"
$json = '{"mcpServers":{"spike":{"command":"npx","args":["-y","@modelcontextprotocol/server-everything"],"env":{"SPIKE_VALUE":"${TRAMA_SPIKE_VALUE}"}}}}'
[System.IO.File]::WriteAllText("D:\USER\ADOLFO\Projects\SPIKE-MCP\.mcp.json", $json)
claude
```

Dentro de Claude Code: `/mcp` y anota el estado de `spike` y cualquier aviso (se espera algo como "Windows requires 'cmd /c' wrapper"). Sal con `/exit`.

## 5. Caso C — App de escritorio de Claude, pestaña Code (PowerShell + app)

Vuelve a dejar el archivo del caso A:

```powershell
$json = '{"mcpServers":{"spike":{"command":"cmd","args":["/c","npx","-y","@modelcontextprotocol/server-everything"],"env":{"SPIKE_VALUE":"${TRAMA_SPIKE_VALUE}"}}}}'
[System.IO.File]::WriteAllText("D:\USER\ADOLFO\Projects\SPIKE-MCP\.mcp.json", $json)
```

Luego:
1. Abre la app de Claude desde el menú Inicio. Debe estar recién abierta, después del paso 2.
2. Ve a la pestaña **Code** y crea una sesión nueva eligiendo la carpeta `D:\USER\ADOLFO\Projects\SPIKE-MCP`, con **Worktree desactivado**.
3. Acepta el servidor `spike` si lo pide y escribe el mismo mensaje del caso A, paso 3.
4. Anota la respuesta y cierra la sesión.

## 6. Caso D — OpenCode, formato V2 (PowerShell)

```powershell
cd "D:\USER\ADOLFO\Projects\SPIKE-MCP"
$json = '{"$schema":"https://opencode.ai/config.json","mcp":{"servers":{"spike":{"type":"local","command":["npx","-y","@modelcontextprotocol/server-everything"],"environment":{"SPIKE_VALUE":"{env:TRAMA_SPIKE_VALUE}"}}}}}'
[System.IO.File]::WriteAllText("D:\USER\ADOLFO\Projects\SPIKE-MCP\opencode.json", $json)
opencode mcp list
opencode
```

1. Anota qué muestra `opencode mcp list` para `spike` (conectado, fallido o no aparece).
2. Dentro de OpenCode escribe el mismo mensaje del caso A, paso 3, y anota la respuesta. Sal con `Ctrl+C` o `/exit`.

**Solo si `spike` no aparece** (formato no reconocido), prueba el formato V1:

```powershell
$json = '{"$schema":"https://opencode.ai/config.json","mcp":{"spike":{"type":"local","command":["npx","-y","@modelcontextprotocol/server-everything"],"environment":{"SPIKE_VALUE":"{env:TRAMA_SPIKE_VALUE}"}}}}'
[System.IO.File]::WriteAllText("D:\USER\ADOLFO\Projects\SPIKE-MCP\opencode.json", $json)
opencode mcp list
```

**Solo si aparece pero falla al arrancar**, prueba con `cmd /c` en el formato que sí reconoció. Ejemplo con V2:

```powershell
$json = '{"$schema":"https://opencode.ai/config.json","mcp":{"servers":{"spike":{"type":"local","command":["cmd","/c","npx","-y","@modelcontextprotocol/server-everything"],"environment":{"SPIKE_VALUE":"{env:TRAMA_SPIKE_VALUE}"}}}}}'
[System.IO.File]::WriteAllText("D:\USER\ADOLFO\Projects\SPIKE-MCP\opencode.json", $json)
opencode mcp list
```

## 7. Limpieza (PowerShell)

```powershell
cd "D:\USER\ADOLFO\Projects"
Remove-Item -LiteralPath "D:\USER\ADOLFO\Projects\SPIKE-MCP" -Recurse -Force
[Environment]::SetEnvironmentVariable('TRAMA_SPIKE_VALUE', $null, 'User')
```

## 8. Resultados (copia esta tabla, rellénala y pégamela)

| Dato                                              | Resultado                                                                                                                                                                                                                                                                                                          |
| ------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| node                                              | v24.19.0                                                                                                                                                                                                                                                                                                           |
| npx                                               | 11.17.0                                                                                                                                                                                                                                                                                                            |
| claude (CLI)                                      | 2.1.268 (Claude Code)                                                                                                                                                                                                                                                                                              |
| opencode                                          | opencode v2.4.3                                                                                                                                                                                                                                                                                                    |
| A. CLI con `cmd /c`: estado en `/mcp`             | Conectado (Claude pudo invocar el servidor `spike`)                                                                                                                                                                                                                                                                |
| A. Valor de SPIKE_VALUE                           | hola-spike-123                                                                                                                                                                                                                                                                                                     |
| B. CLI sin `cmd /c`: estado y aviso               | Conectado (`✔ connected` en listado MCP de Claude)                                                                                                                                                                                                                                                                 |
| C. App de escritorio (Code): valor de SPIKE_VALUE | hola-spike-123                                                                                                                                                                                                                                                                                                     |
| D. OpenCode: formato que reconoció (V2 / V1)      | V2 (configuración MCP reconocida y servidor `spike` conectado)                                                                                                                                                                                                                                                     |
| D. OpenCode: ¿necesitó `cmd /c`?                  | No; aparece configurado y conectado ejecutando `npx -y @modelcontextprotocol/server-everything` directamente                                                                                                                                                                                                       |
| D. OpenCode: valor de SPIKE_VALUE                 | hola-spike-123                                                                                                                                                                                                                                                                                                     |
| Observaciones                                     | La expansión de `${TRAMA_SPIKE_VALUE}` funcionó correctamente. Claude y OpenCode recuperaron el mismo valor. Tanto Claude como OpenCode evidenciaron que el servidor expone variables de entorno sensibles.Claude mostró credenciales sin redacción y OpenCode indicó que solo algunas variables son enmascaradas. |
