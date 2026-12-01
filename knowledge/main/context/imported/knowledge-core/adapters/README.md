# adapters/ — Lo específico de cada herramienta

El contenido de `AGENTS.md`, `context/` y `skills/` es agnóstico: cualquier agente puede leerlo.
Lo que NO es portable vive aquí:

- **Configuración** (modelo, permisos, servidores MCP): cada herramienta usa su propio archivo
  y su propia sintaxis.
- **Plugins** o extensiones propias de esa herramienta.
- **Archivos puente**, como un `CLAUDE.md` que solo importa `AGENTS.md`.

Una carpeta por herramienta, sin punto: el punto solo importa en la raíz del repositorio, que
es donde cada agente busca (`.opencode/`, `.claude/`, `.clinerules`…).

## Agregar una herramienta nueva
1. Crea `adapters/<herramienta>/` con su archivo de configuración.
2. Agrega su bloque de enlaces a `AGT/scripts/link.ps1` (función `Connect-Repository`).
3. Documenta en `../context/agents-layer.md` qué quedó conectado.

No dupliques contenido: si algo sirve para varios agentes, va fuera de `adapters/`.

## Ojo con las variables
Cada herramienta lee las variables de un sitio distinto (entorno del sistema, su propio archivo,
la configuración de la extensión). Comprueba cuál antes de asumir que hereda las de tu proyecto.
