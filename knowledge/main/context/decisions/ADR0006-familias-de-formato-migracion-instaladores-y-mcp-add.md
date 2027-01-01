# ADR0006: Trama 2.0.0: familias de formato, cadena de migración, instaladores y `mcp :add`

- **Estado:** Aceptado (Adolfo, 2026-12-31)
- **Fecha:** 2026-12-31

## Contexto

- Cada archivo de Trama lleva `format` como entero (SPEC §4 y §9, ADR0003).
- Adolfo decidió que los formatos se identifiquen por familia y versión, y juntó en la 2.0.0
  los pendientes P02 a P05 de `pending.md`.
- Hoy un servidor MCP se define escribiendo a mano `knowledge/<capa>/mcp/<nombre>.json`.
- El formato canónico solo admite referencias completas `${NAME}` en `env` y `headers`. Las
  de `args` y de la consulta de la URL no se listan ni se traducen a OpenCode.

## Opciones consideradas

1. **Cómo escribir la familia.**
   - `"format": "cherenkov-1"` (elegida). Trama 1.7.0 responde «formato inválido» y no
     «actualiza Trama»; no modifica nada.
   - `"format": 3` más un campo `family`: 1.7.0 daría el mensaje correcto, pero quedaría
     para siempre un número sin significado en cada archivo.
2. **Alcance del cambio de familia.** Mover solo los formatos que cambian (evita commits en
   los repos de código) o mover todos a la vez (elegida por Adolfo).
3. **Compatibilidad.** Escribir varias familias (multiplica código y pruebas) o escribir solo
   la actual y conservar la cadena de migradores (elegida).
4. **Salida de `mcp :add`.** Escribir también los archivos de cada agente, o solo el formato
   canónico y traducir al enlazar (elegida: sirve a varios agentes con una sola definición).
5. **Variable faltante al enlazar.** Bloquear (un servidor detendría todo el proyecto) o
   avisar y continuar (elegida).
6. **Qué funciones MCP entran.** Todo lo que algún agente admita (obliga a reglas por
   agente) o solo lo que admite la mayoría de modelos y agentes (elegida por Adolfo).
7. **Valores por defecto.** Guardarlos en el loom o usarlos solo como sugerencia al añadir
   (elegida).

## Decisión

### Nombre de formato
- Un texto `<familia>-<versión>`, p. ej. `"format": "cherenkov-1"`. Familia: una palabra en
  minúsculas, nombre de un fenómeno físico, sin orden. Versión: entero desde 1, sin ceros a
  la izquierda.
- La familia es global: si un formato cambia de familia, cambian todos. Cada tipo de archivo
  (`loom.json`, `knowledge.json`, MCP, puntero, `state.json`, ledger y configuración global)
  lleva su propio contador de versión.
- Los formatos 1 y 2 siguen siendo números en disco, no tienen familia y se muestran `-1` y
  `-2`.

### Migración y compatibilidad
- Cada familia o versión migra solo desde su predecesora inmediata. La cadena hacia adelante
  no tiene límite y no hay migración hacia atrás.
- `project :doctor` detecta las versiones y `project :migrate` lo actualiza todo.
- El binario lee y escribe solo la familia actual y la última versión de cada archivo. Con un
  formato anterior, `:doctor` avisa y los comandos piden migrar (`loom :pull` y
  `project :join` siguen funcionando). Con una familia desconocida, se detiene y pide
  actualizar Trama.
  Excepción (decidida por Adolfo el 2026-12-31, P19): una configuración global personal con
  familia desconocida no detiene; se ignora con un aviso y se sigue con los valores por
  defecto.

### Instaladores
- Permiten elegir familia, versión de Trama y versión por archivo. Lo no indicado usa lo
  último. El instalador elige la release que cumple; si ninguna cumple, no cambia nada.

### `mcp :add`
- `trama mcp :add [--file <ruta>] [--name <nombre>] [--knowledge <capa>] [--dry-run]`.
- Entrada: bloque de un README, archivo o bloque pegado. Distingue un bloque completo
  (`mcpServers`, `servers`, `mcp`) de una sola entrada. Nunca recibe el bloque como argumento.
