# ADR0004: Autocompletado con tab y ayuda detallada de la CLI

- **Estado:** Aceptado
- **Fecha:** 2026-12-18

## Contexto

La CLI de Trama (`trama <subject> :<action> [--<modifier> "<value>"]… "<argument>"`,
SPEC §5) no ofrece autocompletado: hay que recordar sujetos, acciones con `:`,
modificadores y valores permitidos, y escribir a mano rutas, nombres de repos,
skills, capas, agentes o servidores MCP.

La ayuda actual (`--help` global, por sujeto y por acción) muestra una línea por
sujeto o acción, el uso, los modificadores con sus valores por defecto y un solo
ejemplo. No explica qué hace cada modificador ni remite a guías.

Hechos que condicionan la decisión:
- La tabla de comandos ya es dato (`grammar.Commands`): sujeto, acción, si lleva
  argumento, modificadores, valores enumerados y valores por defecto.
- Reglas duras: solo biblioteca estándar; el código de la herramienta no depende de
  bash ni de PowerShell; todo texto al usuario va por clave de diccionario en `en` y
  `es`; los tests comparan claves y códigos.
- Plataformas: Linux y Windows 10/11. En Linux se usan bash, zsh y fish; en Windows,
  PowerShell 5.1 y 7.
- Las consolas ya completan rutas del sistema de archivos de forma nativa; el usuario
  espera ese mismo comportamiento cuando un argumento o modificador es una ruta.

## Opciones consideradas

1. **Scripts estáticos por shell** con sujetos, acciones y valores fijos: simples,
   pero se desincronizan con la tabla en cada versión y no conocen los repos, skills
   o capas del proyecto.
2. **Script corto por shell que delega en Trama (completado dinámico)** (elegida):
   el script solo pasa la línea a un subcomando oculto y Trama responde a partir de
   `grammar.Commands` y del estado local. Un solo lugar de verdad, sin dependencias.
3. **Biblioteca externa de CLI** (tipo cobra): trae completado y ayuda hechos, pero
   rompe la regla de cero dependencias y obligaría a reescribir la gramática.

Para la ayuda:
1. **Solo describir cada modificador:** barato, pero sigue sin ejemplos ni guías.
2. **Ayuda completa por acción y temas de ayuda** (elegida).

## Decisión

**Autocompletado dinámico** para PowerShell (5.1 y 7), bash, zsh y fish:

- `trama config :completion <shell>` (`powershell`, `bash`, `zsh`, `fish`) imprime el
  script de registro para esa shell; la documentación indica cómo cargarlo en el
  perfil. Trama no edita perfiles ni ejecuta shells: el script es texto generado.
- El script llama a un subcomando oculto, `trama __complete <palabras…>`, que queda
  fuera de la gramática pública, no aparece en `--help` y responde una sugerencia
  por línea, más una indicación final para la shell (por ejemplo «completa rutas»).
- Qué se completa, siempre derivado de `grammar.Commands`:
  - flags globales antes del sujeto, sujetos y `:acciones` del sujeto;
  - modificadores de la acción (sin repetir los ya escritos) y sus valores
    enumerados (`--from repo|path`, `--missing ask|fetch|abort`, etc.);
  - **rutas**: los argumentos y modificadores marcados como ruta (por ejemplo
    `--dir`, `--path`, `knowledge :import --from path`) delegan en el completado
    nativo de archivos y carpetas de cada shell, igual que al navegar por rutas;
  - **valores del proyecto**: nombres de repos, skills, capas de conocimiento,
    agentes, servidores MCP, builtins e idiomas, leídos del estado local
    (`.trama/state.json`, `loom.json`, `knowledge.json`, MCP).
- La tabla de comandos gana un campo de tipo de valor por argumento y modificador
  (`free`, `path`, `repo`, `skill`, `knowledge`, `agent`, `mcp`, `builtin`, `lang`)
  para saber qué completar.
- `__complete` solo lee: no escribe, no usa red, no ejecuta git ni servidores MCP,
  no lee valores de variables de entorno y, si falla o no hay proyecto, devuelve
  solo lo estático sin mensajes de error.

