# ADR0002: Estrategia de materialización por driver

- **Estado:** Aceptado
- **Fecha:** 2026-11-29

## Contexto
El conocimiento vive en el loom; cada repo de código solo recibe un pointer. Los agentes deben ver instrucciones y skills sin que esos archivos se comiteen. En Windows, los symlinks de archivo exigen administrador o Modo Desarrollador; las junctions de directorio no. Claude Code y OpenCode usan mecanismos distintos (`CLAUDE.md` con `@import` y `.claude/skills`; `opencode.json` con `instructions` y `.opencode/skills`). Hay bugs documentados de Claude Code con skills enlazadas: la app de escritorio salta entradas que son enlaces y algunas actualizaciones borraron skills enlazadas a nivel de usuario. M0 midió el comportamiento real (S2/S3).

## Opciones consideradas
1. **Copiar todo:** funciona siempre, pero duplica y puede divergir; exige hash para detectar ediciones locales.
2. **Enlazar todo:** actualización en vivo, pero los symlinks de archivo necesitan permisos en Windows y no todos los agentes siguen todos los enlaces.
3. **Referenciar todo:** sin duplicación, pero solo donde el agente admite imports o rutas configurables.
4. **Híbrido por driver con respaldo `copy`** (elegida).

## Decisión
Cada driver declara rutas por modo, una estrategia preferida por pieza y la cadena de respaldo `preferida → siguiente → copy`, informando cada caída.
- **Claude Code:** instrucciones por `reference` (`CLAUDE.md` con `@import`; los espacios se escapan con `\`; Claude Code pide aprobar imports externos la primera vez). **Skills por `copy` por defecto**, con `link` (junction) como opción explícita. Motivo: S2b pasó con la CLI, pero no se probó la app de escritorio, que tiene bugs conocidos con entradas enlazadas.
- **OpenCode:** instrucciones por `reference` (`opencode.json` → `instructions`), o `copy` de `AGENTS.md` si el repo ya comitea su propio `opencode.json`. Skills por `link` (junction) con respaldo `copy`.
- **Retirada:** se elimina el enlace o la junction, nunca se sigue hasta su destino. Las copias se regeneran en `:link` y `loom :pull`, con hash para avisar (no pisar) ediciones locales.

## Consecuencias
- **Se gana:** instrucciones sin duplicación; skills de OpenCode en vivo; nada exige administrador ni Modo Desarrollador; `copy` siempre funciona; retirada segura.
- **Se paga:** código y rutas por driver; el diálogo de aprobación de imports en Claude Code; escapado de espacios; OpenCode puede ver la misma skill dos veces porque también lee `.claude/skills` (H-47); el comportamiento puede cambiar con versiones futuras de los agentes.
- **Pendiente:** implementar en M2; probar junctions con la app de escritorio de Claude Code antes de considerar `link` por defecto; revalidar con versiones nuevas (`project :doctor`).
- **Evidencia:** `documents/spikes/M0-RESULTADOS.md`, 2026-11-29, Windows: S2a OpenCode v2.4.1 junction ✓; S2b Claude Code 2.1.268 junction ✓; S2c copia ✓; S3a `@import` relativo fuera del repo ✓; S3b con espacio escapado ✓; S3c `instructions` de OpenCode fuera del repo ✓. El `-Clean` de los montajes retiró las junctions sin borrar sus destinos.

## Enmienda 2026-11-30 (P-31)

El spike P-31 probó la app de escritorio de Claude (6.28899.6, Windows 26H2 build 26300.9974) con una skill en `.claude/skills/` a través de un junction: la app la descubre y la invoca cuando la sesión **no** usa Worktree. Resultado en `documents/spikes/M2-P31.md`.

**Cambio:** las skills de Claude Code usan **`link` por defecto** (junction en Windows, symlink relativo en Linux) con respaldo `copy`, igual que OpenCode. Esto reemplaza el bullet de Claude Code de la decisión original; el resto del ADR sigue vigente.

**Límite (H-51):** en modo Worktree la app crea un git worktree en `<repo>/.claude/worktrees/<nombre>` que solo trae lo versionado, así que ninguna materialización de Trama (link, copy, `CLAUDE.md`, `opencode.json`) llega a esa sesión. Queda pendiente para cuando Trama esté más desarrollado (posible vía `.worktreeinclude`, sin investigar); no se implementa nada ahora.