- Acepta stdio, npm (`npx`, que es stdio) y HTTP. Rechaza SSE y WebSocket con un mensaje
  claro; `knowledge :import` también los omite con aviso.
- Rechaza `cwd` y sugiere la ruta completa en `args`, o una variable `${NAME}` si la ruta
  cambia entre personas. Siguen rechazados `headersHelper`, `envFile` e `inputs`.
- Acepta también un `server.json` del registro: paquetes npm como `npx -y <paquete>@<versión>`
  y `remotes` Streamable HTTP. Si hay varios, pregunta cuál. Pregunta si incluir cada
  variable opcional (sin terminal no la incluye y la lista). Los tipos `mcpb`, `pypi`, `oci`
  y `nuget` se rechazan nombrando el tipo.
- Escribe solo el formato canónico. No toca archivos de agentes ni pide confianza.
- Termina con las variables necesarias (definidas o no), un comando para definir cada una que
  falte y el siguiente comando: `trama project :link`, o `trama agent :add <agente>` si no
  hay ningún agente activo.

### Referencias a variables
- `env`: solo `${NAME}` completo.
- `headers`: `${NAME}` o `Bearer ${NAME}`.
- `args` y `url`: `${NAME}` en cualquier posición. Una URL puede empezar por `${NAME}`.
- Todas cuentan en `References()`.
- `project :link` declara **siempre el mismo nombre** de variable de la definición canónica,
  en la sintaxis de cada agente (Claude Code `${NAME}`, OpenCode `{env:NAME}`), y **nunca
  escribe un valor**. Asignar la variable de entorno es responsabilidad del usuario. Si
  falta, solo avisa (`W_MCP_VAR_MISSING`).

### Valores por defecto `${VAR:-valor}`
- Son solo una sugerencia. `mcp :add` guarda `${VAR}` y muestra el valor como sugerido para
  que el usuario lo asigne, salvo que parezca un secreto (por el nombre de la variable,
  clave, bandera o parámetro, o por estar en `Authorization` o en las credenciales de la
  URL). Ningún valor por defecto se guarda en el loom; el formato canónico sigue sin
  admitirlos.
- Igual con el `default` de un `server.json`.

### OAuth
- `oauth` en la raíz de la definición, solo con lo que admiten ambos agentes: `clientId`,
  `scope`, `callbackPort` y `authServerMetadataUrl`. `clientId` es literal: es público y
  Claude Code no documenta referencias dentro de `oauth`.
- El `opencode.oauth` existente sigue valiendo solo para OpenCode y reemplaza al común.
- OpenCode 1.x no tiene `authServerMetadataUrl`; se avisa.

### Archivo MCP dañado (P07)
Un MCP ilegible se omite con `W_MCP_INVALID` y su ruta, y el comando continúa. Única
excepción: `loom :push` se niega a publicarlo, porque no puede revisar sus secretos.

## Consecuencias

- Una definición MCP sirve a todos los agentes enlazados.
- La migración a Cherenkov pide un commit y un push en cada repo de código de cada proyecto.
- Trama 1.7.0 no explica por qué no lee un archivo Cherenkov.
- Una definición existente con `${` en `args` que no sea `${NAME}` deja de ser válida; el
  migrador debe detectarlo y avisar.
- Un loom puede pedir cualquier variable del miembro en la URL de un servidor remoto, igual
  que hoy en `headers`; los remotos no piden confianza. Revisar el loom sigue siendo la
  defensa y `docs/security.md` debe decirlo.
- En Windows, `cmd /c` recibe los argumentos ya expandidos por Claude Code; hay que probar
  valores con `&` y `|`.
- La sugerencia de un valor por defecto solo la ve quien añade el servidor; los demás
  miembros tienen que asignar la variable igualmente.
- Una variable sin asignar llega al servidor como el texto `${VAR}` en Claude Code y vacía en
  OpenCode.
- Los servidores SSE y WebSocket, o que necesiten `cwd`, no se pueden definir en el loom.
- Queda por diseñar la tabla de releases y formatos de los instaladores.

## Enmiendas

- **[V1] 2026-12-31 (2.1.0):** en un proyecto, una familia desconocida avisa y permite leer;
  escribir, migrar y publicar siguen deteniéndose. Ver ADR0007, C4.
