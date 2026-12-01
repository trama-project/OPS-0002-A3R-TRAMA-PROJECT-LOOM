# PLN0011 — 1.0.1: ajustes de la primera migración real

> **Estado:** aprobado (2026-12-01). Autor: Claude (diseño). Ejecuta: OpenCode (T3 Code), todas las tandas seguidas; revisa Claude al final.
> Origen: migración del propio repo de Trama al proyecto `D:\USER\ADOLFO\Projects\TRAMA-PROJECT` con Trama 1.0.0.
> **Repo de trabajo:** el clon nuevo `D:\USER\ADOLFO\Projects\TRAMA-PROJECT\repos\OPS-0001-A3R-TRAMA-PROJECT-COR` (ya tiene el commit del puntero). Registro de este plan, changelog y status en el loom nuevo: `D:\USER\ADOLFO\Projects\TRAMA-PROJECT\loom\knowledge\main\context\`.
> Reglas de siempre: sin commit, tag ni push (ni del repo ni del loom); pruebas en `t.TempDir()` sin red; nada que habilite `file://` en el binario. Cada tanda cierra con `go vet ./...` (también `GOOS=windows`), `go test ./...`, `go build ./...`, `gofmt -l .` vacío y registro.

## 1. Alcance

| Incluye | No incluye |
|---|---|
| `name` por defecto en comandos y subagentes canónicos | MCP (se formula aparte) |
| Ignorar `README.md` en `commands/` y `agents/` | Cambios de formato |
| Aviso del instalador si otro `trama` va antes en el PATH | |
| Reescribir `getting-started.md` (en/es) | |

## 2. Decisiones (cerradas)

| Tema | Decisión |
|---|---|
| `name` por defecto | En `internal/canonical`, si el frontmatter no trae `name`, se usa el nombre del archivo sin `.md`; debe cumplir `format.SafeName`, si no → `W_CANONICAL_INVALID` como hoy. `description` sigue siendo obligatoria. Un `name` explícito distinto del nombre de archivo se respeta como hoy. |
| README | `README.md` (sin distinguir mayúsculas) dentro de `commands/` y `agents/` (y de sus overrides en `adapters/<agente>/`) se ignora en silencio: ni aviso ni materialización. |
| Instalador | Tras instalar, `install.ps1` busca `Get-Command trama -All -CommandType Application`; si la primera coincidencia no es el binario recién instalado, avisa con su ruta y explica que tiene prioridad en el PATH y que hay que quitarlo o reordenar el PATH. No borra nada. `install.sh` hace lo mismo con `command -v trama`. Mensaje en inglés, como el resto del instalador. Prueba en CI: un `trama` falso antes en el PATH produce el aviso. |
| `getting-started.md` | Reescribir en `docs/en/` y `docs/es/`: paso para crear el repo del loom **vacío** en GitHub; cada bloque rotulado como PowerShell o bash con los dos sistemas cuando difieren; modificadores **antes** del argumento (`trama project :join --dir "." "<url>"`); modo por defecto `repo` (`trama agent :add "claude"`), y `--mode project` solo como variante explicada; nota de Worktree de Claude (H-51); migración desde v0 enlazada. Las pruebas de documentación siguen pasando. |
| Versión | `CHANGELOG.md` con sección `[1.0.1] - unreleased` (Fixed/Changed); SPEC 0.3.1 (§7.5 `name` por defecto y README, §14 aviso del instalador). La SPEC vive ahora en `loom/documents/docs/SPEC.md` del proyecto nuevo. |

## 3. Tandas

- **T1 — Canónicos.** `name` por defecto y README ignorado, con pruebas (sin `name`, nombre inseguro, README en commands/agents/overrides, `name` explícito).
- **T2 — Instaladores.** Aviso de PATH en ambos scripts y prueba en el job de CI.
- **T3 — Documentación y cierre.** `getting-started.md` en/es, CHANGELOG, SPEC 0.3.1, registro, `status.md` a "1.0.1 lista para publicar" y los pasos de publicación (sin ejecutarlos).

## 4. Preguntas abiertas
- Ninguna al aprobar.
- T1: el subagente real `subagent_reviewer.md` usa `permission` anidado dentro de `opencode:`. El plan no lo mencionaba; para que el archivo canónico sea válido y OpenCode conserve `mode`/`permission`, se admite **un** bloque anidado dentro de los mapas de agente (claves internas `permission.edit`, etc.). Cualquier anidamiento mayor sigue siendo `W_CANONICAL_INVALID`.

## 6. Registro

| Fecha | Tanda | Resultado |
|---|---|---|
| 2026-12-01 | — | Plan aprobado. |
| 2026-12-01 | T1 | `name` por defecto desde el archivo (validado con `SafeName`), `README.md` ignorado en `commands/`/`agents/` y overrides, y un bloque anidado permitido en mapas de agente (`permission`). Pruebas: sin `name`, nombre explícito inseguro, README, name explícito y anidado. |
| 2026-12-01 | T2 | Aviso de PATH en `install.sh` y `install.ps1` cuando otro `trama` va antes; no borra nada. Job de CI con un `trama` falso anterior en Linux, pwsh y Windows PowerShell 5.1. Prueba local con 5.1 y sh. |
| 2026-12-01 | T3 | `getting-started.md` en/es reescrito (loom vacío, shell rotulado, modificadores antes del argumento, modo `repo` por defecto, H-51, enlace a migración), `CHANGELOG` 1.0.1, SPEC 0.3.1, registro y `status.md` a 1.0.1 lista para publicar. |
