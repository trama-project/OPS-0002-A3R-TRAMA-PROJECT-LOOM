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
| P02 | Definir MCP desde la consola (`mcp :add`) | **Cerrado (2.0.0, pieza 5)** | 2.0.0 |
| P03 | Familias de formato y Cherenkov | Decidido en ADR0006, piezas 2 y 3 hechas | 2.0.0 |
| P04 | Cadena de migración y umbral de compatibilidad | Decidido en ADR0006, piezas 2 y 3 hechas | 2.0.0 |
| P05 | Instaladores con versión elegible | **Cerrado (2.0.0, pieza 7)** | 2.0.0 |
| P06 | Huecos del formato MCP | Parte en la línea base, parte sin iniciar | 2.0.0 o después |
| P07 | Un MCP con JSON inválido bloquea `project :link` | **Cerrado (2.0.0, pieza 1)** | 2.0.0 |
| P08 | Validaciones reales | Abierto | sin versión |
| P09 | Huecos técnicos sin resolver (H-51, #8, P-15, P-29) | Abierto | sin versión |
| P10 | Consola propia | Aplazado | sin versión |
| P11 | Ideas de producto | Sin debate registrado | sin versión |
| P12 | Detalles menores del código | **Cerrado (2.0.0, pieza 8)** | 2.0.0 |
| P13 | Fuera del producto (JL, aprendizaje) | Abierto | — |
| P14 | Mensaje multilínea en `loom :push` sin variables | Prioridad baja, sin diseñar | quizá v3 |
| P15 | Herramienta MCP para que agentes de IA manipulen Trama | Prioridad baja, sin diseñar | quizá v3 |
| P16 | Skills para usar esa herramienta MCP | Prioridad baja, depende de P15 | quizá v3 |
| P17 | Un MCP con un tipo erróneo se publica sin revisar secretos | **Cerrado (2.0.0, pieza 4)** | 2.0.0 |
| P18 | Reejecutar `project :migrate` no reintenta un push fallido si no queda nada por migrar | Abierto | sin versión |
| P19 | Configuración global con familia desconocida: se ignora en vez de detener | **Cerrado (decidido el 2026-12-31)** | 2.0.0 |
| P20 | `project :migrate` «al día» no recuerda publicar el loom migrado | Abierto, propuesto | 2.0.0 (propuesto) |
| P21 | El paso `-1 → -2` reescribe el archivo completo | Abierto, propuesto | sin versión (propuesto) |
| P22 | Con solo la configuración global pendiente y el loom sucio, `project :migrate` se detiene | Abierto, propuesto | 2.0.0 (propuesto) |
| P23 | Falta el aviso de `${` en `args` al migrar un MCP (ADR0006) | **Cerrado (2.0.0, pieza 4)** | 2.0.0 |
| P24 | Un secreto escrito a mano en `args` o en la consulta de la URL lo escribe `:link` y lo muestra `mcp :list` | Abierto para `:link` y `:list` (`mcp :show` ya enmascara, pieza 5) | sin versión (propuesto) |
| P25 | `loom :push` no detecta algunos secretos en `args` ni en `command` | Abierto, propuesto | sin versión (propuesto) |
| P26 | `mcp :add` pierde ` orden` en `sh -c "API_KEY=… orden"` | **Cerrado (2.0.0, pieza 6)** | 2.0.0 |
| P27 | `mcp :add` no detecta `-k <secreto>` ni un token sin prefijo conocido en la ruta de la URL | Abierto, propuesto | sin versión (propuesto) |
| P28 | `mcp :add` convierte o rechaza algunos valores corrientes | Abierto, propuesto | sin versión (propuesto) |
| P29 | El aviso de variables que Claude Code lee vacías solo cubre cinco nombres | Abierto, propuesto | sin versión (propuesto) |
| P30 | `< /dev/null` cuenta como terminal y `mcp :add` hace preguntas | Abierto, propuesto | sin versión (propuesto) |
| P31 | Confirmar 1.3.0 y 1.5.2 en la tabla de releases de los instaladores | **Cerrado (2.0.0, pieza 8)** | 2.0.0 |
| P32 | Elegir SSH o HTTPS al unirse a un repositorio, desde la consola | Pedido por Adolfo, sin diseñar | después de 2.0.0 |
| P33 | `mcp :show` sin nombre, filtros `--main`/`--knowledge`, `--hide`/`--reveal` | Decidido por Adolfo, sin diseñar | después de 2.0.0 |
| P34 | El comando sugerido para definir una variable debe ocultar el valor en todas las variantes | Pedido por Adolfo, sin diseñar | después de 2.0.0 |
| P35 | En proyectos, una familia desconocida solo avisa hasta que algo falla por incompatibilidad | Pedido por Adolfo, sin diseñar | después de 2.0.0 (por confirmar) |

---

## P01. Mudanza del proyecto local

**Origen:** Adolfo, 2026-12-31: va a mover el proyecto de ubicación. La ruta nueva no
consta.

**Nota (2026-12-31):** el proyecto ya corre en WSL2 (Ubuntu 26.04.1) en
`/home/a-cubica-r/dev/projects/TRAMA-PROJECT`; la copia antigua en `D:\` no se usa.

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

**Decidido en ADR0006 (2026-12-31):** sintaxis y alcance de `mcp :add`.

**Cerrado (2026-12-31, 2.0.0 pieza 5 / PLN0029):** `mcp :add`, `mcp :show` y `mcp :remove` implementados según ADR0006 y PLN0029 (formas, parser estricto, referencias/secretos/defectos, escritura exclusiva, salida con comandos Bash/PowerShell, `--json`, `W_MCP_VAR_CLAUDE_EMPTY`; `:show` enmascara secretos; `:remove` con confirmación y sin tocar estado ni agentes). `server.json` se hizo en la pieza 6 (PLN0030). Queda publicado con la 2.0.0.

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

**Decidido en ADR0006 (2026-12-31):** `"format": "<familia>-<versión>"`; 1 y 2 quedan `-1` y `-2`. **Hecho (pieza 2, PLN0026, sin publicar):** el formato se entiende como familia y versión y una familia desconocida pide actualizar. **Hecho (pieza 3, PLN0027, sin publicar):** `cherenkov` queda registrada tras la familia numérica; Trama escribe solo `cherenkov-1` en los siete tipos de archivo y `project :migrate` lleva a Cherenkov en un comando proyectos de 1.0, 1.2 y 1.7 (el paso solo cambia `format` de primer nivel, conserva el resto de bytes y el salto final; Trama 1.7.0 responde «formato inválido» ante Cherenkov y los docs lo explican). **Abierto:** nada en esta pieza; P05 cubre los instaladores.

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

**Decidido en ADR0006 (2026-12-31).** **Hecho (pieza 2, PLN0026, sin publicar):** el registro solo acepta migraciones al sucesor inmediato. **Hecho (pieza 3, PLN0027, sin publicar):** cadena completa `-1 → -2 → cherenkov-1` (loom y MCP) y `-1 → cherenkov-1` (knowledge, pointer, state, ledger, config), sin migración hacia atrás; los formatos antiguos se leen, `:doctor`/`:status` avisan con código 0 y el resto de comandos de proyecto se detienen con `E_MIGRATE_PENDING` salvo `loom :pull`, `loom :push` (avisa), `project :join`, `project :migrate`, `help`, `--version`, `config` y autocompletado; `error.migrate.pending_pull` y `error.migrate.pointer_remote` guían al compañero que ya migró; la config global entra en `project :migrate` (`kind: config`) y los respaldos previos restauran byte a byte. **Abierto:** P18 y P19 siguen su curso fuera de esta pieza.

## P05. Instaladores con versión elegible

**Decidido (2026-12-19):** `install.ps1` e `install.sh` permitirán fijar la familia, la
versión de Trama y la versión de cada tipo de archivo; lo que no se indique es lo último.
Los pines los resuelve **el instalador**, no el binario: elige la release que escribe esa
combinación y, si ninguna cumple, falla con un mensaje claro.

**Implicaciones:** el instalador necesita saber qué formatos escribe cada release (no se ha
diseñado cómo); hoy ya existe `TRAMA_VERSION`.

**Decidido en ADR0006 (2026-12-31).** **Abierto:** tabla de releases y formatos e implementación.

**Cerrado (2026-12-31, 2.0.0 pieza 7 / PLN0031):** `install.sh` e `install.ps1` tienen la misma tabla de releases entre `# >>> trama release table >>>` y `# <<< trama release table <<<`; resuelven `TRAMA_VERSION`, `TRAMA_FAMILY` y `TRAMA_FORMATS` antes de preguntar, descargar o escribir (errores sin cambios), dicen la versión y formatos elegidos y usan la versión resuelta para el autocompletado. Queda hecho también el pendiente E: en Linux la carpeta por defecto añade un bloque `# >>> trama path >>>` al perfil si no está en `PATH` (sin preguntar y sin bloquear la instalación; con `TRAMA_INSTALL_DIR` solo muestra el comando, y `--uninstall` lo conserva), y en Windows `TRAMA_INSTALL_DIR` fuera del PATH de usuario muestra un comando de PowerShell 5.1 seguro. Queda publicado con la 2.0.0.

**Razón de reunir P02 a P05 en 2.0.0** (Adolfo): los cambios son demasiados para una 1.7.1.
El siguiente paso propuesto es un solo ADR con los cuatro y después el plan para OpenCode.

## P06. Huecos del formato MCP

Encontrados al comparar con 1.7.0; detalle en el análisis de P02.

| Hueco | Situación |
|---|---|
| `timeout` de OpenCode 2.x es un objeto `{startup,catalog,execution}`; Trama solo acepta y escribe un número | **Hecho (pieza 4, PLN0028, sin publicar):** se acepta número u objeto y se traduce a V2; no probado contra OpenCode real |
| Validar las claves OAuth de OpenCode V2 | **Hecho (pieza 4):** se traducen a snake_case |
| Cabeceras mixtas `Bearer ${X}` | **Hecho (pieza 4):** `headers` acepta `Bearer ${X}` |
| `cwd`, OAuth para Claude, importar `server.json` | OAuth común para Claude **hecho (pieza 4)**; `cwd` se rechaza al importar (ADR0006); `server.json` en `mcp :add` **hecho (pieza 6, PLN0030, sin publicar)** |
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

**Decidido (2026-12-31, ADR0006):** va en la 2.0.0. Un MCP ilegible se omite con
`W_MCP_INVALID` y su ruta, y el comando continúa; única excepción, `loom :push` se niega a
publicarlo porque no puede revisar sus secretos.

**Cerrado (2026-12-31, 2.0.0 pieza 1 / PLN0025):** `Pending` omite los MCP dañados (un
formato más nuevo sigue deteniendo); `W_MCP_INVALID` y el hallazgo `mcp.invalid` de doctor
llevan la ruta relativa, el nombre y la razón, sin contenido; `:link`, `:doctor`,
`loom :pull`, `mcp :list` y `project :migrate` continúan y retiran la materialización;
`loom :push` rechaza un MCP cambiado que no sea JSON válido con `E_FORMAT_INVALID` y su
ruta, sin crear commit. Queda publicado junto con el resto de la 2.0.0.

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

Requerían un plan para OpenCode; se cerraron en la pieza 8.

- `CHANGELOG.md` marca `[1.5.2] - unreleased`, pero se publicó el 2026-12-18.
- La clave i18n `warn.mcp.repo_referenced` existe y no se usa.

**Cerrado (2026-12-31, 2.0.0 pieza 8 / PLN0032):** `[1.5.2]` lleva la fecha
`2026-12-18` y `warn.mcp.repo_referenced` se eliminó de `en.go` y `es.go`.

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

## P17. Un MCP con un tipo erróneo se publica sin revisar secretos

**Origen:** revisión de la 2.0.0 pieza 1 (2026-12-31), leyendo el código. Ya ocurría en
1.7.0.

**Qué pasa:** con un archivo MCP que es JSON válido pero tiene un tipo incorrecto (por
ejemplo, un número en `env`), `mcp.HasLiteralSecret` no puede leerlo y devuelve `false`,
así que `loom :push` podría publicar un secreto literal.

**Propuesto:** corregirlo en la pieza de la 2.0.0 que toca el formato MCP.

**Cerrado (2026-12-31, 2.0.0 pieza 4 / PLN0028):** `loom :push` revisa la estructura
del archivo MCP cambiado y rechaza con `E_FORMAT_INVALID` y su ruta relativa (sin mostrar
valores) JSON inválido, raíz no objeto, campo de primer nivel desconocido (`repos` se
admite), tipo erróneo en un campo conocido, clave de override no permitida u `oauth` con
campo desconocido o tipo erróneo; además amplía `E_LOOM_SECRET_SUSPECT` a nombres
sensibles en `args`, cabeceras `--header`/`-H`, `Bearer <literal>`, contraseñas de URL y
consulta/fragmento con valor literal, sin confundir vacío, `true`, `false`, `none`,
`${NOMBRE}`, `Bearer ${NOMBRE}` ni valores de solo referencias. Queda publicado con el
resto de la 2.0.0.

## P18. Un push fallido sin nada más que migrar no se reintenta

**Origen:** revisión de la 2.0.0 pieza 1 (2026-12-31).

**Qué pasa:** `project :migrate` termina como «al día» antes de revisar los commits de
migración sin subir. Si un push falló y no queda nada por migrar, reejecutarlo no lo
reintenta.

**Mientras tanto:** hacer `git push` en ese repo.

---

## P19. Configuración global con familia desconocida

**Origen:** revisión de la 2.0.0 pieza 2 (2026-12-31).

**Qué pasa:** una configuración global con una familia desconocida se ignora con el aviso
«formato más nuevo que el admitido»; solo `config :lang <código>` se detiene y pide
actualizar Trama. ADR0006 dice que una familia desconocida detiene.

**Cerrado (2026-12-31):** Adolfo decidió mantener el comportamiento de la 2.0.0: se
ignora, se avisa y se sigue con los valores por defecto. ADR0006 corregido; la SPEC ya lo
decía así.

---

## P20. «Al día» no recuerda publicar el loom

**Origen:** revisión de la 2.0.0 pieza 3 (2026-12-31).

**Qué pasa:** al reejecutar `project :migrate` sin nada pendiente, el comando dice «al día»
y no recuerda que el loom migrado aún necesita `loom :push`. `project :status` sí muestra
los cambios locales.

**Propuesto, sin decidir:** que la salida «al día» lo recuerde.

## P21. El paso `-1 → -2` reescribe el archivo completo

**Origen:** revisión de la 2.0.0 pieza 3 (2026-12-31).

**Qué pasa:** en manifiestos de 1.0 y archivos MCP de 1.2, el paso `-1 → -2` reescribe todo
el documento (orden de claves y escape de `&`) con el mismo contenido. Solo el paso a
Cherenkov conserva los bytes.

**Propuesto, sin decidir:** dejarlo así.

## P22. Configuración global pendiente con el loom sucio

**Origen:** revisión de la 2.0.0 pieza 3 (2026-12-31).

**Qué pasa:** si lo único pendiente es la configuración global y el loom tiene cambios sin
comitear, `project :migrate` se detiene (`E_LOOM_DIRTY`), aunque esa migración no toca el
loom.

**Propuesto, sin decidir:** migrar la configuración sin exigir el loom limpio.

## P23. Aviso de `${` en `args` al migrar un MCP

**Origen:** revisión de la 2.0.0 pieza 3 (2026-12-31); PLN0027 lo dejó fuera de alcance.

**Qué pasa:** ADR0006 pide que el migrador detecte y avise una definición con `${` en `args`
que no sea `${NAME}`. La migración de MCP todavía no lo hace.

**Propuesto, sin decidir:** añadirlo en la pieza 4.

**Cerrado (2026-12-31, 2.0.0 pieza 4 / PLN0028):** `project :migrate` (también
`--dry-run`) avisa `W_MCP_ARGS_REF` (`name`, `path`) por cada MCP pendiente cuyo `args`
tenga un `${` que no abra `${NOMBRE}`; no muestra el argumento y no impide migrar.
Queda publicado con el resto de la 2.0.0.

---

## P24. Secretos literales que `:link` y `mcp :list` muestran

**Origen:** revisión de la 2.0.0 pieza 4 (2026-12-31); PLN0028 lo dejó fuera de alcance.

**Qué pasa:** un secreto escrito a mano en `args` o en la consulta de la URL se sigue
escribiendo con `:link` y mostrando con `mcp :list`; solo `loom :push` lo detiene.

**Propuesto, sin decidir:** invalidar la definición al enlazar.

**Parcial en la pieza 5 (PLN0029, sin publicar):** `mcp :show` enmascara con `***`
todo lo que `mcp :add` convertiría o rechazaría en `command`, `args`, `url`, `oauth` y
overrides (y el valor tras una bandera sensible aunque empiece por `-`), en texto y
`--json`. Sigue abierto para `:link` y `mcp :list`, que aún muestran o escriben un
secreto literal escrito a mano en `args` o en la consulta de la URL.

## P25. Secretos que `loom :push` no detecta

**Origen:** revisión de la 2.0.0 pieza 4 (2026-12-31).

**Qué pasa:** no se detectan secretos dentro de texto JSON o de una cadena de conexión en
`args`, valores que empiezan por `-` ni nada en `command`.

**Propuesto, sin decidir:** ampliar la comprobación; mientras tanto, revisar el loom antes
de publicar.

---

## P26. `sh -c` con asignación de secreto pierde la orden

**Origen:** revisión de la 2.0.0 pieza 5 (2026-12-31).

**Qué pasa:** con `sh -c "API_KEY=<secreto> server"`, `mcp :add` guarda la referencia pero
descarta ` server` sin avisar, y la definición queda rota. El secreto no se filtra.

**Propuesto, sin decidir:** corregirlo en la pieza 6 (el coordinador lo está pidiendo).

**Cerrado (2026-12-31, 2.0.0 pieza 6 / PLN0030):** solo en `mcp :add`, para un argumento sensible `NOMBRE=valor` o `--bandera=valor` cuyo valor (sin `Bearer ` inicial) tiene espacios, `; & | < >`, salto de línea, comilla inversa o `$(`: un argumento se conserva entero solo si lo que va antes del primer separador es una referencia (o `true`/`false`/`none`) y no está vacío, y nada de lo que va después contiene un valor literal (secreto, asignación, credenciales de URL, `Bearer` o cabecera); si no, se rechaza con `E_MCP_SECRET` sin mostrar el valor: pide `${NOMBRE}` cuando el prefijo está vacío o es literal, y avisa de la mezcla cuando ya es una referencia. Un valor vacío aislado (`API_KEY=`) se comporta como antes. `knowledge :import` no cambia. Queda publicado con la 2.0.0.

## P27. Secretos que `mcp :add` no detecta

**Origen:** revisión de la 2.0.0 pieza 5 (2026-12-31).

**Qué pasa:** no detecta `-k <secreto>` ni un token sin prefijo conocido dentro de la ruta
de una URL. Además, `Bearer ( <token>` sigue guardando el token, y en `echo "Bearer ${T}"`
se renombra la variable y se pierde una comilla; ambos casos ya ocurrían antes de la pieza 6.

**Propuesto, sin decidir:** dejarlo documentado y revisar el loom antes de publicar.

## P28. Valores corrientes convertidos o rechazados

**Origen:** revisión de la 2.0.0 pieza 5 (2026-12-31).

**Qué pasa:** algunos valores corrientes se convierten en variables o se rechazan, por
ejemplo `--no-auth srv` o un marcador como `sk-your-key`.

**Propuesto, sin decidir:** afinar las reglas de detección.

## P29. Lista parcial de variables que Claude Code lee vacías

**Origen:** revisión de la 2.0.0 pieza 5 (2026-12-31).

**Qué pasa:** `W_MCP_VAR_CLAUDE_EMPTY` solo cubre los cinco nombres que la documentación de
Claude Code da como ejemplos.

**Propuesto, sin decidir:** ampliar la lista si se publica una completa.

---

## P30. `< /dev/null` cuenta como terminal

**Origen:** revisión de la 2.0.0 pieza 6 (2026-12-31).

**Qué pasa:** la entrada redirigida desde `/dev/null` es un dispositivo de caracteres y se
toma como terminal: `mcp :add` hace sus preguntas y toma la falta de respuesta como «no».

**Propuesto, sin decidir:** distinguir un terminal real de otros dispositivos.

---

## P31. Tabla de releases frente a GitHub

**Origen:** revisión de la 2.0.0 pieza 7 (2026-12-31).

**Qué pasa:** la tabla de los instaladores omite 1.3.0 (consta como nunca publicada) e
incluye 1.5.2, que `CHANGELOG.md` marca `unreleased` (P12 dice que se publicó el
2026-12-18).

**Sin decidir:** comprobar ambas contra las releases de GitHub antes de publicar la 2.0.0.

**Cerrado (2026-12-31, 2.0.0 pieza 8 / PLN0032):** Claude comprobó con la API
pública de GitHub las 15 releases publicadas (1.0.0, 1.0.1, 1.1.0, 1.2.0, 1.2.1,
1.3.1, 1.3.2, 1.4.0, 1.5.0, 1.5.1, 1.5.2, 1.6.0, 1.6.1, 1.6.2, 1.7.0), iguales a
las filas de la tabla; no existe 1.3.0 y 1.5.2 se publicó el 2026-12-18.

## P32. Elegir SSH o HTTPS al unirse a un repositorio

**Origen:** pedido por Adolfo (2026-12-31).

**Qué se pide:** una opción de la consola de Trama para elegir si al unirse a un
repositorio se usa SSH o HTTPS. El soporte de GitHub CLI queda fuera por ahora.

**Contexto:** el 2026-12-31 un push desde WSL2 falló porque el remoto del clon era HTTPS
y el equipo solo tenía una clave SSH.

**Estado:** sin diseñar. Para después de la 2.0.0.

## P33. `mcp :show` de todos los MCP, con filtros y valores de variables

**Origen:** pedido por Adolfo (2026-12-31).

**Decidido (2026-12-31):**

- `trama mcp :show` sin nombre muestra todos los MCP, separados por capa.
- La capa que se llamó «proyecto» es `main` y se nombra así: los filtros son `--main` y
  `--knowledge <nombre>`.
- `--hide` es el valor por defecto y muestra solo el estado de cada variable:
  `[DEFINED - SET]`, `[DEFINED - UNSET]` o `[UNDEFINED - UNSET]`. DEFINED o UNDEFINED dice
  si la variable existe; SET o UNSET, si tiene un valor.
- `--reveal` muestra los valores reales; donde no hay valor, el estado que corresponda.

Cambia la regla de la 2.0.0 de que Trama solo comprueba la presencia de una variable y
nunca lee su valor (`--reveal` lo lee): al diseñar hay que actualizar la SPEC y las reglas
duras.

**Estado:** sin diseñar. Para después de la 2.0.0.

## P34. Ocultar el valor al definir una variable

**Origen:** pedido por Adolfo (2026-12-31).

**Qué pasa:** el comando que `mcp :add` sugiere para definir una variable oculta lo que se
escribe en Linux (`read -rsp`) y lo muestra en Windows (`Read-Host`). Aparece también en
`docs/{en,es}/mcp.md`.

**Qué se pide:** que el comando oculte el valor secreto mientras se escribe, en todas las
variantes (cada sistema y shell). Confirmado por Adolfo: no se refiere a `mcp :show`.

**Estado:** sin diseñar. Para después de la 2.0.0.

## P35. Familia desconocida en proyectos: avisar en vez de detener

**Origen:** pedido por Adolfo (2026-12-31).

**Qué se pide:** cada versión de Trama exige una familia compatible para los archivos y
ajustes de la aplicación. En los proyectos solo avisa, y exige actualizar únicamente cuando
algo falla por la incompatibilidad.

**Hoy (2.0.0):** un archivo de proyecto con familia desconocida detiene el comando con
`E_FORMAT_NEWER`, según ADR0006 y la SPEC, que no se cambian todavía por este punto.

**Estado:** sin diseñar. Para después de la 2.0.0, salvo que Adolfo diga otra cosa (se le
está preguntando).

---

## Cerrados

| Qué | Cómo quedó |
|---|---|
| Documentación del loom atrasada tras la 1.7.0 | Corregida el 2026-12-31 |
| `--json` mal ubicado y `--all true` | 1.6.1 |
| `README.md` de `adapters/` en el prompt, `E_AGENT_ACTIVE` sin remedio, listas `null` en `--json` | 1.6.2 |
| Guía para adoptar proyectos existentes | 1.6.2, `docs/{en,es}/adopting-existing-projects.md` |
| Importar MCP y permisos legacy; aviso de `skills: ["*"]` | 1.7.0, ADR0005 |
| P02: `mcp :add`, `mcp :show` y `mcp :remove` | 2.0.0 pieza 5, PLN0029 y ADR0006 (sin publicar) |
| P07: un MCP dañado bloquea `project :link` | 2.0.0 pieza 1, PLN0025 y ADR0006 (sin publicar) |
| P17: un MCP con un tipo erróneo se publica sin revisar secretos | 2.0.0 pieza 4, PLN0028 (sin publicar) |
| P23: aviso de `${` en `args` al migrar un MCP | 2.0.0 pieza 4, PLN0028 (sin publicar) |
| P26: `mcp :add` pierde ` orden` en `sh -c "API_KEY=… orden"` | 2.0.0 pieza 6, PLN0030 (sin publicar) |
| P05: instaladores con versión elegible (y pendiente E: PATH en Linux) | 2.0.0 pieza 7, PLN0031 (sin publicar) |
| P12: `[1.5.2]` sin fecha y clave i18n `warn.mcp.repo_referenced` sin uso | 2.0.0 pieza 8, PLN0032 (sin publicar) |
| P19: configuración global con familia desconocida | Decidido el 2026-12-31: se ignora con aviso (comportamiento de la 2.0.0); ADR0006 corregido |
| P31: tabla de releases frente a GitHub | 2.0.0 pieza 8, PLN0032: 15 releases publicadas iguales a la tabla, sin 1.3.0, 1.5.2 del 2026-12-18 |
