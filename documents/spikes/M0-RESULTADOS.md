# Resultados de los spikes de M0

**Última actualización:** 2026-11-29. S1 ejecutado en GitHub Actions (10/10); S2 y S3
ejecutados en local sobre Windows (6/6).

## S1 — Marcador `:` en los shells

Lo ejecuta el job `spike-marker` de `.github/workflows/ci.yml` en GitHub Actions. Un caso
pasa si la salida del binario coincide exactamente con la esperada. Ejecutado el 2026-11-29.

- Caso A: `argecho project :new --loom-remote "https://x/y" "my project"` → `["project",":new","--loom-remote","https://x/y","my project"]`
- Caso B: `argecho repo :add "a" :add "b"` → `["repo",":add","a",":add","b"]`

| Shell           | Sistema | Caso A | Caso B |
| --------------- | ------- | ------ | ------ |
| bash            | Ubuntu  | Pasa   | Pasa   |
| zsh             | Ubuntu  | Pasa   | Pasa   |
| pwsh            | Windows | Pasa   | Pasa   |
| cmd             | Windows | Pasa   | Pasa   |
| bash (Git Bash) | Windows | Pasa   | Pasa   |

### Observaciones

- El marcador `:` llega intacto en los cinco shells (bash, zsh, pwsh, cmd y Git Bash): los
  diez casos coinciden con la salida esperada.
- El único fallo de la primera ejecución fue de fin de línea: `Check formatting` en
  `windows-latest` listó `cmd\trama\main.go`, `internal\version\version.go` y
  `spikes\argecho\main.go` porque el checkout del runner convierte LF a CRLF
  (`core.autocrlf=true`) y `gofmt` exige LF. Se corrigió con `.gitattributes`
  (`* text=auto eol=lf`); el workflow no cambió.

## S2 y S3 — Junctions e `@import`

Montajes y guía: `tools\spikes\m0\setup.ps1` y `tools\spikes\m0\GUIA.md` (fuera del repo).
Marcadores: S2 `MARKER-S2-PLAIN` / `MARKER-S2-SPACE` (copia: `...-COPY`); S3
`MARKER-S3-PLAIN` / `MARKER-S3-SPACE`.

| Prueba                                     | Agente      | Versión | SO      | Resultado | Nota                                                                                                                       |
| ------------------------------------------ | ----------- | ------- | ------- | --------- | -------------------------------------------------------------------------------------------------------------------------- |
| S2a — skill por junction (`plain`)         | OpenCode    | v2.4.1  | Windows | Pasa      | S2a-1: lista 25 skills, incluidas `demo-skill` y la copia de control `demo-skill-copy`. S2a-2: responde `MARKER-S2-PLAIN`. |
| S2b — skill por junction (`plain`)         | Claude Code | 2.1.268 | Windows | Pasa      | Responde `MARKER-S2-PLAIN`: la skill por junction se descubre y se carga.                                                  |
| S2c — skill copiada, control (`plain`)     | Claude Code | 2.1.268 | Windows | Pasa      | Responde `MARKER-S2-PLAIN-COPY`: la copia real de la skill también funciona.                                               |
| S3a — `@import` sin espacio (`plain`)      | Claude Code | 2.1.268 | Windows | Pasa      | Responde `MARKER-S3-PLAIN` sin leer archivos: el `@import` entra en las instrucciones de proyecto.                         |
| S3b — `@import` con espacio (`with space`) | Claude Code | 2.1.268 | Windows | Pasa      | Responde `MARKER-S3-SPACE`: el `@import` con el espacio escapado en la ruta funciona.                                      |
| S3c — `instructions` de OpenCode (`plain`) | OpenCode    | v2.4.1  | Windows | Pasa      | Responde `MARKER-S3-PLAIN` sin leer archivos: `instructions` fuera del repo entra en contexto.                             |

### Observaciones

- S2: el descubrimiento y la carga de `demo-skill` funcionan por las dos vías en ambos
  agentes. En OpenCode aparece en la lista junto a la copia de control; en Claude Code pasan
  tanto el junction (S2b) como la copia real (S2c), así que la caída de un junction no
  dejaría el proyecto sin la skill de respaldo.
- S3: los tres casos devolvieron el marcador sin que el agente leyera archivos, que es el
  criterio de éxito. La ruta con espacio escapado (`with\ space`) no rompe el `@import`.
- Versiones usadas: Claude Code 2.1.268 y OpenCode v2.4.1, en Windows con PowerShell.
