# Adapter: OpenCode

- `opencode.json` → se enlaza a la raíz del repositorio.
- `plugins/` → plugins JS/TS propios de OpenCode.
- Skills, subagentes y comandos **no** van aquí: `AGT/scripts/link.ps1` expone `skills/`, `agents/`
  y `commands/` de esta instancia dentro de `.opencode/` en el repo.

## Variables
OpenCode solo lee **variables de entorno del sistema operativo**; no lee archivos de
configuración de tu aplicación. En Windows se definen con `setx NOMBRE "valor"` y hay que
reabrir la terminal. Se referencian como `{env:NOMBRE}`.

## MCP (plantilla, sin secretos)
```json
"mcp": {
  "<nombre>": {
    "type": "local",
    "command": ["npx", "-y", "<paquete>"],
    "environment": { "<VAR>": "{env:<VAR_DEL_SISTEMA>}" },
    "enabled": true
  }
}
```
Para un servidor remoto, `"type": "remote"` con `url` y `headers`.

Verifica en la documentación de tu versión los nombres de carpetas (`agents/` vs `agent/`) y de
las claves de configuración: cambian entre versiones.
