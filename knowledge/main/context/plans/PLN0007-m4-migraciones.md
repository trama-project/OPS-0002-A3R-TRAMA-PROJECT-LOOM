# PLN0007 — M4: migraciones y `project :migrate`

> **Estado:** aprobado (2026-11-30). Autor: Claude (diseño). Ejecuta: OpenCode (T3 Code), todas las tandas seguidas; revisa Claude al final.
> Base: `documents/spec/SPEC.md` 0.2.7 (§4, §6.1, §8, §9), `internal/migrate` (M1-A) y PLN0006 cerrado.
> Cada tanda cierra con `go vet ./...` (también `GOOS=windows`), `go test ./...`, `go build ./...` y `gofmt -l .` vacío, registro (changelog, `status.md`, §6 de este plan) y paso inmediato a la siguiente. Sin commit ni push del repo de Trama; pruebas en `t.TempDir()` con remotos bare locales por política inyectada; nada de red; nada que habilite `file://` en el binario.

## 1. Alcance

| Incluye | No incluye |
|---|---|
| Registros de migración por tipo de archivo y detección de migraciones pendientes | Cambiar el formato real de ningún archivo en v1 sin motivo |
| `project :migrate` con respaldo, restauración ante fallo y `--dry-run` | Migración de contenido (lo integra git) [H-11] |
| Regla para P-28 (migraciones concurrentes) | `--json` (M7, decisión de Adolfo) |
| Bloqueo de comandos con migraciones pendientes | |

## 2. Decisiones (cerradas)

| Tema | Decisión |
|---|---|
| Migraciones "reales" | No se inventan cambios de formato. Los registros de producción quedan **vacíos** en v1 (todos los tipos en `format` 1); la maquinaria completa se prueba con un registro de prueba inyectado (formatos 1→2→3 ficticios). La primera migración real se añadirá cuando un formato cambie. |
| Tipos | `state` (`.trama/state.json`), `manifest` (`loom/loom.json`), `knowledge` (`loom/knowledge/main/knowledge.json`), `pointer` (`.trama-loomref.json` de cada repo), `config` (global). Un registro por tipo, como tabla de datos. |
| Detección | Una función `migrate.Pending(root)` revisa los cinco tipos y devuelve, por archivo, `ok`, `pending (N→M)` o `newer`. |
| Bloqueo | Cualquier comando que escribe (`repo :*`, `agent :*`, `project :link/:unlink`, `loom :push/:pull`) con algo `pending` → `E_MIGRATE_PENDING` (lista de archivos) y sugiere `trama project :migrate`. Los de lectura (`project :status`, `:doctor`, `repo :list`, `agent :list`, `repo :check`) informan y no bloquean. `newer` sigue siendo `E_FORMAT_NEWER` en todos. |
| `project :migrate` — precondiciones [P-28] | Loom limpio (`E_LOOM_DIRTY`); `git fetch` del loom y, si el remoto tiene commits que el local no, `E_LOOM_BEHIND` (pide `loom :pull` primero: si otro miembro ya migró, el pull trae el formato nuevo y no hace falta migrar). Así dos miembros no migran a la vez sobre bases distintas; las migraciones son deterministas, de modo que dos migraciones sobre la misma base producen el mismo contenido. |
| Respaldo | Antes de tocar nada: `.trama/backup/<AAAAMMDD-HHMMSS>/` con copia de `state.json`, `loom.json`, `knowledge.json` y del pointer de cada repo (bajo `pointers/<repo>.json`). Se conservan los 5 respaldos más recientes; los más viejos se borran solo si son respaldos de Trama (carpeta con el patrón de nombre y un `manifest.json` del respaldo). |
| Orden y atomicidad | Migrar en memoria todos los archivos; si alguno falla (`E_MIGRATE_MISSING`, `E_MIGRATE_BROKEN`, validación), no se escribe nada. Escribir con `WriteJSON` atómico: state, manifest, knowledge; luego pointers por `guard` (commit acotado `chore(trama): migrate loom pointer` + trailer, push bajo candado). Si una escritura falla a mitad, restaurar desde el respaldo y reportar `E_MIGRATE_FAILED` con la ruta del respaldo. |
| Después | Re-materializar (lógica de `project :link`, sin clonar). Recordar `loom :push` para publicar manifest/knowledge migrados. |
| `--dry-run` | Muestra el plan (archivo, `N→M`) sin respaldo ni escritura. Exit 0. |
| Nada pendiente | Mensaje "up to date", sin respaldo, exit 0. |
| `config` | Se migra en memoria al cargarse y se escribe migrado solo cuando un comando lo guarda (`config :lang`); antes de esa escritura se deja `config.json.bak`. Nunca bloquea comandos. |
| Seguridad | `project :migrate` nunca escribe fuera de `.trama/`, `loom/` y los pointers vía `guard`. |

## 3. Tandas