**Ayuda detallada:**

- `trama <subject> :<action> --help` muestra descripción larga, cada modificador
  con su explicación, valores permitidos y valor por defecto, el argumento, varios
  ejemplos y comandos relacionados. `trama <subject> --help` añade una línea por
  acción y un ejemplo típico.
- Nuevo sujeto `help` con temas: `trama help :<tema>` (por ejemplo `:layers`,
  `:mcp`, `:completion`, `:modes`) muestra una guía breve en consola y remite a la
  documentación de `docs/{en,es}/`. `trama help` sin acción lista los temas.
- **Alias de ayuda:** además de `--help`, se aceptan `-help`, `--h`, `--?`, `-h`, `-?`, `/h` y
  `/?` en las mismas posiciones que `--help` (global, tras el sujeto o tras la
  acción). Los alias existen **solo para la ayuda**: ningún otro flag o modificador
  gana formas cortas ni con `/`. La ayuda, los mensajes y el completado sugieren
  únicamente `--help`; los alias son válidos pero no se anuncian.
- **Escritura errónea:** un token que parece un intento de ayuda y no es ninguna de
  las formas válidas (por ejemplo `--hlep`, `/help`, `-H`, `--ayuda`) falla con
  `E_CLI_UNKNOWN_FLAG` y el mensaje sugiere `--help`. El resto de flags desconocidos
  sigue fallando igual que hoy.
- **`--help` cierra la línea:** `--help` (o un alias) debe ser el último token. Si
  después se escribe cualquier cosa (`trama repo :add --help "x"`,
  `trama project --help :join`, `trama --help project`), Trama no muestra ayuda ni
  ejecuta nada: falla con el código nuevo `E_CLI_HELP_TRAILING` (salida 2), cuyo
  mensaje dice que `--help` no se ejecuta con texto adicional y muestra la forma
  correcta (por ejemplo `trama project :join --help`). Hoy ese texto extra se ignora
  en silencio. Lo que va **antes** de `--help` (flags globales, sujeto, acción,
  modificadores) sigue siendo válido.
- **Sujeto y acción se validan antes de la ayuda:** `trama <sujeto-desconocido>
  --help` falla con `E_CLI_UNKNOWN_SUBJECT` y una acción desconocida con
  `E_CLI_UNKNOWN_ACTION`; en ambos casos el mensaje sugiere el nombre válido más
  parecido, si lo hay.
- Todo texto por clave de diccionario en `en` y `es`. Un test recorre
  `grammar.Commands` y falla si falta alguna clave de descripción, modificador o
  ejemplo en cualquiera de los dos idiomas.

Versión: cambio puntual de estructura (un flujo nuevo de la CLI), así que según
ADR0003 sale como **vx.N.x** (1.5.0 si se publica después de 1.4.0).

## Consecuencias

- Se gana: descubrimiento de comandos sin salir de la consola, menos errores
  `E_CLI_*`, y completado que nunca se desincroniza porque sale de la misma tabla.
- Se paga: cuatro plantillas de script que hay que probar a mano en cada shell (el
  formato de completado de PowerShell 5.1 y 7 y el de zsh difieren), y un volumen
  grande de claves de diccionario nuevas en dos idiomas.
- La SPEC debe actualizarse (§5 gramática, ayuda y alias de `--help`, §6.7 `config :completion`, nuevo
  sujeto `help`) antes de implementar.
- Más difícil: cada acción o modificador nuevo exige ahora su tipo de valor, sus
  textos de ayuda y sus ejemplos en `en` y `es`; el test lo hace obligatorio.
- `-?` y `/?` pueden ser expandidos por el globbing de bash o zsh si existe un
  archivo que coincida (por ejemplo `-x` en la carpeta actual o `/a` en la raíz); la
  ayuda de consola de esas shells recomienda `--help` o citar el alias. En
  PowerShell no hay expansión.
- Queda pendiente: cmd.exe no se soporta (no tiene completado programable); el
  rendimiento de `__complete` en proyectos grandes debe medirse (objetivo: respuesta
  perceptiblemente inmediata).

