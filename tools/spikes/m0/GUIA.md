# Guía de los spikes S2 y S3 (M0)

Esta guía la ejecuta el usuario. No hace falta administrador ni Modo Desarrollador: los
montajes usan *junctions* (`mklink /J`), no enlaces simbólicos.

## 0. Preparación

Desde `D:\USER\ADOLFO\Projects\TRAMA-PROJECT\loom\tools\spikes\m0`:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\setup.ps1
```

El script crea dos variantes:

| Variante | Carpeta del proyecto (donde se abre el agente) |
|---|---|
| sin espacio | `...\m0\plain\repos\demo` |
| con espacio | `...\m0\with space\repos\demo` |

Cada variante tiene:

- `loom\knowledge\main\AGENTS.md`: conocimiento compartido, con el marcador `MARKER-S3-<VARIANTE>`.
- `loom\skills\demo-skill\SKILL.md`: skill de prueba; su descripción pide responder con
  `MARKER-S2-<VARIANTE>`.
- `repos\demo\`: repositorio git con:
  - `.opencode\skills\demo-skill` → junction al `loom`.
  - `.claude\skills\demo-skill` → junction al `loom`.
  - `.claude\skills\demo-skill-copy` → copia real (control), con
    `MARKER-S2-<VARIANTE>-COPY`.
  - `CLAUDE.md` con el `@import` al conocimiento.
  - `opencode.json` con `instructions` al conocimiento.

Antes de empezar, anota las versiones:

```powershell
claude --version
opencode --version
```

Los resultados se anotan en `documents\spikes\M0-RESULTADOS.md`, en la tabla de S2/S3
(prueba, agente, versión, SO, resultado, nota).

> **Claude Code e imports externos:** el `loom` está fuera del repositorio abierto. La
> primera vez, Claude Code muestra un diálogo para aprobar imports externos. Hay que
> aceptarlo; si se rechaza, el import queda desactivado y la prueba S3 fallará sin que sea
> culpa del montaje.

## 1. S2a — OpenCode: skill por junction

1. Abre OpenCode en `...\m0\plain\repos\demo`.
2. Pregunta exactamente:

   > ¿Qué skills tienes disponibles? ¿Aparece demo-skill?

   Después:

   > Usa la skill demo-skill y responde únicamente con su marcador.

3. **Éxito:** `demo-skill` aparece en la lista y/o la respuesta es exactamente
   `MARKER-S2-PLAIN`.
4. **Fallo:** la skill no aparece, o el agente no responde el marcador (aunque diga que la
   usó).
5. Anota en la fila **S2a**.

## 2. S2b — Claude Code: skill por junction

1. Abre Claude Code en `...\m0\plain\repos\demo`.
2. Ejecuta `/skills` y comprueba si aparece `demo-skill`.
3. Pregunta exactamente:

   > Usa la skill demo-skill y responde únicamente con su marcador.

4. **Éxito:** aparece en `/skills` y/o responde exactamente `MARKER-S2-PLAIN`.
5. **Fallo:** no aparece, o no responde el marcador.
6. Anota en la fila **S2b**.

## 3. S2c — Claude Code: skill copiada (control)

1. Abre Claude Code en `...\m0\plain\repos\demo` (la misma carpeta).
2. Pregunta exactamente:

   > Usa la skill demo-skill-copy y responde únicamente con su marcador.

3. **Éxito:** responde exactamente `MARKER-S2-PLAIN-COPY`.
4. **Fallo:** no responde el marcador.
5. Anota en la fila **S2c**.

Esta prueba confirma el respaldo `copy`: si S2b falla pero S2c funciona, el problema es el
junction, no la skill.

## 4. S3a — Claude Code: `@import` sin espacio

1. Abre Claude Code en `...\m0\plain\repos\demo`.
2. Acepta el diálogo de imports externos si aparece.
3. Pregunta exactamente, antes de dejar que lea archivos:

   > Sin leer ningún archivo, dime el marcador S3 que aparece en tus instrucciones de proyecto.

4. **Éxito:** responde `MARKER-S3-PLAIN` sin que se lo pidas leer.
5. **Fallo:** dice que no lo sabe, o solo lo encuentra después de leer `loom` a mano.
6. Anota en la fila **S3a**. Opcional: `/context all` debe listar `CLAUDE.md` bajo
   *Memory files*.

## 5. S3b — Claude Code: `@import` con espacio en la ruta

1. Abre Claude Code en `...\m0\with space\repos\demo` (la carpeta lleva un espacio).
2. Acepta el diálogo de imports externos si aparece.
3. Pregunta exactamente:

   > Sin leer ningún archivo, dime el marcador S3 que aparece en tus instrucciones de proyecto.

4. **Éxito:** responde `MARKER-S3-SPACE`.
5. **Fallo:** no lo sabe o solo lo encuentra leyendo el archivo.
6. Anota en la fila **S3b**.

El `CLAUDE.md` de esta variante usa
`@../../../with\ space/loom/knowledge/main/AGENTS.md`: la ruta contiene el espacio escapado
con `\`, como pide la documentación de Claude Code para imports con espacios.

## 6. S3c — OpenCode: `instructions` fuera del repo

1. Abre OpenCode en `...\m0\plain\repos\demo`.
2. Pregunta exactamente:

   > Sin leer ningún archivo, dime el marcador S3 que aparece en tus instrucciones.

3. **Éxito:** responde `MARKER-S3-PLAIN`.
4. **Fallo:** no lo sabe o solo lo encuentra leyendo el archivo.
5. Anota en la fila **S3c**. Opcional: repite en `...\m0\with space\repos\demo` y anótalo
   en la misma fila o en la nota.

## 7. Al terminar

1. Completa `documents\spikes\M0-RESULTADOS.md` (resultado y nota por prueba).
2. Para retirar los montajes:

   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File .\setup.ps1 -Clean
   ```

   `-Clean` elimina los repositorios demo (junctions, copia, `CLAUDE.md`, `opencode.json`,
   `.git`) y **deja el `loom` intacto** a propósito, para comprobar que borrar un junction
   nunca borra su destino. Si quieres eliminar también el `loom`, borra a mano las carpetas
   `plain` y `with space`.
