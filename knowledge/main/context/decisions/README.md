# Decisiones (ADR)

Un archivo por decisión: `P-<CODIGO>-AGT-DECI-ADR#### - <TITULO-CORTO>.md` (norma de nombres en
`../agents-layer.md`). Estructura:

```markdown
# ADR####: <Título>

- **Estado:** Propuesto | Aceptado | Reemplazado por ADR####
- **Fecha:** AAAA-MM-DD

## Contexto
## Opciones consideradas
## Decisión
## Consecuencias
```

**Qué merece un ADR:** una elección con alternativas reales y consecuencias duraderas (un motor, una
separación de módulos, un cambio de tipo de dato masivo, un modelo de permisos). No lo merece lo que
es obvio o reversible en minutos.

## Enmiendas
- **Corrección parcial:** archivo aparte, con el mismo código y título más el sufijo de versión:
  `P-<CODIGO>-AGT-DECI-ADR#### - <TITULO-CORTO> [V<n>].md`. El original es la versión 1 y no lleva
  sufijo; la primera enmienda es `[V2]`.
- **Contenido:** solo la corrección (qué texto corrige, la corrección y el motivo). No repite el ADR.
- **Cambio de la decisión entera:** ADR nuevo con número nuevo; el anterior se marca
  "Reemplazado por ADR####".

**Cómo leer un ADR.** Antes de aplicar `ADR####`, busca sus enmiendas (`* ADR#### - * [V*].md`) o mira
la columna "Enmiendas" del índice. Lee el original y después las enmiendas en orden ascendente: cada
una se suma y refina a las anteriores. Si dos se contradicen, manda la `[V<n>]` con `n` mayor.

## Índice

| ADR | Título | Estado | Enmiendas |
|---|---|---|---|
| ADR0001 | Go como lenguaje y binario único | Aceptado | — |
| ADR0002 | Estrategia de materialización por driver | Aceptado | — |
