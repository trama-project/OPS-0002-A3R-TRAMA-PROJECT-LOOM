# Planes e instrucciones

| Prefijo | Qué es | Nombre |
|---|---|---|
| `PLN` | Plan de trabajo: qué se hace, en qué orden y cómo se verifica | `P-<CODIGO>-AGT-PLAN-PLN#### - <TEMA>-PLAN-<NN>-<DESCRIPCION>.md` |
| `INS` | Instrucción para un agente (traspaso de contexto, encargo puntual) | `P-<CODIGO>-AGT-PLAN-INS#### - <TEMA>-PLAN-<NN>-<DESCRIPCION>.md` |

`<TEMA>-PLAN-<NN>` agrupa los planes de un mismo frente (`LOGIN-PLAN-01`, `LOGIN-PLAN-02`…).

## Estructura de un plan
```markdown
# PLN#### — <Título>

> **Estado:** borrador | aprobado (AAAA-MM-DD) | cerrado (AAAA-MM-DD). Autor: <quién planifica>.
> Ejecuta: <agente>, por tandas. Cada tanda cierra con <verificación> en verde, revisión y registro
> (changelog del mes y `status.md`). Si algo del código contradice el plan, la tanda se detiene y se consulta.

## 1. Objetivo y alcance
| Incluye | No incluye |
|---|---|

## 2. Lugar en la arquitectura
## 3. Estructura (archivos y piezas nuevas o que cambian)
## 4. Decisiones (ninguna queda abierta; las duraderas van a ADR)
## 5. Contratos (endpoints, tipos, datos de referencia), si aplica
## 6. Tandas
### T1 — <nombre>
- Qué se hace, archivos, verificación de cierre.
## 7. Registro (fecha, tanda, resultado)
```

## Reglas
- Un plan aprobado no se reescribe: los cambios posteriores van como **nota fechada** al final.
- Quien ejecuta solo anota el registro; no cambia decisiones.
- Lo que el plan decide de forma duradera se pasa a un ADR antes de cerrarlo.
