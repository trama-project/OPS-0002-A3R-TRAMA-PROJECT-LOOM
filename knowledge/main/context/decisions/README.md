# Decisiones (ADR)

Registro de las decisiones de arquitectura de todo el proyecto. Las decisiones no
pertenecen a una capa de conocimiento: viven siempre aquí.

## Reglas

- **Formato:** la plantilla `../../templates/ADR.md` (Contexto, Opciones
  consideradas, Decisión, Consecuencias, Enmiendas). Se escriben en español.
- **Nombre:** `ADR####-<slug>.md`, con número de cuatro dígitos y slug en
  minúsculas con guiones.
- **Numeración:** el siguiente número libre; los números no se reutilizan, aunque
  una decisión se reemplace.
- **Estado:** `Propuesto`, `Aceptado` o `Reemplazado por ADR####`.
- **Cambios:** si una decisión corrige o precisa parte de un ADR existente, se
  agrega una enmienda `[V<n>]` con fecha y motivo en su sección «Enmiendas». Si la
  cambia de fondo, se crea un ADR nuevo y el anterior pasa a `Reemplazado por`.
- **Índice:** cada ADR nuevo o enmienda se anota en la tabla de abajo.

## Índice

| ADR | Título | Estado | Fecha |
|---|---|---|---|
| [ADR0001](ADR0001-go-como-lenguaje-y-binario-unico.md) | Go como lenguaje y binario único | Aceptado | 2026-11-29 |
| [ADR0002](ADR0002-materializacion-por-driver.md) | Estrategia de materialización por driver | Aceptado | 2026-11-29 |
| [ADR0003](ADR0003-convencion-de-versiones.md) | Convención de versiones | Aceptada | 2026-12-02 |
| [ADR0003](ADR0003-convencion-de-versiones.md) [V1] | Enmienda V1: formatos por familia y versión | Aceptada | 2026-12-31 |
| [ADR0004](ADR0004-autocompletado-y-ayuda-de-la-cli.md) | Autocompletado con tab y ayuda detallada de la CLI | Aceptado | 2026-12-18 |
| [ADR0004](ADR0004-autocompletado-y-ayuda-de-la-cli.md) [V1] | Enmienda V1: corrección del autocompletado y pruebas de comportamiento | Aceptada | 2026-12-18 |
| [ADR0004](ADR0004-autocompletado-y-ayuda-de-la-cli.md) [V2] | Enmienda V2: el instalador activa el autocompletado con consentimiento | Aceptada | 2026-12-18 |
| [ADR0004](ADR0004-autocompletado-y-ayuda-de-la-cli.md) [V3] | Enmienda V3: precisiones de la revisión R1 de PLN0021 | Aceptada | 2026-12-18 |
| [ADR0005](ADR0005-importar-adaptadores-legacy-y-segregar-skills.md) | Importar adaptadores legacy a la capa y segregar skills | Aceptado | 2026-12-18 |
| [ADR0006](ADR0006-familias-de-formato-migracion-instaladores-y-mcp-add.md) | Trama 2.0.0: familias de formato, cadena de migración, instaladores y `mcp :add` | Aceptado | 2026-12-31 |
| [ADR0006](ADR0006-familias-de-formato-migracion-instaladores-y-mcp-add.md) [V1] | Enmienda V1: desde la 2.1.0, una familia desconocida en un proyecto solo avisa al leer | Aceptada | 2026-12-31 |
| [ADR0007](ADR0007-trama-2-1-0-consola-secretos-y-familias-desconocidas.md) | Trama 2.1.0: consola, secretos, `mcp :show` y familias desconocidas | Aceptado | 2026-12-31 |
