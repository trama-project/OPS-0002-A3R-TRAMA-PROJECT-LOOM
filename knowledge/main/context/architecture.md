# Arquitectura (objetivo de M0)

| Ruta | Contenido |
|---|---|
| `cmd/trama/` | `main.go`: llama a `cli.Run(args, stdout, stderr) int` y sale con ese código. Nada más |
| `internal/cli/` | Despacho de comandos. Único paquete que escribe en la salida |
| `internal/i18n/` | Diccionarios `en` y `es`, `T(key, params)`, `ResolveLang(...)` |
| `internal/failure/` | Errores con código estable (`E_<AREA>_<CAUSE>`), clave y parámetros |
| `internal/version/` | `Version`, inyectada con `-ldflags "-X …"` (`dev` por defecto) |
| `spikes/` | Código temporal de pruebas técnicas; se elimina al cerrar M0 |

## Reglas
- `internal/*` no imprime ni llama a `os.Exit`; devuelve valores o `*failure.Error`. `cli` traduce y fija el código de salida.
- Ningún paquete de `internal/` importa `internal/cli`.
- Idioma: `--lang`, luego `TRAMA_LANG`, luego config global (M1), luego `en`. Una clave que falta cae a `en`; si falta en `en`, se devuelve la clave.
- Códigos de salida: 0 éxito, 2 error de uso, 1 cualquier otro error.
- Los paquetes de M1 en adelante (gramática, formatos, protección de repos, drivers) siguen `../../DOC/docs/SPEC.md`.
