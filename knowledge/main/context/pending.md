# Pendientes: debate, decisiones y lo que sigue abierto

**Última actualización:** 2026-12-31

Registro de todo lo que está pendiente. `status.md` dice en qué quedó el trabajo; este
archivo dice **por qué** cada pendiente está como está.

Cómo actualizarlo: cuando algo se decida, cambia su **Estado** y agrega la fecha en
**Decidido**. Cuando se implemente, muévelo a «Cerrados» con la versión. No borres el
debate.

«Decidido» = lo aprobó Adolfo de forma explícita. «Propuesto» = lo planteó Claude y no
consta aprobación.

## Índice

| ID | Pendiente | Estado | Destino |
|---|---|---|---|
| P01 | Mudanza del proyecto local | Por hacer (Adolfo) | ahora |
| P02 | Definir MCP desde la consola (`mcp :add`) | Línea base aprobada, sin iniciar | 2.0.0 |
| P03 | Familias de formato y Cherenkov | Decidido, sin ADR | 2.0.0 |
| P04 | Cadena de migración y umbral de compatibilidad | Decidido, sin ADR | 2.0.0 |
| P05 | Instaladores con versión elegible | Decidido, sin ADR | 2.0.0 |
| P06 | Huecos del formato MCP | Parte en la línea base, parte sin iniciar | 2.0.0 o después |
| P07 | Un MCP con JSON inválido bloquea `project :link` | **Sin decidir versión** | 1.7.1 o 2.0.0 |
| P08 | Validaciones reales | Abierto | sin versión |
| P09 | Huecos técnicos sin resolver (H-51, #8, P-15, P-29) | Abierto | sin versión |
| P10 | Consola propia | Aplazado | sin versión |
| P11 | Ideas de producto | Sin debate registrado | sin versión |
| P12 | Detalles menores del código | Abierto | próximo plan de código |
| P13 | Fuera del producto (JL, aprendizaje) | Abierto | — |
| P14 | Mensaje multilínea en `loom :push` sin variables | Prioridad baja, sin diseñar | quizá v3 |
| P15 | Herramienta MCP para que agentes de IA manipulen Trama | Prioridad baja, sin diseñar | quizá v3 |
| P16 | Skills para usar esa herramienta MCP | Prioridad baja, depende de P15 | quizá v3 |

---

## P01. Mudanza del proyecto local

**Origen:** Adolfo, 2026-12-31: va a mover el proyecto de ubicación. La ruta nueva no
consta.

**Qué depende de la ubicación** (leído en el código de 1.7.0, no probado en Windows):

| Elemento | Efecto al mover |
|---|---|
| `loom.json`, punteros, `.trama/state.json` | Usan rutas relativas o URLs; no cambian |
| Skills enlazadas (junctions de Windows) | Guardan la ruta **absoluta**. Tras mover, `project :link` avisa `W_LOCAL_EDIT` y no las rehace. El loom de Trama no tiene skills hoy (`"skills": {}`); JL sí podría |
| Comandos, subagentes y builtins generados | Llevan la ruta absoluta del loom; `project :link` los reconstruye |
| `skills` con `source: path` en `loom.json` | Guardan la carpeta de origen absoluta; este loom no tiene ninguna |
| T3 Code, OpenCode, app de Claude | Registran la carpeta vieja; hay que abrir o aprobar la nueva |

**Pasos propuestos** (**PowerShell**):

1. En el proyecto actual: `trama loom :pull` y comprobar que `loom` y `repos\*` no tienen
   cambios sin comitear ni commits sin subir (`git status`,
   `git log --branches --not --remotes`).
2. `trama project :unlink` (quita todo lo materializado, incluidos los enlaces).
3. Cerrar agentes y editores que tengan la carpeta abierta y moverla.
4. En la ruta nueva: `trama project :link` y `trama project :doctor`.
5. Volver a registrar la carpeta en T3 Code y en la app de Claude.

Alternativa: `trama project :join <url-del-loom> --dir <carpeta-padre>` crea un proyecto
limpio, pero el estado local (agentes, opciones personales) se configura de nuevo.

## P02. Definir MCP desde la consola (`mcp :add`)

**Origen:** Adolfo, 2026-12-18: que Trama permita definir los MCP desde su consola de
forma cómoda; primero, listar los estándares y cuáles sirven a Trama. Hoy se escribe el
JSON a mano en `knowledge/<capa>/mcp/<nombre>.json`.

**Debate y hallazgos:** no hay un estándar único para *definir* un MCP; el protocolo solo
estandariza los transportes (stdio y Streamable HTTP; SSE deprecado, WebSocket fuera de
la spec). Cada agente tiene su archivo y el `server.json` del registro describe cómo
publicar un servidor, no cómo configurarlo. El formato canónico actual ya cubre lo que se
usa. Análisis: <https://claude.ai/artifact/D4ttANCdoP7bjc5s5TrWkG>.

**Flujo de decisión:**

1. Claude propone que `mcp :add` escriba el mismo formato canónico; entrada principal:
   pegar el bloque JSON del README, reutilizando `internal/mcp/import.go`; alternativa:
   asistente interactivo; añadir `mcp :remove` y `mcp :show`.
2. 2026-12-18, Adolfo aprueba esa propuesta como línea base, para 1.7.1, sin iniciar.
3. 2026-12-19, Adolfo la pasa a 2.0.0 junto con los formatos.

**Razones:** pegar el bloque evita traducir a mano; la gramática solo admite
modificadores de un valor, sin `--env` repetido ni `--` para pasar el resto.

**Implicaciones:** gramática, ayuda, autocompletado, i18n, SPEC §17 y docs en/es.

**Decidido:** la línea base y que va en 2.0.0. **No empezar hasta que Adolfo lo diga.**

**Abierto:** el ADR y la sintaxis exacta de `mcp :add`.

## P03. Familias de formato y Cherenkov

**Origen:** Adolfo, 2026-12-18, al aprobar P02: cambiar la forma de nombrar los formatos.

**Flujo de decisión:**

1. Adolfo: los formatos dejan de numerarse y pasan a nombre + versión. El 1 y el 2 quedan
   sin nombre (`-1`, `-2`). Los futuros llevan nombres de fenómenos físicos, sin orden,
   por estética y reconocimiento. El primero es **Cherenkov**. La versión separa
   diferencias que no justifican un nombre propio.
2. 2026-12-19, Adolfo precisa: el nombre es una **familia** que agrupa todos los formatos
   de Trama; la versión registra los cambios de un formato concreto dentro de ella.
3. Claude propone mover a la familia nueva solo los formatos que cambien, porque el
   puntero está versionado en cada repo y moverlo obliga a commits sin ganancia
   funcional.
4. Adolfo lo rechaza: **Cherenkov es global**. Cuando cambia un formato, todos pasan a la
   familia nueva; cada tipo de archivo lleva su contador (por ejemplo, puntero
   `cherenkov-2` y MCP `cherenkov-1`). No consta la razón del rechazo.

**Implicaciones:**

- La migración pide un commit y un push **en cada repo de código de cada proyecto**,
  porque el puntero está versionado.
- Contradice lo que hoy dicen SPEC §4 y §9 y el ADR0003 (`format` entero por archivo):
  hay que cambiarlos en la 2.0.0.
- Observación de Claude (2026-12-31, leída en `internal/migrate/migrate.go`): 1.7.0 lee
  `format` como entero. Ante `"cherenkov-1"` respondería «formato inválido» y no «formato
  más nuevo, actualiza Trama». No se ha discutido cómo tratarlo.

**Abierto:** el ADR y cómo se escribe familia y versión dentro de cada archivo.

## P04. Cadena de migración y umbral de compatibilidad

**Flujo de decisión:**

1. 2026-12-19, Adolfo: `project :doctor` debe detectar que hay una familia o versión más
   nueva; un comando de Trama debe actualizarlo todo; cada versión o familia trae solo el
   migrador desde la **inmediatamente anterior** y se encadena paso a paso.
2. Claude propone reutilizar `project :migrate` para ese comando (propuesto; no consta
   confirmación del nombre).
3. Adolfo duda entre soportar todas las familias o poner un umbral y pide sugerencia.
4. Claude sugiere separar migrar, operar e instalar.
5. 2026-12-19, Adolfo aprueba las sugerencias para la 2.0.0.

**Decidido:**

- Migración solo hacia adelante y **sin umbral**: la cadena completa se conserva. No hay
  migradores hacia atrás.
- Trama opera y escribe **solo en la familia actual** y la última versión de cada archivo.
  Con una familia anterior, `:doctor` avisa y los demás comandos piden migrar. Con una
  familia desconocida, se detiene y pide actualizar.
- No hay binario capaz de escribir varias familias.

**Razones:** cada migrador es una transformación pequeña de JSON a JSON y barata de
mantener con pruebas; soportar escritura en todas las combinaciones multiplica código y
pruebas.

**Implicaciones:** quien necesite un formato viejo instala el Trama de esa época; la
cadena garantiza que siempre pueda subir.

**Abierto:** el ADR.

## P05. Instaladores con versión elegible

**Decidido (2026-12-19):** `install.ps1` e `install.sh` permitirán fijar la familia, la
versión de Trama y la versión de cada tipo de archivo; lo que no se indique es lo último.
Los pines los resuelve **el instalador**, no el binario: elige la release que escribe esa
combinación y, si ninguna cumple, falla con un mensaje claro.

**Implicaciones:** el instalador necesita saber qué formatos escribe cada release (no se ha
diseñado cómo); hoy ya existe `TRAMA_VERSION`.

**Abierto:** el ADR y esa tabla de releases y formatos.

**Razón de reunir P02 a P05 en 2.0.0** (Adolfo): los cambios son demasiados para una 1.7.1.
El siguiente paso propuesto es un solo ADR con los cuatro y después el plan para OpenCode.

## P06. Huecos del formato MCP

Encontrados al comparar con 1.7.0; detalle en el análisis de P02.

| Hueco | Situación |
|---|---|
| `timeout` de OpenCode 2.x es un objeto `{startup,catalog,execution}`; Trama solo acepta y escribe un número | Posible bug, **sin probar**. En la línea base |
| Validar las claves OAuth de OpenCode V2 | En la línea base |
| Cabeceras mixtas `Bearer ${X}` | Fase posterior. PLN0024 lo dejó fuera: hoy la variable debe incluir `Bearer` |
| `cwd`, OAuth para Claude, importar `server.json` | Fase posterior |
| SSE, WebSocket, `${VAR:-default}`, `headersHelper` | Se propuso **no** soportarlos, y la línea base aprobada lo incluye |

## P07. Un MCP con JSON inválido bloquea `project :link`

**Origen:** 2026-12-27, en un proyecto propio: `project :link` respondió solo
`invalid file format: mcp` porque un archivo de `mcp/` había perdido las comillas.

**Causa** (confirmada en el código el 2026-12-31): la revisión de migraciones pendientes
(`pendingFile` en `internal/migrate/migrate.go`) se ejecuta antes de cargar los MCP,
aborta con cualquier JSON ilegible y no dice qué archivo es. `docs/es/mcp.md` promete
omitirlo con `W_MCP_INVALID` sin detener el comando.

**Arreglo propuesto:** incluir la ruta en el error y no abortar para los MCP.

**Razón para una 1.7.1 (recomendación de Claude):** un solo archivo dañado bloquea el
`:link` de todo el proyecto. **Adolfo no ha decidido** entre 1.7.1 y 2.0.0.

**Mientras tanto:** corregir el JSON; el error no nombra el archivo, así que hay que
revisar todos los `mcp/*.json`.

## P08. Validaciones reales

| Qué falta | Notas |
|---|---|
| Autocompletado e instalador en perfiles reales | PowerShell 7, zsh y fish solo se prueban en CI; en el equipo no están instalados. Faltan escenarios del anexo A de ADR0004 |
| Capas de conocimiento en un proyecto con dos o más repos | El loom de Trama tiene un solo repo. JL se adoptó el 2026-12-18 con tres, pero no consta una prueba de que cada repo cargue solo su capa |
| `/cmd-create-new-adr` y `/cmd-trama-normalize` con conocimiento real | En JL se normalizó el conocimiento importado; del builtin de ADR no consta prueba |
| `skill :segregate` en un proyecto real | Solo se probó con `--dry-run` |

## P09. Huecos técnicos

| ID | Qué | Situación |
|---|---|---|
| H-51 | El modo Worktree de Claude no ve las materializaciones | Usar sesión normal. Posible vía `.worktreeinclude`, sin investigar |
| #8 | ¿OpenCode lee `.claude/skills/`? (skills cargadas dos veces) | Se mantiene la nota `skills.duplicate` de doctor |
| P-15 | Expansión de `${VAR}` en `headers` remotos en la app de Claude | Sin verificar |
| P-29 | Detalles de descubrimiento de Cline, para un futuro driver | Sin iniciar |

## P10. Consola propia

**Origen:** Adolfo, 2026-12-18: si el autocompletado era una limitación del sistema,
convertir a Trama en su propia consola, como Telosys.

**Debate:** era un bug de Trama, corregido en 1.5.2. A favor de una consola: Tab igual en
toda terminal, sin tocar perfiles y sin repetir `trama`. En contra: solo ayuda dentro de
ella y exige programar edición de línea, historial y teclas, o aceptar la primera
dependencia externa (regla dura 4).

**Propuesto:** no hacerla por el autocompletado; quizá más adelante para sesiones largas,
reutilizando `internal/complete`. Adolfo aprobó el arreglo; no consta que descartara la
idea.

## P11. Ideas de producto

Sin debate registrado: drivers nuevos (`vx.N.x`); modo Worktree (H-51); orquestadores,
git avanzado y comportamiento tipo harness (`vN.x.x`); macOS; un repo en varios looms;
varias acciones por comando (la gramática ya lo admite, SPEC §5).

Descartado con razón (ADR0005 y PLN0024):

- No cambiar el `"*"` inicial de `project :new`: en un proyecto de una capa las skills
  dejarían de llegar.
- No importar `permission` de un `opencode.json` de la raíz de un repo: mezcla permisos
  personales y del equipo.

## P12. Detalles menores del código

Requieren un plan para OpenCode; no se tocaron.

- `CHANGELOG.md` marca `[1.5.2] - unreleased`, pero se publicó el 2026-12-18.
- La clave i18n `warn.mcp.repo_referenced` existe y no se usa.

## P13. Fuera del producto

- **JL Multiservi** (su propio loom): comprobar que `GITHUB_MCP_PAT` incluya `Bearer ` si
  el MCP de `github` no conecta; quedaban rutas viejas en `conventions.md` y
  `deployment.md`. No se ha revisado desde el 2026-12-18. La carpeta vieja
  `JL MULTISERVI SAS ERP` quedó dada por borrable ese día (no consta si ya se borró); el
  commit sin subir `7419a28` del clon viejo de BND (imports sin usar) Adolfo dijo ignorarlo.
- **Aprender Trama:** lección 1 y referencia de comandos entregadas; faltan laboratorio,
  materialización, equipo, capas/skills/MCP e importación.

---

## P14. Mensaje multilínea en `loom :push` sin variables

**Origen:** Adolfo, 2026-12-31: añadir soporte para comentario multilínea sin necesidad de
variables. Se entiende como el mensaje de `trama loom :push`.

**Decidido:** queda como pendiente de prioridad baja y quizá entre en la v3.

**Hoy (1.7.0):** `--message` conserva los saltos de línea que recibe (probado por Claude en
Linux; el texto va a `git commit -m` en `internal/ops/loom.go`). Falta una forma cómoda de
escribirlo.

**Alternativas propuestas por Claude, sin decidir:** leer el mensaje de un archivo o de la
entrada estándar; abrir un editor como hace `git commit`; o repetir `--message` (la
gramática hoy solo admite un valor por modificador).

## P15. Herramienta MCP para que agentes de IA manipulen Trama

**Origen:** Adolfo, 2026-12-31: hacerle a Trama una herramienta MCP para que agentes de IA
puedan manipularlo. No confundir con P02, que es definir servidores MCP desde la consola.

**Decidido:** prioridad baja, quizá v3.

**Para el diseño (observaciones de Claude, sin debatir):** qué acciones se exponen y cuáles
exigen confirmación, sobre todo las que publican (`loom :push`); la salida `--json` puede
servir de base; la regla dura 4 (solo biblioteca estándar) aplica al servidor.

## P16. Skills para la herramienta MCP

**Origen:** Adolfo, 2026-12-31, junto con P15.

**Decidido:** prioridad baja, quizá v3. Depende de P15.

**Abierto:** qué skills y si viven en el pool del loom o vienen dentro del binario.

---

## Cerrados

| Qué | Cómo quedó |
|---|---|
| Documentación del loom atrasada tras la 1.7.0 | Corregida el 2026-12-31 |
| `--json` mal ubicado y `--all true` | 1.6.1 |
| `README.md` de `adapters/` en el prompt, `E_AGENT_ACTIVE` sin remedio, listas `null` en `--json` | 1.6.2 |
| Guía para adoptar proyectos existentes | 1.6.2, `docs/{en,es}/adopting-existing-projects.md` |
| Importar MCP y permisos legacy; aviso de `skills: ["*"]` | 1.7.0, ADR0005 |
