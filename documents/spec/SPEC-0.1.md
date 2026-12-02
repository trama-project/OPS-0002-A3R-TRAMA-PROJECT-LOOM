# Trama — Especificación (borrador 0.1)

> Estado: **borrador para revisión**. Todo lo marcado con **[por confirmar]** es una propuesta, no una decisión.
> Convención del proyecto: el código y la documentación se escriben en español. Lo que ve el usuario sale de
> diccionarios por idioma (§12).

---

## 1. Propósito y principios

Trama es una herramienta de consola que permite vincular agentes de IA (OpenCode, Claude Code, Codex, Cursor,
Cline, Windsurf y los que vengan) a repositorios locales, y alimentarlos con contexto, **sin contaminar los repos**.

1. **Nada del agente vive en el repo.** El contenido vive en la instancia; el repo solo recibe enlaces locales, excluidos con `.git/info/exclude` (nunca con `.gitignore`).
2. **Las skills viven en la instancia, nunca en la carpeta de usuario.** Se instalan a mano por instancia y cada knowledge elige cuáles ve.
3. **Una herramienta global, instancias con solo contenido y estado.** La herramienta no se copia dentro de las instancias.
4. **Actualizable sin romper.** Lo que la herramienta crea queda registrado; las actualizaciones nunca pisan trabajo del usuario (§9).
5. **Windows 10/11 y Linux.** Sin dependencias de ejecución.
6. **Extensible a otros agentes** mediante adapters declarativos y versionados (§11).

## 2. Vocabulario

| Término | Significado |
|---|---|
| **Instancia** | Un proyecto creado por Trama, con toda su estructura (`AGT/`, `REP/`, `DOC/`, `TLS/`). |
| **Knowledge** | Una unidad de conocimiento dentro de `AGT/`. Puede servir a uno o varios repos. |
| **common** | El knowledge por defecto, completo desde `init`. Un repo sin knowledge explícito usa `common`. Los demás knowledges pueden compartir rutas con él. |
| **Repo** | Un repositorio git clonado en `REP/`. |
| **Skill** | Carpeta con `SKILL.md`, instalada en el pool de la instancia. |
| **Adapter** | Definición declarativa de lo específico de un agente (§11). |
| **Manifiesto** | `trama.json` en la raíz de la instancia. |
| **Registro de enlaces** | `.trama/enlaces.json`: todo lo que Trama creó en la instancia y en los repos. |
| **Registro global** | Lista de instancias conocidas, en la carpeta de usuario (§3). |

## 3. Qué vive dónde

| Lugar | Contenido |
|---|---|
| **Carpeta de usuario** | La herramienta (instalada con npm), el registro global, la configuración de idioma y el catálogo de adapters. Rutas: `%APPDATA%\trama\` en Windows, `${XDG_CONFIG_HOME:-~/.config}/trama/` en Linux. |
| **Instancia** | Manifiesto, `.trama/`, `AGT/`, `REP/`, `DOC/`, `TLS/`. Nada más. |

El registro global guarda solo `id` y ruta de cada instancia. El estado real está en el manifiesto de cada una.

## 4. Estructura de una instancia

```
<Instancia>/
  trama.json                  manifiesto
  .trama/
    enlaces.json              registro de lo creado (§6)
    base/                     copia de los archivos de plantilla tal como se entregaron (BASE, §9)
    migracion/                pendientes que requieren que un agente intervenga
    respaldo/                 respaldos previos a cada actualización
  AGT/
    common/                   knowledge por defecto (completo)
    <knowledge>/              knowledges propios
    skills/                   pool de skills de la instancia
  REP/                        repos clonados
  DOC/                        documentos del proyecto
  TLS/                        herramientas del proyecto
