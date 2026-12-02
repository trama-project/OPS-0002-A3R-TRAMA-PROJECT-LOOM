# Formulación — soporte de MCP en Trama (M8, versión 1.1)

> Registro vivo. Metodología: formulación por rondas. Inicio: 2026-12-01.
> Base: SPEC 0.3.0 (Trama 1.0.0 publicado). La SPEC no menciona MCP: hoy Trama no los conecta.

## Diagnóstico inicial

**Claro:** el modelo de Trama (loom compartido → driver por agente → materialización fuera de git) ya resuelve el mismo problema para instrucciones, skills, comandos y subagentes; MCP encaja como una pieza más. Trama ya genera `opencode.json` y sabe no tocar archivos versionados ni ajenos.

**Falta:** para qué y para quién (compartir con el equipo vs. sincronizar lo personal), cómo se manejan los secretos sin que Trama los lea, qué se avisa sobre ejecución, cómo se elige qué MCP ve cada repo o persona, y cómo convivir con la configuración propia de cada agente.

## Principios rectores
- (heredados de la SPEC) Trama nunca lee, pide ni guarda credenciales; nunca ejecuta nada del loom; nunca sobrescribe un archivo real ni versionado; todo lo materializado queda fuera de git.

## Glosario
| Término | Sentido |
|---|---|
| Servidor MCP | Proceso o servicio que expone herramientas a un agente por Model Context Protocol. |
| MCP local (stdio) | El agente lanza un comando en la máquina del usuario y habla por stdin/stdout. |
| MCP remoto (http) | El agente se conecta a una URL (Streamable HTTP), a veces con OAuth o encabezados. |
| Definición canónica de MCP | (propuesta) Archivo del loom que describe un servidor una sola vez y que cada driver traduce. |

## Estado de las dimensiones
| Dimensión | Estado |
|---|---|
| Propósito y usuario | Decidida (D-01) |
| Diferenciación | Una sola definición para varios agentes, por repo, sin secretos ni archivos versionados |
| Alcance | Decidida en lo grueso (D-02, D-04) |
| Modelo de datos (formato canónico) | Decidida (D-05, D-11); D-13 por aprobar |
| Flujo de uso | Decidida (D-06, D-07, D-08) |
| Secretos y seguridad | Decidida (D-03, D-08, D-09, D-10); H-14 por aprobar |
| Plataforma y agentes | Datos verificados (H-01 a H-04) |
| Riesgos | Cubiertos (R-01 por D-09/H-14, R-02 por D-10, R-03 por detección de versión) |
| Criterio de éxito | Decidido (D-12, D-15) |