## Anexo A — Comportamiento esperado del autocompletado (validado 2026-12-18)

Reglas generales: solo se sugiere lo que la gramática acepta en esa posición; si
nada coincide no se sugiere nada (sin relleno con archivos salvo en valores de tipo
ruta); los alias de ayuda nunca se sugieren; en PowerShell, zsh y fish cada
sugerencia lleva su descripción corta en el idioma activo (bash solo muestra nombres).

| # | Entrada | Resultado |
|---|---|---|
| 1 | `trama <TAB>` | `project loom repo agent skill knowledge mcp config help` |
| 2 | `trama pr<TAB>` | completa `project` |
| 3 | `trama -<TAB>` / `trama --<TAB>` | `--help --version --lang --colorfull --offcolor --json` |
| 4 | `trama --lang <TAB>`, `trama config :lang <TAB>` | `en es` |
| 5 | `trama project <TAB>` | `:new :join :link :unlink :status :doctor :migrate :builtins` (con `-` → `--help`) |
| 6 | `trama project :j<TAB>` | `:join` |
| 7 | `trama help <TAB>` | los temas (`:layers :mcp :completion :modes`…) |
| 8 | `trama project :join --<TAB>` | `--from --dir --help` |
| 9 | `trama project :join --from <TAB>` (o `--from=<TAB>`) | `loom repo` |
| 10 | `trama project :join --from loom --<TAB>` | `--dir --help` (no repite) |
| 11 | `trama project :migrate --dry-run=<TAB>` | `true false` |
| 12 | `trama knowledge :import --as <TAB>` | `knowledge documents tools` |
| 13 | `trama project :join --dir <TAB>` | solo carpetas, completado nativo (`./re` → `./repos/`, `..\`, `~`, absolutas; comillas por la shell; `\` en Windows) |
| 14 | `trama skill :add --from path --path <TAB>` | carpetas |
| 15 | `trama knowledge :import --from path <TAB>` | archivos y carpetas; con `--from repo`, los repos del proyecto |
| 16 | `trama repo :remove <TAB>` | repos del manifest |
| 17 | `trama skill :enable <TAB>` / `--knowledge <TAB>` | skills del pool / capas |
| 18 | `trama knowledge :assign <TAB>` / `--to <TAB>` | repos / capas |
| 19 | `trama mcp :enable <TAB>` | servidores MCP |
| 20 | `trama agent :add <TAB>` / `--mode <TAB>` | drivers (`claude opencode`) / `repo project` |
| 21 | `trama project :builtins --disable <TAB>` | builtins |
| 22 | URL o texto libre (`repo :add`, `loom :relocate`, `--message`) | nada |
| 23 | `trama repo :remove foo <TAB>` | nada (tras el argumento no cabe nada) |
| 24 | Fuera de un proyecto o con estado dañado | solo lo estático, sin errores ni mensajes |
| 25 | Siempre | sin red, git ni MCP; si leer el estado tarda demasiado, solo lo estático |
| 26 | Tras `--help` o un alias | nada |

## Anexo B — Errores de la ayuda (validado 2026-12-18)

| # | Entrada | Resultado |
|---|---|---|
| 1 | `trama repo :add --help "url"` | `E_CLI_HELP_TRAILING`; sugiere `trama repo :add --help` |
| 2 | `trama project --help :join` | `E_CLI_HELP_TRAILING`; sugiere `trama project :join --help` |
| 3 | `trama --help project` | `E_CLI_HELP_TRAILING`; sugiere `trama project --help` |
| 4 | `trama -h --json` | `E_CLI_HELP_TRAILING`; `trama --json -h` sigue siendo `E_CLI_FLAG_CONFLICT` |
| 5 | `trama project :join --hlep` / `/help` / `-H` | `E_CLI_UNKNOWN_FLAG`; sugiere `--help` |
| 6 | `trama repo :add --name x --help` | ayuda de `repo :add` |
| 7 | `trama --lang es project :join /?` | ayuda en español |
| 8 | `trama proyecto --help` | `E_CLI_UNKNOWN_SUBJECT`; el sujeto se valida antes de la ayuda y se sugiere el más parecido (`project`) |
| 9 | `trama project :jion --help` | `E_CLI_UNKNOWN_ACTION`; sugiere `:join` |
| 10 | `trama project :join -help` | ayuda de `project :join` (`-help` es alias válido) |

## Enmiendas

### [V1] 2026-12-18 — corrección de los scripts de autocompletado (PLN0020)

Las pruebas manuales posteriores a 1.5.0 encontraron fallos en los scripts de
registro que las pruebas de contenido no detectaban:

1. `completion.ps1` descartaba todas las sugerencias cuando la última línea era
   `:none` (el binario siempre termina así), de modo que Tab no ofrecía nada y
   PowerShell recurría a las rutas.
2. Windows PowerShell 5.1 elimina los argumentos vacíos al llamar a un
   ejecutable; con `trama loom ` + Tab, Trama recibía solo `loom` y volvía a
   ofrecer `loom`.
3. `completion.fish` tenía el mismo retorno temprano con `:none`.
4. bash separa palabras en `:` (`COMP_WORDBREAKS`), así que `loom :pu` llegaba
   como `loom`, `:` y `pu` y no producía sugerencias.
5. zsh unía las palabras en un solo argumento y `_describe` interpretaba `:` de
   los valores `:accion` como separador porque no se escapaba.

**Cambio:** `:none` significa «sin delegación a rutas» y nunca oculta las líneas
de sugerencias; solo `:files` y `:dirs` delegan al completado nativo de rutas. Los
scripts corrigen los cinco fallos (PowerShell conserva la palabra vacía según la
versión y `$PSNativeCommandArgumentPassing`; bash reconstruye las palabras desde
la línea y recorta de `COMPREPLY` el prefijo ya escrito; zsh pasa cada palabra por
separado y escapa `:`; fish elimina el retorno con `:none`). La SPEC 0.8.2 (§5.3)
precisa el significado de `:none`.

**Exigencia de pruebas de comportamiento:** cada script de shell debe tener una
prueba que cargue el script embebido en su shell y compruebe las sugerencias
reales usando un binario compilado en un directorio temporal; se omite solo si
esa shell no está instalada. En PowerShell se usa `TabExpansion2`; en bash, zsh y
fish, su maquinaria de completado equivalente. Casos mínimos: `trama `,
`trama lo`, `trama loom `, `trama loom :pu`, `trama loom :push `,
`trama loom :push --m`, `trama config :completion `, `trama --lang ` y
`trama skill :add --path `. Los tests deben fallar con los scripts anteriores y
pasar con los corregidos.

**Límites de Windows PowerShell 5.1 que quedan:** con solo `-` o `--` escritos no
aparecen sugerencias (con una letra más, `--m`, sí); si Trama no tiene nada que
ofrecer, PowerShell muestra rutas.

### [V2] 2026-12-18 — el instalador activa el autocompletado con consentimiento (PLN0021)

**Motivo.** Lo decidido en ADR0004 dejaba el autocompletado a mano: tras instalar
había que editar el perfil, y en la práctica quedaba sin activar. Adolfo pidió que
el instalador pregunte, y que si no se puede activar se detenga sin cambiar nada
(decisiones A–D de PLN0021). El binario `trama` mantiene la regla de no editar
perfiles, pero el instalador sí puede hacerlo con consentimiento explícito y un
bloque marcado y reversible (E–M).

**Enmienda.** Se precisa la frase de ADR0004 «Trama no edita perfiles ni ejecuta
shells»: **el binario** `trama` sigue sin editar perfiles, sin ejecutar shells y
sin cambiar `config :completion`; **solo los instaladores** `install.ps1` e
`install.sh` pueden añadir o quitar el bloque marcado de Trama en el perfil de la
shell, y solo con consentimiento. El instalador sigue sin ejecutar el binario
descargado (SPEC §14).

Reglas de la enmienda:

- **(E) Solo el instalador, con consentimiento.** `config :completion` no cambia.
- **(F) Preguntar y evaluar antes de descargar.** Un bloqueo impide toda la
  instalación y deja sin cambios el binario, el `PATH` y el perfil. Para seguir se
  repite el instalador; sin autocompletado se responde que no.
- **(G) Pregunta:** `Enable tab completion for <shell>? It adds a marked block to
  <file>. [y/N]`. Enter conserva el estado actual: si el bloque ya existe, el
  valor por defecto es `[Y/n]`. Un «no» explícito quita el bloque de Trama si
  existe.
- **(H) Modo no interactivo:** `TRAMA_COMPLETION=yes|no|ask` (por defecto `ask`;
  otro valor es error). Sin terminal o con `CI` definida, `ask` no pregunta ni
  toca nada y muestra cómo activarlo. `yes` aplica las mismas comprobaciones y se
  detiene ante un bloqueo; `no` equivale a responder que no.
- **(I) Bloque marcado** entre `# >>> trama completion >>>` y
  `# <<< trama completion <<<`, solo ASCII: llama al binario por su ruta absoluta
  bien entrecomillada y solo si existe, y pide el script a Trama en cada inicio
  (no copia su contenido). Reinstalar reemplaza el bloque sin duplicarlo; si
  falta una de las dos marcas, no se modifica el archivo y se avisa.
- **(J) Configuración manual previa:** una línea activa con
  `trama config :completion` impide agregar el bloque y se avisa; el script
  completo pegado (`Register-ArgumentCompleter -Native -CommandName trama` o
  `_trama_complete`) se avisa como posiblemente desactualizado. Nunca se borra lo
  que no puso el instalador; con un «no» se indica qué línea quitar.
- **(K) Escritura segura:** conserva el resto del contenido byte a byte, la
  codificación (con o sin BOM, UTF-16 incluido), los finales de línea y los
  permisos; si el archivo es un enlace escribe a través de él; copia previa en
  temporal y restauración si falla la escritura.
- **(L) Desinstalar** quita solo el bloque (o el archivo propio de fish) y deja el
  resto; no borra el perfil ni su carpeta.
- **(M) Orden:** validar parámetros → preguntar → evaluar → descargar y verificar
  → instalar → escribir el perfil. Si la escritura del perfil falla al final pese
  a las comprobaciones, el binario queda instalado, se restaura el perfil y se
  informa del comando manual.

Detalle de bloqueos y soporte por plataforma en SPEC §6.7, §14 y PLN0021. Los
bloqueos siempre informan en cuatro partes: qué lo impide; que no se instaló ni
cambió nada; el comando exacto y su efecto si existe; y cómo seguir.

### [V3] 2026-12-18 — precisiones de la revisión R1 (PLN0021)

Correcciones de comportamiento tras la revisión R1:

- El bloqueo se muestra en cuatro líneas (una por parte) y el comando exacto va
  solo en su línea para copiarlo.
- En Windows la pregunta es **una sola** cuando hay 5.1 y 7: se hace por la
  consola actual, nombra todos los archivos que se van a tocar y la respuesta se
  aplica a la otra consola si su entorno lo permite. Si falla la consulta del
  motor o la ruta del perfil, solo se detiene cuando se aceptó el autocompletado;
  en los demás modos avisa y sigue instalando. El ejecutable propio se toma de
  `$PSHOME` (`powershell.exe`/`pwsh.exe`), con el proceso como respaldo.
- Un perfil que solo contiene el bloque queda como archivo vacío existente (no
  se borra); un perfil existente de 0 bytes se maneja en las cuatro
  codificaciones. Si la escritura falla se conserva la copia previa con su ruta
  y se dice si se restauró o no; si en Linux falla la copia previa, no se
  escribe.
- En Linux, si el `rc` ya existe solo importan el archivo y su sistema de
  archivos (la carpeta puede no ser escribible); un NixOS con perfil editable no
  se bloquea (solo el enlace a `/nix/store` o la falta de escritura). `ZDOTDIR`
  se consulta con `zsh -c` cuando está disponible. La sugerencia de `noexec`
  propone otra carpeta y un comando `curl … | sh` con `TRAMA_INSTALL_DIR`,
  indicando que debe permitir ejecución y estar en `PATH`.
