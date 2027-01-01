# ADR0003: Convención de versiones

- **Estado:** Aceptada
- **Fecha:** 2026-12-02

## Contexto

El proyecto publica Trama con etiquetas `vN.x.x` y necesita una regla estable para
decidir qué número sube cada cambio antes de etiquetar. La regla no puede depender
del tamaño del diff ni del número de archivos: depende de si el cambio altera la
forma general del producto o solo un flujo.

Los formatos de los archivos (`format: N` de `loom.json`, `knowledge.json`,
pointer, `state.json` y MCP) tienen su propio ciclo de vida y sus migraciones; no
deben confundirse con la versión de la herramienta.

## Opciones consideradas

1. **SemVer clásico** (mayor por incompatibilidad, menor por funcionalidad):
   encaja mal con un producto en el que la compatibilidad la garantiza el
   `format`, no la versión.
2. **Convención por alcance estructural** (elegida): el número mayor mide cambios
   de forma, el menor cambios puntuales de estructura y el parche arreglos.
3. **Versión por fecha o por hito interno:** no comunica nada al usuario y no
   permite comparar instalaciones.

## Decisión

- **vN.x.x — cambios estructurales:** muchos cambios grandes que afectan varios
  tópicos principales de Trama. Ejemplos: Trama implementa orquestadores, usa
  consola propia, gestiona herramientas de git a nivel avanzado o adquiere
  comportamiento tipo harness.
- **vx.N.x — cambios puntuales de estructura:** orientados a un solo flujo o
  funcionamiento, integración puntual de herramientas o extensiones a la
  arquitectura existente. Ejemplos: nuevos adaptadores para agentes, soporte para
  otros tipos de skills.
- **vx.x.N — arreglos:** bugs, pruebas, cambios pequeños de archivos, comandos
  puntuales que extienden los existentes y pendientes pequeños no incluidos en
  otras tandas.

Los formatos `format: N` siguen siendo independientes de la versión de la
herramienta, y todo cambio de formato lleva su migración.

## Consecuencias

- Antes de etiquetar basta con clasificar el alcance del cambio: estructura
  general, flujo puntual o arreglo.
- La versión no promete compatibilidad; la promesa está en `format` y en las
  migraciones.
- Un cambio pequeño de comportamiento que amplía un comando existente es parche,
  aunque toque varios archivos.
- Cambiar la regla exige una enmienda a este ADR.

## Enmiendas

**[V1] 2026-12-31 — Formatos por familia y versión (ADR0006).** Donde este ADR dice
`format: N`, desde la 2.0.0 el formato es un texto `<familia>-<versión>` (p. ej.
`cherenkov-1`). Los formatos 1 y 2 se muestran `-1` y `-2`. El formato sigue siendo
independiente de la versión de la herramienta y todo cambio de formato lleva su migración.
La convención de versiones `vN.x.x` no cambia.
