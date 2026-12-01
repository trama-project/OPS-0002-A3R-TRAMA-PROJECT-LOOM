# Adapter: Claude Code / Claude Desktop

- `CLAUDE.md` importa `AGENTS.md` para no duplicar contenido. Se enlaza a la raíz del repo.
- Las skills se exponen en `.claude/skills` (`AGT/scripts/link.ps1 … -Agents opencode,claude`).
- Los servidores MCP de la app de escritorio se declaran en su propio
  `claude_desktop_config.json`, con la forma `mcpServers` (`command`, `args`, `env`).
  **La app no expande `{env:...}`**: los valores van literales, así que evita poner ahí
  credenciales de roles con permisos de escritura.
