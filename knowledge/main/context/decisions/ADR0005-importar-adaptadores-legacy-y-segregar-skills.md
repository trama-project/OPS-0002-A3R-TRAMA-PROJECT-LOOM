# ADR0005: Importar adaptadores legacy a la capa y segregar skills

- **Estado:** Propuesto
- **Fecha:** 2026-12-18

## Contexto

La primera adopción de Trama en un proyecto con una instancia v0.0.0 mostró dos huecos:

- `knowledge :import` solo lee los MCP de la raíz del origen. El
  `adapters/opencode/opencode.json` de v0.0.0 se copia a `context/imported/` sin su
  sección `mcp`, y los servidores se pierden sin un aviso que lo diga. Hubo que
  importarlos desde carpetas temporales, lo que dejó copias del mismo archivo y el
  mismo servidor en `main` y en una capa. Los `permission` se pasaron a mano.
- `project :new` crea `main` con `"skills": ["*"]`. Como la selección es la unión de
  las capas, asignar skills a una capa no restringe nada mientras `main` tenga `"*"`.
  Solo `project :doctor` lo avisa (`W_KNOWLEDGE_SKILLS_ALL`), y no existe un comando
  para corregirlo.

Además, si dos archivos del mismo origen definen un servidor con el mismo nombre y
distinto contenido, los dos se planean hacia el mismo destino y gana el último sin aviso.

## Opciones consideradas

**Adaptadores legacy**

1. **Documentar el rodeo:** sin código, pero repite los duplicados y el trabajo manual.
2. **Dejarlo a `/cmd-trama-normalize`:** un agente movería los permisos, pero los MCP ya
   se habrían descartado y el resultado no sería determinista.
3. **Que el importador los traduzca a la capa destino** (elegida): determinista y con
   `--dry-run`. Cuesta más casos de conflicto en el importador.

**Skills**

1. **Cambiar el valor inicial de `main` a `[]`:** en un proyecto de una sola capa, las
   skills dejarían de llegar a los agentes hasta seleccionarlas.
2. **Que el importador edite `main` solo:** quitaría skills a repos que hoy las reciben,
   sin que nadie lo pidiera.
3. **Avisar cuando se asigna y ofrecer un comando explícito** (elegida).

## Decisión

1. `knowledge :import --from path` de una instancia v0.0.0 lee también los MCP de sus
   adaptadores, los escribe en `knowledge/<capa>/mcp/` con las mismas reglas de
   referencias y escribe `permission` en
   `knowledge/<capa>/adapters/opencode/opencode.json`. Nunca sobrescribe; lo distinto es
   un conflicto y lo idéntico se omite. Un servidor idéntico al de `main` no se repite en
   la capa.
2. Los permisos importados quedan activos, igual que hoy ocurre con
   `adapters/claude/settings.json`, y la importación lo avisa.
3. Al asignar skills o repos a una capa con `main` en `"*"`, Trama avisa. El comando nuevo
   `skill :segregate` cambia `"*"` por las skills del pool que ninguna capa selecciona.

## Consecuencias

- Se adopta una instancia v0.0.0 con una importación por capa, sin carpetas temporales.
- Un `permission` permisivo del origen entra en vigor al importar. Se mitiga con
  `--dry-run` y el aviso; revisarlo sigue siendo tarea del usuario.
- `skill :segregate` puede quitar skills a un repo que solo las recibía por `"*"`. Por eso
  es explícito, tiene `--dry-run` y lista qué deja de recibir cada repo.
- Los formatos no cambian y no hay migración.

## Enmiendas
