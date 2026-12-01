# Convenciones

- Go idiomático: `gofmt` obligatorio, `go vet` limpio, errores como valores (nada de `panic` para flujo normal).
- Solo biblioteca estándar. Agregar una dependencia exige consultarlo.
- **Inglés** en identificadores, comentarios, nombres de archivo y mensajes. Esta capa de contexto sigue en español.
- Textos al usuario solo por clave de diccionario. Códigos de error estables: `E_<AREA>_<CAUSE>` en mayúsculas; clave `error.<area>.<cause>` en minúsculas.
- Tests: un `_test.go` por archivo, tablas de casos cuando haya varios, `t.TempDir()` para el disco; las aserciones van sobre claves y códigos.
- Git: el agente no hace commit ni push. Mensajes de commit sugeridos en inglés, imperativo, una línea.
- Archivos numerados y registro de cambios: norma en `.agents/agents-layer.md`.
