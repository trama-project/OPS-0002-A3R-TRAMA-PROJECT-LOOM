# Adapter: Claude Code / Claude Desktop

Trama materializa un `CLAUDE.md` en la raíz del repo (o del project) que importa `AGENTS.md` y este adaptador. No lo edites en el repo; edita el loom.

- **Skills:** Trama las expone en `.claude/skills/` (link con respaldo `copy`).
- **Comandos y subagentes:** se traducen a `.claude/commands/` y `.claude/agents/`.
- **MCP:** las definiciones de `knowledge/main/mcp/` se traducen a `.mcp.json`; los valores son referencias `${NAME}` y cada miembro define sus variables. En Windows, un comando local que resuelve a `.cmd`/`.bat` (`npx`, `pnpm`, `yarn`) se envuelve como `cmd /c`.
- **App de escritorio:** usa su propio `claude_desktop_config.json` con `mcpServers` (`command`, `args`, `env`). No interpreta la sintaxis `{env:...}` de OpenCode; no pongas ahí credenciales de escritura literales.
- **Confianza:** la primera vez que un servidor local aparece en la máquina, Claude/Trama pide aprobación; el comando puede leer todas las variables de entorno del usuario.
- **Permisos:** `adapters/claude/settings.json` con solo la clave `permissions` se materializa como `.claude/settings.json` (repo o proyecto). Cualquier otra clave se ignora con `W_ADAPTER_KEY_IGNORED`; `settings.local.json` nunca se toca.
- **Reglas:** no escribas secretos en el loom; usa solo nombres de variables. No ejecutes `git commit`/`push` sin pedirlo.
