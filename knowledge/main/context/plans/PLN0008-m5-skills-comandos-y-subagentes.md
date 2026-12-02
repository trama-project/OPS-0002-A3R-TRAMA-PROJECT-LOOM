# PLN0008 — M5: skills, comandos y subagentes canónicos

> **Estado:** aprobado (2026-11-30). Autor: Claude (diseño). Ejecuta: OpenCode (T3 Code), todas las tandas seguidas; revisa Claude al final.
> Base: `documents/spec/SPEC.md` 0.2.8 (§4.1, §4.2, §6.5, §7.4, §7.5, §8, §12) y PLN0007 cerrado.
> Cada tanda cierra con `go vet ./...` (también `GOOS=windows`), `go test ./...`, `go build ./...` y `gofmt -l .` vacío, registro (changelog, `status.md`, §6 de este plan) y paso inmediato a la siguiente. Sin commit ni push del repo de Trama; pruebas en `t.TempDir()` con remotos bare locales por política inyectada; nada de red; nada que habilite `file://` en el binario.

## 1. Alcance

| Incluye | No incluye |
|---|---|
| Acelerar las pruebas (CI tarda 5 min; `internal/ops` 187 s) | Actualizar una skill a otra versión (`skill :update`, futuro) |
| `skill :add` (`--from git\|path`), `skill :list`, `skill :remove` | Segregación en varios knowledge (futuro) |
| Comandos y subagentes canónicos traducidos por driver, con overrides | Drivers nuevos (Codex, Gemini) |

## 2. Decisiones (cerradas)

| Tema | Decisión |
|---|---|
| Velocidad de pruebas | Meta en CI: `internal/ops` < 60 s y `internal/cli` < 30 s, **sin quitar casos**. Técnicas: `t.Parallel()` donde no haya estado compartido; fixtures (repo y remoto bare de base) creados una vez con `sync.Once` por paquete y copiados por prueba (copia de carpeta en vez de rehacer historial con git); `-c gc.auto=0` y `-c maintenance.auto=false` en los repos de prueba; unir pruebas de punta a punta que repitan el mismo arranque. Informar tiempos antes/después por paquete. |
| `skill :add --from git` (default) | `<origin>` es la URL (validada con `urlnorm`). Modificadores nuevos `--path "<subcarpeta>"` (default raíz) y `--ref "<rama\|tag\|sha>"` (default: rama por defecto del remoto). Clona en `.trama/tmp/<aleatorio>` (no en el loom), resuelve `--ref` a un SHA, copia la carpeta indicada a `loom/skills/<id>/` y borra el temporal. |
| `skill :add --from path` | `<origin>` es una carpeta local absoluta; se copia igual. Aviso `W_SKILL_LOCAL_SOURCE`: los demás miembros no podrán reproducir el origen. |
| Validación de la skill | Debe tener `SKILL.md` con frontmatter `name` y `description` (estándar Agent Skills); si no → `E_SKILL_INVALID`. `id` = `name`, que debe ser `format.SafeName`. Ya existe en el pool → `E_SKILL_EXISTS`. La copia **no sigue ni copia enlaces simbólicos** (se omiten con aviso) y rechaza rutas que salgan de la carpeta de origen. |
| Manifest | `skills[id] = {source, url\|path, path, ref, commit}` (SPEC §4.1). Selección: si `knowledge.json.skills` es `["*"]` no cambia; si es lista, se añade el `id`. Luego re-materializa y recuerda `loom :push`. |
| `skill :list` | Tabla: id, origen, ref/commit, seleccionada (sí/no) y agentes donde está materializada. |
| `skill :remove "<id>"` | Deshace sus materializaciones (solo lo registrado), borra `loom/skills/<id>/`, la quita del manifest y de la lista de `knowledge.json` si está. El loom está en git, así que se puede recuperar; sin confirmación. Recuerda `loom :push`. |
| Formato canónico | `knowledge/main/commands/<nombre>.md` y `knowledge/main/agents/<nombre>.md`: frontmatter con `name` y `description` obligatorios; cuerpo = prompt. Claves opcionales por agente en mapas `claude:` y `opencode:` dentro del frontmatter, que se copian solo al frontmatter de ese agente. Inválido → `W_CANONICAL_INVALID` (se omite, no falla). |
| Traducción | Claude Code: `.claude/commands/<nombre>.md` y `.claude/agents/<nombre>.md` con `name`, `description` + claves `claude:`. OpenCode: `.opencode/commands/<nombre>.md` con `description` + claves `opencode:`; `.opencode/agents/<nombre>.md` con `description`, `mode: subagent` + claves `opencode:`. Cuerpo igual. |
| Overrides | Un archivo con el mismo nombre en `adapters/<agente>/commands/` o `adapters/<agente>/agents/` reemplaza la traducción para ese agente, tal cual. |
| Materialización | Archivos generados con estrategia `copy` registrada en `state` (con hash): mismas reglas de M2 (no sobrescribir lo ajeno, conservar ediciones locales con `W_LOCAL_EDIT`, omitir rutas versionadas con `W_TARGET_TRACKED`, bloque de `.git/info/exclude`). |
| Seguridad | Las skills externas pueden traer scripts: Trama no los ejecuta nunca; `skill :add` lista los archivos ejecutables o con extensión de script (`.sh`, `.ps1`, `.py`, `.js`, `.bat`, `.cmd`) con un aviso `W_SKILL_SCRIPTS` para que el usuario los revise. |

