# Convenciones

- Go idiomático: `gofmt` obligatorio, `go vet` limpio, errores como valores (nada de `panic` para flujo normal).
- Solo biblioteca estándar. Agregar una dependencia exige consultarlo.
- **Inglés** en identificadores, comentarios, nombres de archivo y mensajes. Esta capa de contexto sigue en español.
- Textos al usuario solo por clave de diccionario. Códigos de error estables: `E_<AREA>_<CAUSE>` en mayúsculas; clave `error.<area>.<cause>` en minúsculas.
- Tests: un `_test.go` por archivo, tablas de casos cuando haya varios, `t.TempDir()` para el disco; las aserciones van sobre claves y códigos. Sin red ni ejecución de servidores MCP.
- Git: el agente no hace commit ni push. Mensajes de commit sugeridos en inglés, imperativo, una línea.
- Contexto: planes `context/plans/<ID>-<slug>.md`, decisiones `context/decisions/ADR####-<slug>.md`, changelog `context/changelog/YYYY-MM.md`. Sin el prefijo ``; slug en minúsculas con guiones.
- Un dato, un lugar: los nombres y rutas van en `context/environment.md`; las reglas estructurales, en `context/architecture.md`.
- Nada de secretos en el loom: solo nombres de variables y referencias `${NAME}`.