- **T1 — Registros y detección.** Registros por tipo (producción vacía, inyectables), `migrate.Pending`, `E_MIGRATE_PENDING` en los comandos de escritura, reporte en `:status`/`:doctor`. Pruebas con registro de prueba: cada tipo pendiente, `newer`, comandos bloqueados y no bloqueados.
- **T2 — Respaldo y restauración.** Creación, retención de 5, borrado solo de respaldos propios, restauración completa. Pruebas: contenido exacto, retención, carpeta ajena intacta, restauración tras fallo simulado.
- **T3 — `project :migrate`.** Precondiciones P-28, migración en memoria, escritura atómica, pointers por `guard`, re-materialización, `--dry-run`, "up to date". Pruebas: migración completa 1→3, hueco, paso roto, loom sucio, loom atrasado, fallo de pointer con restauración, dry-run sin efectos, integridad de los repos (TreeHash).
- **T4 — `config`.** Migración en memoria, `.bak` antes de escribir. Pruebas.
- **T5 — Integración.** Prueba de punta a punta vía `cli.Run` con registro de prueba: dos miembros sobre el mismo loom; A migra y hace `loom :push`; B, con Trama "vieja" (registro sin la migración), recibe `E_FORMAT_NEWER` al hacer `loom :pull` sin tocar nada; B con registro nuevo hace `loom :pull` y no necesita migrar; intento de migrar con el loom atrasado da `E_LOOM_BEHIND`.
- **T6 — Cierre.** SPEC (§9 completa, P-28 resuelto en §16, códigos `E_MIGRATE_PENDING`/`E_MIGRATE_FAILED`, `--dry-run` en §6.1, §15 M4 ✅), nota de cierre, `status.md` a "M4 cerrado".

## 4. Pregunta abierta
- Ninguna al aprobar.
- Durante T5: el plan lista `loom :pull` entre los comandos bloqueados por migraciones pendientes, pero también pide que B (binario nuevo) reciba el loom migrado con `loom :pull` sin migrar antes. Bloquearlo produce un interbloqueo (pull bloqueado por pendiente; migrar deja el loom sucio; push falla por `E_LOOM_BEHIND`). Se optó por eximir `loom :pull` del bloqueo: valida los formatos remotos antes de tocar el árbol, exige el loom limpio y sigue fallando con `E_FORMAT_NEWER` en un binario viejo. Revisar si Adolfo prefiere otra salida.

## 6. Registro

| Fecha | Tanda | Resultado |
|---|---|---|
| 2026-11-30 | — | Plan aprobado; `--json` queda para M7 (Adolfo). |
| 2026-11-30 | T1 | `migrate.Pending`/`PendingProject` para state, manifest, knowledge, pointers y config; `Status Newer`; `E_MIGRATE_PENDING` con lista y `E_MIGRATE_FAILED`; bloqueo de `repo :*`, `agent :*`, `project :link/:unlink` y `loom :push/:pull`; avisos en `project :status` y findings en `:doctor`. `migrate.SetDefault` como costura de pruebas. Registros de producción vacíos. |
| 2026-11-30 | T2 | `ops.CreateBackup`/`RestoreBackup`: `.trama/backup/<AAAAMMDD-HHMMSS>/` con `state`, `loom`, `knowledge` y `pointers/<repo>.json`, `manifest.json` propio, retención de 5 y borrado solo de respaldos propios; restauración atómica y pointer por `guard`. Pruebas de contenido, retención, carpetas ajenas y restauración. |
| 2026-11-30 | T3 | `ops.MigrateProject` + `project :migrate [--dry-run]`: precondiciones (origin, loom limpio, fetch, `E_LOOM_BEHIND`), plan en memoria con `E_MIGRATE_MISSING`/`E_MIGRATE_BROKEN`, respaldo, escritura atómica de state/manifest/knowledge, pointers por `guard` con commit `chore(trama): migrate loom pointer` y push bajo candado, restauración y `E_MIGRATE_FAILED` ante fallo, re-materialización y recordatorio de `loom :push`; `--dry-run` sin efectos. Flag booleano en grammar. Pruebas 1→2, 1→3, hueco, roto, sucio, atrasado, fallo de pointer, dry-run, al día e integridad `TreeHash`. |
| 2026-11-30 | T4 | `config.Load` migra en memoria y `config.Save` deja `config.json.bak` antes de escribir; un formato mayor sigue siendo `E_FORMAT_NEWER` con la ruta. Pruebas de migración en memoria, `.bak` y formatos nuevos/inválidos. |
| 2026-11-30 | T5 | E2E `TestEndToEndM4` con dos miembros y loom bare: A migra y publica; B viejo recibe `E_FORMAT_NEWER` al hacer pull sin mover HEAD; B nuevo hace pull, no necesita migrar y A falla con `E_LOOM_BEHIND` si intenta migrar atrasado. Decisión: `loom :pull` queda exento del bloqueo `E_MIGRATE_PENDING`, porque es la vía para recibir el loom migrado y bloquearlo crea un interbloqueo con `E_LOOM_BEHIND`; el pull sigue validando formatos antes de tocar el árbol y exige loom limpio. |
| 2026-11-30 | T6 | SPEC 0.2.8: §9 reescrita (detección, bloqueo, P-28 resuelto, respaldo y retención, atomicidad y restauración, `--dry-run`, config), códigos `E_MIGRATE_PENDING`/`E_MIGRATE_FAILED`, `--dry-run` en §6.1, nota de seguridad en §12, §15 M4 ✅, P-28 resuelto en §16 y nota de cierre. `status.md` a M4 cerrado. |