## 3. Tandas

- **T0 — Pruebas más rápidas.** Según §2; tabla de tiempos antes/después por paquete en el resumen.
- **T1 — `skill :add`.** Git y path, validación, copia segura, manifest y selección, re-materialización. Pruebas con remoto bare: default, `--path`, `--ref` tag y sha, skill inválida, id inseguro, existente, enlace simbólico omitido, ruta que escapa, scripts avisados, `--from path`.
- **T2 — `skill :list` y `skill :remove`.** Pruebas: listado con selección `*` y lista, baja que deshace materializaciones y limpia manifest y lista.
- **T3 — Parser canónico y traducción.** `internal/canonical` (frontmatter YAML mínimo sin dependencias: claves escalares y mapas de un nivel; lo demás → inválido) y traducción en los drivers; golden en `testdata/`.
- **T4 — Materialización de comandos y subagentes.** Integrar en `materialize` y en los drivers, overrides, reglas de M2. Pruebas: generación por agente, override, edición local conservada, ruta versionada, `project :unlink` limpio.
- **T5 — Integración.** Prueba de punta a punta vía `cli.Run`: `skill :add` desde remoto bare, comando y subagente canónicos, override para OpenCode, `agent :add` de ambos, `loom :push`, segundo miembro `project :join` y ve todo materializado, `skill :remove`.
- **T6 — Cierre.** SPEC (§6.5 con `--path`/`--ref`, §7.5 completa, códigos y avisos nuevos, §15 M5 ✅), nota de cierre, `status.md` a "M5 cerrado".

## 4. Preguntas abiertas
- Ninguna al aprobar.
- T0: la meta de CI (`internal/ops` <60 s, `internal/cli` <30 s) no se alcanzó en el equipo local de Windows (94 s y 53 s). Se aplicaron paralelización, fixtures copiados y `gc.auto=0`; falta medir en CI (Linux) y decidir si hace falta más (por ejemplo, fusionar los e2e de M3/M4 o aislar clones).

## 6. Registro

| Fecha | Tanda | Resultado |
|---|---|---|
| 2026-11-30 | — | Plan aprobado. |
| 2026-11-30 | T0 | Pruebas más rápidas sin quitar casos: `t.Parallel()` en `internal/ops` (excepto migraciones, que mutan el registro global), fixtures de repo bare/vacío/proyecto creados una vez con `TestMain` y copiados por prueba, `gc.auto=0`/`maintenance.auto=false` en cada invocación de git y paralelización de las pruebas de CLI sin estado global. Local: `internal/ops` 219,7 s → 94 s; `internal/cli` 54 s → 52,8 s; `internal/guard` 40,4 s → 39,8 s. La meta de CI (<60 s ops, <30 s cli) no se alcanzó en este equipo Windows; queda anotada. |
| 2026-11-30 | T1 | `skill :add` (`--from git|path`, `--path`, `--ref`): clon temporal sin checkout + `git archive`, resolución de ref a commit, copia segura sin enlaces ni rutas que escapan, validación `SKILL.md` (name/description, id seguro), `E_SKILL_INVALID`/`E_SKILL_EXISTS`/`E_SKILL_SOURCE`, manifest con `commit`, selección en knowledge, aviso de scripts y de origen local, re-materialización. Pruebas con remoto bare: default, path, tag, sha, inválida, existente, subcarpeta, scripts y ruta que escapa. |
| 2026-11-30 | T2 | `skill :list` (tabla id/origen/ref/selección/agentes) y `skill :remove` (deshace solo sus materializaciones, borra la copia del pool, limpia manifest y selección explícita; `*` intacto). Pruebas de listado, selección `*`/lista y baja completa. |
| 2026-11-30 | T3 | `internal/canonical`: frontmatter mínimo con `name`/`description` y mapas `claude`/`opencode`, cuerpo preservado, render por agente (OpenCode con `mode: subagent`), `SkillMeta` tolerante; golden en `testdata/`. Inválido no rompe. |
| 2026-11-30 | T4 | `materialize` traduce comandos y subagentes a `.claude/{commands,agents}` y `.opencode/{commands,agents}`, con overrides de `adapters/<agente>/...` tal cual, `copy` generada registrada con hash, `W_CANONICAL_INVALID`, reglas M2 de no sobrescribir, edición local conservada y `:unlink` limpio. |
| 2026-11-30 | T5 | E2E `TestEndToEndM5`: `skill :add` desde bare, comando y subagente canónicos, override de OpenCode, `agent :add` de ambos, `loom :push`, segundo miembro con `project :join` + agentes y materialización completa, `skill :list`, `skill :remove`. |
| 2026-11-30 | T6 | SPEC 0.2.9: §4.1 (skill `commit` y origen path), §6.5 (`--path`/`--ref`, list/remove), §7.5 completa, códigos `E_SKILL_*` y avisos, §12 (nunca ejecutar skills), §15 M5 ✅ y nota de cierre. `status.md` a M5 cerrado. |
| 2026-11-30 | Revisión | Cierre de dos huecos de seguridad en `internal/ops/skills.go`: `extractTar` rechaza `..` exacto y cualquier nombre con `:`, y `--path` de `--from git` pasa por `safeRelative` (sin absolutas, `..` ni `:`) respondiendo `E_SKILL_SOURCE`. Pruebas internas de tar y de `skill :add` con ruta que escapa. |
