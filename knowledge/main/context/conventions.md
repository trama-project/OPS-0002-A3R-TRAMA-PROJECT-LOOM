# Convenciones

- Go idiomático: `gofmt` obligatorio, `go vet` limpio, errores como valores (nada de `panic` para flujo normal).
- Solo biblioteca estándar. Agregar una dependencia exige consultarlo.
- **Inglés** en identificadores, comentarios, nombres de archivo y mensajes. Esta capa de contexto sigue en español.
- Textos al usuario solo por clave de diccionario. Códigos de error estables: `E_<AREA>_<CAUSE>` en mayúsculas; clave `error.<area>.<cause>` en minúsculas.
- Tests: un `_test.go` por archivo, tablas de casos cuando haya varios, `t.TempDir()` para el disco; las aserciones van sobre claves y códigos. Sin red ni ejecución de servidores MCP.
- Tests: ningún literal con forma de token real (se arma partido, en dos cadenas), y toda prueba que lance `powershell.exe` quita el `PSModulePath` heredado. Vale para las órdenes futuras.
- Git: el agente no hace commit ni push. Mensajes de commit sugeridos en inglés, imperativo, una línea.
- **Comandos y ayuda (ADR0004):** toda acción o modificador nuevo exige `ValueKind` en `grammar.Commands` (coherente con el tipo de valor), ayuda larga, explicación de cada modificador, dos o más ejemplos y comandos relacionados en `en` y `es`. Un test recorre `grammar.Commands` y falla si falta alguna clave o tipo en cualquiera de los dos idiomas. Cada script de autocompletado tiene una prueba de comportamiento en su shell (omitida si la shell no está instalada); los cambios en los scripts se validan contra ella, no solo por contenido.
- **Versiones:** rige `ADR0003-convencion-de-versiones.md`. `vN.x.x` para cambios estructurales que afectan varios tópicos principales; `vx.N.x` para cambios puntuales de estructura (un flujo, un adaptador, una extensión); `vx.x.N` para arreglos, pruebas y pendientes pequeños. Los `format: N` son independientes de la versión y todo cambio de formato lleva su migración.
- **Nombres de comandos y subagentes:** prefijo por tipo, en minúsculas con guiones: `cmd-<verbo>-<objeto>` para comandos y `agt-<rol>` para subagentes. Ejemplos: `cmd-analyze-project`, `cmd-create-new-adr`, `agt-reviewer`.
- Contexto: planes `context/plans/<ID>-<slug>.md`, decisiones `context/decisions/ADR####-<slug>.md`, changelog `context/changelog/YYYY-MM.md`. Sin prefijos heredados de la instancia v0 (como `P-TRAMA-AGT`); slug en minúsculas con guiones.
- Un dato, un lugar: los nombres y rutas van en `context/environment.md`; las reglas estructurales, en `context/architecture.md`.
- Nada de secretos en el loom: solo nombres de variables y referencias `${NAME}`.
