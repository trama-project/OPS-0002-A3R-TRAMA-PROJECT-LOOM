# Adapter: OpenCode

Trama materializa un `opencode.json` en la raíz del repo (o del project) con `instructions` y la sección `mcp`. No lo edites en el repo; edita el loom.

- **Skills, comandos y subagentes:** Trama los materializa en `.opencode/skills/`, `.opencode/commands/` y `.opencode/agents/` (`mode: subagent`). No van dentro de este adaptador.
- **Plugins:** `plugins/` contiene plugins JS/TS propios de OpenCode.
- **MCP:** las definiciones de `knowledge/main/mcp/` se traducen a `mcp.servers` (V2) o `mcp` (V1). V2 usa `disabled` y `oauth.client_id`/`client_secret`; V1 usa `enabled` y conserva `clientId`/`clientSecret`. Las referencias son `{env:NAME}`.
- **Variables:** OpenCode lee variables del sistema operativo (`setx NOMBRE "valor"` en Windows y reabrir la terminal). Tras crear o cambiar una, reabre el agente; en OpenCode 2.x detén su servicio en segundo plano o reinicia el equipo. Usa contraseñas alfanuméricas: no se ha descartado que `$`, `{`, `}` o `%` fallen en `{env:}`.
- **Permisos:** se recomienda `permission bash: ask` y un usuario de base de datos de solo lectura por MCP. El propio agente puede leer las variables del entorno. El loom puede definir `permission` en `adapters/opencode/opencode.json` (solo esa clave); Trama lo fusiona en el `opencode.json` generado. Cualquier otra clave del adaptador se ignora con `W_ADAPTER_KEY_IGNORED`.
- **Versiones:** los nombres de carpetas (`agents/` vs `agent/`) y algunas claves cambian entre versiones; verifica la documentación de la instalada. Trama escribe V2 para 2.x/desconocida y V1 para 1.x.
- **Reglas:** no escribas secretos en el loom; usa solo nombres de variables. No ejecutes `git commit`/`push` sin pedirlo.