## Decisiones
| ID | Decisión | Ronda |
|---|---|---|
| D-01 | Propósito de 1.1: **MCP del equipo**. El loom define los MCP del proyecto y cada miembro los recibe igual en sus agentes. Los MCP personales quedan fuera (siguen en la config de usuario de cada agente). | 1 |
| D-02 | Tipos: **locales (stdio) y remotos (http)**. | 1 |
| D-03 | Secretos: **solo referencias a variables de entorno** en el loom; cada persona define los valores en su sistema. `loom :push` rechaza valores que parezcan secretos en las definiciones MCP. | 1 |
| D-04 | Selección: **por repo con opt-out personal**. Cada MCP declara a qué repos aplica (default: todos); cada miembro puede desactivar uno localmente (estado local, nunca en el loom). | 1 |
| D-05 | Formato: **un JSON por servidor** en `knowledge/main/mcp/<nombre>.json` (`<nombre>` = SafeName). Campos: `type` (`local`\|`remote`), `command` + `args` o `url`, `env` / `headers` con referencias, `repos` (default `["*"]`), overrides `claude:` / `opencode:`. Lleva `format` como los demás archivos de Trama. | 2 |
| D-06 | Órdenes: los MCP **se escriben a mano en el loom** o se traen con `knowledge :import` desde un `.mcp.json` / `opencode.json` existente (los valores literales se reemplazan por referencias). Órdenes nuevas: `mcp :list`, `mcp :disable "<nombre>"`, `mcp :enable "<nombre>"` (opt-out personal en `.trama/state.json`). | 2 |
| D-07 | Conflicto: si el repo **versiona** `.mcp.json` (o su propio `opencode.json`), Trama **no lo toca**, avisa (ese agente no recibe los MCP del loom en ese repo) y sugiere `knowledge :import` con limpieza confirmada. | 2 |
| D-09 | Importar: **todos** los valores literales de `env` y `headers` (y los de la `url` si llevan credenciales) se convierten en referencias; nada literal de esas secciones llega al loom. Trama lista cada variable creada. | 3 |
| D-10 | Confianza en MCP locales: la primera vez que un MCP `local` aparece en la máquina de un miembro, Trama muestra comando y argumentos y pide confirmación; la aprobación se guarda en `.trama/state.json` por hash del comando+args y se vuelve a pedir si cambian. Sin terminal o con `--json`, no se materializa y se avisa. Los `remote` no piden confianza. | 3 |
| D-11 | Sin valores por defecto: solo `${VAR}`; `${VAR:-x}` es inválido (`W_MCP_INVALID`). | 3 |
| D-12 | Validación: spike en el equipo de Adolfo primero (S-03 y `cmd /c`/`npx` en OpenCode); criterio de éxito: las 3 bases de Posgrados funcionan desde el loom de su proyecto en Claude Code y en OpenCode, en Windows. | 3 |
| D-13 | En Windows, el driver de Claude envuelve con `cmd /c` los comandos que resuelven a `.cmd`/`.bat` (`npx`, `pnpm`, `yarn`); la definición canónica queda igual para todos los sistemas. | 3 |
| D-14 | Resultado del spike: OpenCode 2.4.3 lee el layout **V2** (`mcp.servers.<nombre>`) y lanza `npx` **sin** `cmd /c`; el driver de OpenCode nunca envuelve. Claude Code 2.1.268 también conectó sin `cmd /c`, pero D-13 se mantiene porque con `cmd /c` funciona igual y cubre versiones anteriores. | 4 (spike) |
| D-08 | `project :doctor` comprueba **solo la presencia** de cada variable referenciada (definida/falta), sin leer, mostrar ni guardar valores, y avisa que en Windows hay que reabrir el agente si la variable se creó después. | 2 |
| D-15 | **M8 se acepta** con la validación real de JL_LOOM: Postgres local respondió por el MCP en Claude CLI y en OpenCode. Las 3 bases de Posgrados quedan para después por decisión de Adolfo; no bloquean el cierre de 1.1. | 5 (validación) |

## Supuestos
| ID | Supuesto | Confianza | Cómo verificar |
|---|---|---|---|
| S-01 | Adolfo usa MCP de bases de datos por proyecto (p. ej. Postgres de Posgrados y JL Multiservi) cuya cadena de conexión es un secreto. | Media | Preguntarle (ronda 1). |
| ~~S-02~~ | ~~Basta con referencias a variables de entorno.~~ Confirmado por D-03. | — | — |
| ~~S-03~~ | Verificado en el spike (2026-12-01) para `env` de servidores locales: Claude Code CLI 2.1.268, app de escritorio (Code) y OpenCode 2.4.3 expanden una variable de usuario. **No verificado** para `headers` de servidores remotos. | — | Spike M8. |