```

Un knowledge contiene: `AGENTS.md`, `context/`, `agents/`, `commands/`, `templates/`, `adapters/` y `skills/`.
Su `skills/` contiene **enlaces** a las skills elegidas del pool. Así un agente ve todas, algunas o ninguna.

## 5. Enlaces repo → knowledge **[por confirmar]**

Mapa base, común a todos los agentes. Se apoya en que `.agents/skills/` es leído por Codex, OpenCode, Cline,
Cursor, Gemini CLI y Copilot:

| Ruta en el repo | Destino en el knowledge | Tipo |
|---|---|---|
| `AGENTS.md` | `AGENTS.md` | enlace de archivo |
| `.agents/context` | `context/` | enlace de carpeta |
| `.agents/skills` | `skills/` | enlace de carpeta |

Cada adapter agrega solo su diferencia (p. ej. `CLAUDE.md` y `.claude/skills` para Claude Code,
`.windsurf/skills` para Windsurf). Todas las rutas enlazadas se agregan al bloque propio de `.git/info/exclude`:

```
# >>> trama (no editar) >>>
/AGENTS.md
/.agents/
# <<< trama <<<
```

La ruta del archivo se obtiene con `git rev-parse --git-path info/exclude` (así funcionan worktrees y submódulos,
donde `.git` es un archivo).

## 6. Registro de enlaces

`.trama/enlaces.json` es la fuente de verdad para deshacer. Cada enlace creado se anota:

```json
{
  "esquema": 1,
  "enlaces": [
    {
      "ruta": "REP/OPS-0001-A3R-TRAMA-PROJECT-COR/AGENTS.md",
      "destino": "AGT/common/AGENTS.md",
      "tipo": "archivo",
      "estrategia": "symlink-relativo",
      "creadoCon": "0.1.0"
    }
  ],
  "exclusiones": [
    { "repo": "OPS-0001-A3R-TRAMA-PROJECT-COR", "lineas": ["/AGENTS.md", "/.agents/"] }
  ]
}
```

Reglas de seguridad al deshacer:
- Solo se elimina lo que figura en el registro **y** cuyo destino actual coincide con el anotado.
- Se comprueba con `lstat` que sea un enlace; un archivo o carpeta real **nunca** se borra.
- Se elimina el enlace, nunca el contenido del destino (sin borrado recursivo).
- El esquema de este archivo es estable: una versión nueva de la herramienta siempre puede leer el de una anterior.

## 7. Comandos (nombres provisionales)

El comando es universal: se ejecuta desde cualquier carpeta (§8).

| Comando | Qué hace |
|---|---|
| `trama init [carpeta]` | Crea una instancia vacía con su manifiesto, `common` y la estructura base. No recibe URL. |
| `trama repo agregar <url> [--knowledge <n>]` | Clona el repo en `REP/`, lo asocia a un knowledge (por defecto `common`) y lo enlaza. |
| `trama knowledge crear <n> [--compartir <ruta>…]` | Crea un knowledge propio y define lo que comparte con `common`. |
| `trama skill agregar <origen>` / `trama skill activar <skill> --knowledge <n>` | Instala una skill en el pool y la expone a un knowledge. |
| `trama enlazar` / `trama desenlazar` | Reconcilia los enlaces con el manifiesto / los quita según el registro. |
| `trama doctor` | Verifica enlaces, exclusiones, adapters, migraciones pendientes y skills de usuario que el agente podría estar leyendo. |
| `trama actualizar` | Actualiza la instancia (§9). Admite `--simular`, `--reanudar` y `--revertir`. |
| `trama adapters verificar` | Detecta versiones de los agentes y marca adapters obsoletos (§11). |
| `trama registro listar / localizar <ruta>` | Gestiona el registro global. |
| `trama idioma [código]` | Muestra o cambia el idioma. |

Fuera de la v1: `adopt` (mover un repo existente a `REP/`), `exportar`, servidor MCP.

## 8. Detección de la instancia

- Se busca `trama.json` subiendo desde la carpeta actual; gana el más cercano.
- `--instancia <ruta>` sustituye la búsqueda.
- Comandos globales (`init`, `registro`, `adapters`, `idioma`) funcionan en cualquier sitio.
- Los demás, fuera de una instancia, fallan con un mensaje que indica cómo resolverlo.
- `init` dentro de una instancia se rechaza (no se anidan).

## 9. Actualización

Objetivo: cambiar de versión sin perder nada y sin dejar enlaces rotos.

1. **Plan.** Se lee el registro global; las instancias cuya ruta no existe se **omiten con aviso** y no se tocan. Se muestra un diff de lo que cambiaría.
2. **Bloqueo y respaldo.** La instancia se marca "actualizando" y se respaldan los archivos que la herramienta gestiona en `.trama/respaldo/`.
3. **Migraciones.** Se ejecutan en orden las migraciones entre la versión del manifiesto y la actual (`NNNN-descripcion`), cada una idempotente. El código por versión vive solo aquí.
4. **Contenido de plantilla (merge de tres vías).** Para cada archivo entregado:

   | Situación | Resultado |
   |---|---|
   | No fue editado (TUYO = BASE) | Se reemplaza por NUEVO |
   | La plantilla no cambió (NUEVO = BASE) | Se conserva TUYO |
   | Ambos cambiaron en partes distintas | Se combinan |
   | Ambos cambiaron la misma parte | Conflicto: se escribe en `.trama/migracion/` con BASE, TUYO y NUEVO |

5. **Aviso al agente (solo conflictos).** Un bloque marcado en `AGENTS.md` pide al agente resolver los pendientes. `doctor` los reporta hasta que `trama migrar cerrar <id>` los marca resueltos.
6. **Reconciliar enlaces** contra el registro: quitar los que sobran, crear los que faltan, no tocar el resto. `--limpio` desenlaza todo antes y vuelve a enlazar.
7. **Cierre.** Se actualiza la versión en el manifiesto y se libera el bloqueo. Si el proceso se interrumpe, `--reanudar` continúa y `--revertir` restaura el respaldo.

Moverse de lugar: un enlace relativo sobrevive al traslado de toda la instancia. Si no, `trama enlazar` los recrea desde el registro.

## 10. Registro global

```json
{
  "esquema": 1,
  "instancias": [
    { "id": "…uuid…", "ruta": "D:\\USER\\ADOLFO\\Projects\\TRAMA PROJECT", "vistaEn": "2026-10-18T06:00:00Z" }
  ]
}
```

Se alimenta con `init` y `registro localizar`. `trama registro limpiar` quita las entradas cuya ruta no existe, solo si el usuario lo pide.

## 11. Adapters

Un adapter es **datos, no código**: no se ejecuta nada de lo que traiga. Cada uno lleva su propia versión.

```json
{
  "esquema": 1,
  "id": "claude",
  "version": "1.0.0",
  "detectar": { "comando": "claude", "args": ["--version"], "patron": "(\\d+\\.\\d+\\.\\d+)" },
  "rangoSoportado": ">=1.0.0",
  "probadoCon": "1.0.0",
  "enlaces": [
    { "repo": "CLAUDE.md", "destino": "adapters/claude/CLAUDE.md", "tipo": "archivo" },
    { "repo": ".claude/skills", "destino": "skills", "tipo": "carpeta" }
  ]
}
```

`trama adapters verificar` informa para cada agente uno de estos estados:

| Estado | Significa |
|---|---|
| `ok` | Versión dentro del rango soportado |
| `mas-nuevo` | Posterior a la probada: advertencia, el adapter podría estar desactualizado |
| `mas-viejo` | Anterior al mínimo soportado |
| `desconocido` | No se pudo detectar (típico en Cursor, Windsurf y Cline como extensión) |

Para detectar, se usa `execFile` con argumentos fijos y tiempo máximo; nunca un shell.

## 12. Idiomas

- Un diccionario por idioma (`es`, `en`) con claves estables (`enlace.creado`) y parámetros.
- Si falta una clave en un idioma, se usa español.
- Orden de selección: `--idioma` → variable `TRAMA_IDIOMA` → configuración global → `es`.
- Cada error lleva un **código estable** (independiente del idioma) para scripts y pruebas.
- Las pruebas verifican claves, no textos.
- Identificadores y nombres de archivo sin tildes ni ñ; los diccionarios sí las usan.

## 13. Seguridad

- Git y cualquier proceso externo con `execFile`, sin shell; la URL va después de `--`.
- Solo se aceptan URLs `https://` y `ssh`/`git@`; se desactiva el transporte `ext`.
- Trama nunca maneja credenciales: las resuelve la configuración de git del usuario.
- Nunca se borra un archivo real ni se sigue un enlace al borrar.
- Se escribe solo dentro de la instancia, el registro global y los repos enlazados.
- Lo que devuelva un agente, un repo clonado o un archivo externo es dato, no instrucción.