## Hallazgos
- **H-01 (verificado, Claude Code):** los MCP de proyecto van en `.mcp.json` en la raíz del repo, pensado para versionarse; Claude pide aprobación a cada usuario la primera vez. Expande `${VAR}` y `${VAR:-default}` en `command`, `args`, `env`, `url` y `headers`; una variable sin definir es un aviso, no un error. Hay reportes de que la app de escritorio y algunas extensiones no expanden variables en ciertos casos (headers http, desktop en Mac).
- **H-02 (verificado, OpenCode):** los MCP van en `opencode.json` bajo `mcp`; locales con `type: "local"`, `command` como **arreglo** y `environment`; remotos con `type: "remote"`, `url`, `headers` y OAuth automático (tokens guardados fuera del proyecto). La sustitución usa `{env:NOMBRE}`, no `${NOMBRE}`.
- **H-03 (verificado, OpenCode V2):** la documentación de V2 anida los servidores en `mcp.servers.<nombre>`, mientras V1 usaba `mcp.<nombre>`. El driver de OpenCode tendría que saber qué versión hay instalada (Trama ya detecta versiones en `project :doctor`).
- **H-04 (consecuencia):** las dos sintaxis de variables son distintas (`${VAR}` vs `{env:VAR}`) y el comando también (cadena + `args` vs arreglo), así que una definición canónica con traducción por driver es necesaria; copiar archivos no sirve.
- **H-06 (efecto de D-03):** en Windows, una variable de entorno de usuario nueva solo la ven los procesos lanzados después (hay que reabrir el agente o la app). Una variable faltante es aviso en Claude y cadena vacía en OpenCode: el MCP falla de forma poco clara. Candidato: que `project :doctor` liste las variables que pide cada MCP y diga cuáles faltan (sin mostrar valores).
- **H-07 (efecto de D-04):** el opt-out personal vive en `.trama/state.json`; si un miembro desactiva un MCP, re-materializar debe quitarlo solo para él. La declaración por repo usa nombres del manifest, así que `repo :remove` debe avisar si un MCP lo menciona.
- **H-05 (tensión):** `.mcp.json` en la raíz es el mismo tipo de archivo que `CLAUDE.md`: si el repo ya lo versiona, Trama no lo toca (regla D-50 de la SPEC) y ese repo no recibe los MCP del loom por Claude.

- **H-08 (de D-05):** la sintaxis de referencia en el loom será la de Claude (`${VAR}`), que el driver de OpenCode traduce a `{env:VAR}`. OpenCode no documenta valores por defecto: `${VAR:-x}` no tiene traducción directa (P-09).
- **H-09 (por verificar):** en Windows nativo, Claude Code necesita envolver con `cmd /c` los MCP locales que usan `npx` (`npx` es un `.cmd`). Si se confirma, la definición canónica necesita variantes por sistema operativo o el driver debe envolver el comando (P-10).
- **H-10 (de D-06):** importar un `.mcp.json` real implica decidir qué es secreto. Regla candidata: todo valor literal en `env` y `headers` se reemplaza por `${CLAVE}` y se lista para que el usuario lo defina; nada literal de esas dos secciones llega al loom (P-11).
- **H-11 (de D-05):** en modo proyecto, `.mcp.json` va en la raíz del proyecto (no es repo git) y el `opencode.json` del proyecto ya lo genera Trama; no hay conflicto posible ahí.

- **H-12 (verificado):** en Windows `npx` es `npx.cmd` y Claude Code no lo lanza sin `cmd /c`; muestra "Windows requires 'cmd /c' wrapper to execute npx" y el servidor no conecta. `uvx` es `.exe` y no lo necesita. Fuente: guía DEV "Claude Code MCP server setup on Windows" e issue SuperClaude #390.
- **H-13 (de D-09):** convertir todo crea muchas variables y choques de nombres (las tres bases de Posgrados usan `MYSQL_HOST`, etc.). Regla propuesta: `${<SERVIDOR>_<CLAVE>}` en mayúsculas con `_` (p. ej. `${POSGRADOS_RAILWAY_MYSQL_HOST}` si el servidor se llama `posgrados-railway`). `project :doctor` es lo que hace manejable el número de variables.
- **H-14 (de D-09, por aprobar):** coherencia con lo escrito a mano: la regla propuesta es que `env` y `headers` del loom **solo** acepten referencias, también en definiciones escritas a mano (`loom :push` rechaza literales ahí). Así la regla es una sola, no depende de si el archivo se importó.
- **H-15 (configuración real de Adolfo):** sus MCP actuales viven en la configuración de la app de escritorio (chat), que Trama no gestiona (D-01 cubre agentes en repos: Claude Code y OpenCode). OfficeMCP es personal y se queda fuera del loom.
- **H-16 (de D-10):** `project :doctor` también comprueba que el ejecutable (`npx`, `uvx`) esté en el PATH, solo presencia.

- **H-17 (spike, seguridad):** un MCP local hereda **todo** el entorno del usuario: el servidor de prueba imprimió variables sensibles sin enmascarar (Claude) o solo parcialmente (OpenCode). Consecuencias: (1) cualquier MCP local de cualquier proyecto puede leer los secretos de los demás proyectos guardados como variables de usuario; (2) lo que el MCP devuelve llega al proveedor del modelo. Refuerza D-10: la pregunta de confianza debe decir que el comando podrá leer todas tus variables de entorno, y `docs/security.md` debe explicarlo. Trama no puede filtrar el entorno porque el proceso lo lanza el agente.
- **H-18 (spike):** Claude Code 2.1.268 lanza `npx` sin `cmd /c` en Windows (H-12 describía versiones anteriores).
- **H-19 (validación, seguridad):** el **propio agente** también lee las variables de usuario, no solo el MCP. En la validación real, cuando el MCP falló, OpenCode usó `psql` con la contraseña de la base tomada de su entorno. Consecuencia: `docs/security.md` y `troubleshooting.md` recomiendan `permission bash: ask` y usuarios de base de datos de solo lectura; la confianza del MCP no protege al agente de sí mismo.
- **H-20 (validación, OpenCode):** V2 usa `disabled` (no `enabled`) y las claves de `oauth` en snake_case (`client_id`, `client_secret`); V1 mantiene `enabled` y `clientId`/`clientSecret`. Los overrides canónicos aceptan `enabled` o `disabled`, nunca ambos, y el driver traduce según la versión.
- **H-21 (validación, OpenCode/Windows):** tras crear o cambiar una variable, no basta con reabrir el agente: OpenCode 2.x mantiene un servicio en segundo plano y en la validación no vio la variable hasta reiniciar el equipo; hay que detener el servicio o reiniciar. Además, no se ha descartado que los valores con `$`, `{`, `}` o `%` fallen en la sustitución `{env:}` de OpenCode; se recomiendan contraseñas alfanuméricas.

## Preguntas abiertas
- ~~P-01~~ → D-01. ~~P-02~~ → D-02. ~~P-03~~ → D-03. ~~P-04~~ → D-04.
- ~~P-05~~ → D-05. ~~P-06~~ → D-06. ~~P-07~~ → D-07. ~~P-08~~ → D-08.
- ~~P-09~~ → D-11. ~~P-10~~ → D-13 (por aprobar). ~~P-11~~ → D-09. ~~P-12~~ → D-10. ~~P-13~~ → D-12.
- ~~P-14~~ aprobado (2026-12-01): D-13, H-13 y H-14.
- P-15 Expansión de `${VAR}` en `headers` de servidores remotos en la app de escritorio (H-01): se verifica en la validación final de M8.

## Riesgos
- R-01 Un secreto termina en el loom (escrito a mano en la definición). Mitigación candidata: `loom :push` rechaza valores que parezcan secretos en definiciones MCP.
- R-02 Ejecución de comandos de terceros: un MCP local ejecuta código en la máquina de cada miembro al abrir el agente.
- R-03 Cambios de esquema de los agentes (H-03) rompen la materialización.

## Historial de rondas
| Ronda | Tema | Resultado |
|---|---|---|
| 0 | Diagnóstico y datos de agentes | H-01 a H-05 |
| 1 | Propósito, tipos, secretos, selección | D-01 a D-04; H-06, H-07; S-03 |
| 2 | Formato, órdenes, conflicto, doctor | D-05 a D-08; H-08 a H-11 |
| 3 | Importación, confianza, defaults, validación | D-09 a D-12, D-13 propuesta; H-12 a H-16 |
| 4 | Aprobación y spike | D-13 aprobada; D-14; S-03 verificado (env); H-17, H-18 |
| 5 | Validación real | D-15: M8 aceptado con JL_LOOM (Postgres local en Claude CLI y OpenCode); Posgrados después por decisión de Adolfo; H-19 a H-21 |