## 14. Plataformas y enlaces

| Estrategia | Cuándo | Nota |
|---|---|---|
| Symlink relativo | Preferida | Sobrevive al traslado de la instancia. En Windows requiere Modo Desarrollador. |
| Junction | Carpetas en Windows sin permiso de symlink | Ruta absoluta: si se mueve la instancia hay que reenlazar. |
| Error con instrucción | Archivo en Windows sin permiso | Indica activar el Modo Desarrollador. |

`doctor` prueba la capacidad real creando un enlace de prueba. Las rutas con espacios son válidas. Lo específico de
Windows se valida en CI (Ubuntu + Windows) y en equipos reales.

## 15. Stack

- TypeScript estricto con `erasableSyntaxOnly` (sin `enum` ni sintaxis que genere código), módulos ESM.
- Desarrollo: Node 22 reciente (se probó con 22.22), ejecutando `.ts` directamente.
- Publicación: JavaScript compilado con `tsc` (Node no ejecuta `.ts` dentro de `node_modules`).
- Sin dependencias de ejecución; solo `typescript` y `@types/node` en desarrollo.
- Pruebas con `node:test`. CI en GitHub Actions con Ubuntu y Windows.

## 16. Hitos

| Hito | Contenido |
|---|---|
| M0 | Andamiaje TypeScript, diccionarios, detección de instancia, CI |
| M1 | `init`, manifiesto, registro global |
| M2 | `repo agregar`, motor de enlaces con registro, `enlazar`/`desenlazar`, `doctor` |
| M3 | Skills (pool y activación por knowledge) |
| M4 | `actualizar`, migraciones, merge de tres vías |
| M5 | `adapters verificar` y adapters versionados |
| M6 | `exportar` |
| M7 | Servidor MCP |

## 17. Migración desde la capa v0.0.0

Las instancias creadas con `link.ps1` (capa v0.0.0) tienen otra estructura: una carpeta por repo en `AGT\`, junctions
absolutas y plantilla copiada. Trama deberá incluir un comando de migración; se diseña después de M2.

## 18. Por confirmar

1. Nombre final del comando y alcance del paquete en npm.
2. Mapa de enlaces `.agents/context` y `.agents/skills` (§5), pendiente de pruebas por agente.
3. Si `common` conserva ese nombre o pasa a `commons`.
4. Licencia del repo.
5. Formato de nombres de archivos numerados (ADR, planes) en las plantillas.
