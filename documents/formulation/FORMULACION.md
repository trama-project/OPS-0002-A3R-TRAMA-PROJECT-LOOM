# Trama — Registro de formulación

> Documento vivo. Se actualiza al cierre de cada ronda de preguntas.
> **Decisión** = lo que Adolfo eligió. **Supuesto** = algo que se da por cierto sin haberlo verificado.
> Las convenciones actuales del proyecto (SPEC 0.1, `conventions.md`, nomenclatura, estructura, **lenguaje y stack**) **no son fijas**. Todo se puede revisar según lo que se decida aquí.

---

## Principios rectores

1. **Sencillo ante todo.** Sin instalaciones complejas ni ajustes sofisticados para empezar a usarlo (D-28).
2. **Intención explícita.** Cada acción tiene su propio comando o argumento; Trama nunca decide en silencio qué hacer según lo que encuentre (D-24).
3. **Los repos de código quedan limpios y protegidos.** Solo reciben un pointer mínimo; todo lo demás es local (D-13, D-33).
4. **El conocimiento se comparte por git**, en un repo propio: el loom (D-12, D-21).
5. **Windows y Linux.** Nada más (D-29).

---

## Glosario (ronda 9)

| Término | Qué es | ¿Se comitea? |
|---|---|---|
| **Project** | El directorio completo en tu máquina: el loom, los repos, `.trama/`. Cada persona del equipo tiene el suyo. (Reemplaza a "instancia".) | No (es local) |
| **Loom** | El repositorio central y compartido del proyecto. Guarda los knowledge, los documents y los tools. | Sí |
| **Knowledge** | Lo que ven los agentes: instrucciones (`AGENTS.md`), contexto, comandos, subagentes y la selección de skills. En la v1 hay uno solo (`main`), pero el formato admite varios. | Sí, dentro del loom |
| **Skill** | Carpeta con `SKILL.md`. Todas viven en el pool del loom; cada knowledge elige cuáles usa. | Sí, dentro del loom |
| **Documents** | Documentación del proyecto (antes DOC). | Sí, dentro del loom |
| **Tools** | Herramientas del proyecto (antes TLS). Trama **nunca** ejecuta nada de aquí. | Sí, dentro del loom |
| **Repo** | Un repositorio de código del proyecto (p. ej. `cuentera-api`). | Sí (es tuyo) |
| **Manifest** (`loom.json`) | Archivo del loom que declara los repos del proyecto, los knowledge y el origen de las skills. **Es el que manda.** | Sí |
| **Pointer** (`.trama-loomref.json`) | Archivo mínimo en cada repo que dice "mi loom está en esta URL". Sirve de puerta de entrada. | Sí |
| **State** (`.trama/state.json`) | Lo que Trama anota sobre tu project: versión, rutas, enlaces creados. | No |
| **Link** | Lo que Trama crea en un repo para que el agente vea el knowledge: un archivo de referencia, un enlace o una copia, según el adapter (D-47). | No |
| **Adapter** (carpeta) | Dentro de un knowledge, `adapters/<agente>/` guarda lo propio de cada agente: su archivo de entrada, su configuración y su rol. | Sí, dentro del loom |
| **Driver** | La definición interna de Trama para cada agente: qué rutas espera y con qué estrategia se materializa. | Va con Trama |
| **Modo** | Dónde trabaja un agente: **repo** (dentro de un repo; principal) o **project** (en la raíz del project). | Elección local |
| **Migration** | Paso que convierte un formato viejo de Trama (manifest, pointer, state) en el nuevo. | — |

**Términos retirados:** *instancia* (pasa a ser *project*); *AGT, REP, DOC, TLS* (pasan a ser loom/knowledge, `repos/`, documents y tools); *common* (pasa a ser el knowledge `main`).

---

## Forma del modelo (ronda 7, por validar)

**Project (local):**
```
cuentera/                      ← project
  .trama/state.json            ← state (no se comitea)
  loom/                        ← clon del loom
  repos/
    cuentera-api/              ← clon del repo, con links locales hacia el loom
    cuentera-web/
```

**Loom (compartido):**
```
cuentera-loom/
  loom.json                    manifest
  skills/<skill>/SKILL.md      pool de skills del proyecto
  knowledge/
    main/                      el único knowledge de la v1
      knowledge.json           { "skills": ["*"] }  ← o una lista: listo para segregar
      AGENTS.md
      context/  commands/  agents/
  documents/
  tools/
```

**`loom.json` (esbozo):**
```json
{
  "format": 1,
  "name": "cuentera",
  "repos": [
    { "name": "cuentera-api", "url": "https://github.com/x/cuentera-api", "branch": "main", "knowledge": "main" }
  ],
  "skills": {
    "spring-review": { "source": "https://github.com/x/skills", "path": "spring-review", "ref": "v1.2.0" }
  }
}
```

**Por qué esto deja la segregación lista sin implementarla:** cada repo ya declara su `knowledge` (en la v1 siempre `main`) y cada knowledge ya declara sus `skills` (en la v1, `"*"`). El día que existan varios knowledge, el formato no cambia y no hace falta ninguna migración. Solo se habilitan comandos para crear otro knowledge y asignarlo.

**El pool almacena; el knowledge decide quién ve qué.** Que una skill esté en el pool no la hace visible para todos: solo significa que existe *una* copia dentro del loom. La visibilidad la define cada `knowledge.json`. Con varios knowledge, `backend` puede seleccionar `["spring-review", "sql-audit"]` y `frontend` `["sql-audit", "ui-check"]`: `sql-audit` se reutiliza sin copiarla. "Global" aquí quiere decir *dentro del proyecto*, nunca en la carpeta del usuario. *(Opción abierta, P-23: skills privadas de un solo knowledge en `knowledge/<k>/skills/`.)*

**Cómo llegan las skills al agente:** Trama crea, dentro de la carpeta de skills de cada agente en el repo (p. ej. `.claude/skills/`), un link por cada skill que el knowledge selecciona. Así la selección por knowledge funciona aunque en la v1 sea "todas".

---

## Flujo de la v1 (ronda 9, por validar)

**Formato de comando (D-35, D-36):** `trama <sujeto> :<acción> [--<modificador> "<valor>"] "<argumento>"`

- **Marcador de acción `:`.** Hace falta porque los shells quitan las comillas: sin marcador, Trama no distingue una segunda acción del argumento de la primera (H-35). *Pendiente: verificar `:` en bash, zsh, PowerShell, cmd y Git Bash (P-27).*
- **Varias acciones por comando:** el formato las permite desde el inicio, pero la v1 acepta **una** (D-37). Reglas para cuando se habiliten: un solo sujeto por comando; ejecución de izquierda a derecha; se detiene en la primera que falle e informa cuáles se ejecutaron; cada modificador pertenece a la acción que lo precede.
- **Modificadores con valor por defecto (D-38):**
  - si se omite, Trama usa el valor por defecto (fijo y documentado, nunca deducido de lo que encuentre);
  - se puede escribir el valor por defecto de forma explícita, o elegir una variante;
  - un valor vacío escrito (`--from ""`) es un error, porque casi siempre es un error de tipeo;
  - un modificador o valor desconocido es un error, nunca se ignora en silencio.
- `--help` y `--version` quedan reservados.

**project**

| Comando | Qué hace | Modificadores (por defecto) |
|---|---|---|
| `trama project :new "<name>"` | Crea el project con un loom vacío. | `--loom-remote "<url>"` (ninguno) |
| `trama project :join "<url>"` | Clona el loom y los repos del manifest, y crea los links. Con `--from repo`, la URL es de un repo: Trama clona ese repo, lee su pointer y sigue igual. | `--from loom\|repo` (**loom**) · `--dir "<ruta>"` (carpeta actual) |
| `trama project :link` / `:unlink` | Crea o quita los links. Sin red. | — |
| `trama project :status` | Estado del loom, repos presentes o faltantes, links rotos. | — |
| `trama project :doctor` | Diagnóstico: permisos de enlace, pointers contra el manifest, adapters, archivos inesperados en los repos. | — |
| `trama project :migrate` | Migra los formatos (state, manifest, pointers) al de la versión actual. | — |

**loom**

| Comando | Qué hace | Modificadores (por defecto) |
|---|---|---|
| `trama loom :pull` | `git pull --ff-only` del loom y luego vuelve a crear los links. Informa los repos nuevos del manifest (no los clona). Ante conflictos se detiene. Si el `format` del loom es más nuevo que el que entiende esta Trama, **se detiene sin tocar nada** y explica cómo actualizar (D-44). | — |
| `trama loom :push` | Muestra la lista de archivos que cambiaron, hace commit con el mensaje plantilla y luego push. Si el remoto va adelante, se detiene y pide `:pull`. | `--message "<msg>"` (plantilla) |

**repo**

| Comando | Qué hace | Modificadores (por defecto) |
|---|---|---|
| `trama repo :add "<url>"` | Clona el repo, lo agrega al manifest, escribe el pointer y **lo comitea con un commit que solo incluye ese archivo** (D-41). Luego crea los links. Nunca hace push del repo. | `--name "<n>"` (nombre del repo en la URL) |
| `trama repo :fetch` | Clona los repos del manifest que falten. | — |
| `trama repo :remove "<name>"` | Quita los links, quita el pointer con un commit acotado y saca el repo del manifest. **No borra** el clon. | — |
| `trama repo :list` | Lista los repos y su estado. | — |
| `trama repo :check` | Lee el pointer **remoto** de cada repo con `git fetch` + `git show`, sin tocar el árbol de trabajo, y avisa si no coincide con el loom (D-40). | — |

**skill**

| Comando | Qué hace | Modificadores (por defecto) |
|---|---|---|
| `trama skill :add "<origen>"` | Copia la skill al pool, registra su origen y crea los links. | `--from git\|path` (**git**) |
| `trama skill :list` | Lista las skills y qué knowledge las usa. | — |
| `trama skill :remove "<id>"` | La quita del pool y de todas las selecciones. | — |

**config** (global, funciona fuera de un project)

| Comando | Qué hace |
|---|---|
| `trama config :lang "<código>"` | Idioma de la interfaz (`en`, `es`, …). |

*Futuro (segregación):* `trama knowledge :new "<name>"`, `trama knowledge :assign --to "<knowledge>" "<repo>"`, `trama skill :enable --knowledge "<k>" "<id>"`.

**Mensaje plantilla de `loom :push` (v1, básico):**
```
trama: update loom

knowledge: <n> archivos · skills: <n> · documents: <n> · tools: <n>
```
Más adelante, la plantilla se alimentará con un resumen de los cambios.

Regla común: cada comando **imprime lo que hizo** y lo que queda pendiente para el usuario.

---

## Materialización por adapter (ronda 10)

Cada adapter declara **cómo** llega el knowledge a su agente. No hay una estrategia única para todos: los bugs de un agente no deben castigar a los demás (D-47).

| Estrategia | Qué hace | Requiere |
|---|---|---|
| `reference` | Un archivo generado que *apunta* al loom sin copiar nada (p. ej. `CLAUDE.md` con `@ruta`, o un `opencode.json` con `instructions` y `skills`). | Que el agente soporte importar o configurar rutas |
| `link` | Enlace por skill o por archivo (symlink; junction para carpetas en Windows). | Que el agente siga enlaces; permisos en Windows para los symlinks de archivo |
| `copy` | Copia real, regenerada en cada `:link` / `loom :pull`, con hash para detectar ediciones locales (avisa, no pisa). | Nada |

Orden de respaldo: si la estrategia preferida del adapter no se puede usar (permisos, o un archivo real del repo en esa ruta), Trama baja a la siguiente y lo informa. `copy` siempre funciona.

| Agente (v1) | Instrucciones | Skills | Base |
|---|---|---|---|
| **Claude Code** | `reference`: `CLAUDE.md` con `@../../loom/knowledge/main/AGENTS.md` | `copy` | Imports documentados; varios bugs con skills enlazadas (H-38) |
| **OpenCode** | `reference` (`opencode.json` → `instructions`) o `copy` de `AGENTS.md` si el repo ya tiene su propio `opencode.json` | `link` (respaldo: `copy`) | Adolfo lo usa con symlinks sin fallos; OpenCode también lee `.claude/skills` y `.agents/skills` (H-39) |
| *Cline* | *Por verificar* | *Por verificar* | Sin información confiable (P-29) |

Si un repo ya tiene comiteado `CLAUDE.md`, `AGENTS.md` u `opencode.json`, Trama **no lo toca y avisa** (D-50); ese agente no recibe el knowledge en ese repo hasta que el usuario lo resuelva.

---

## Protección de los repos de código (D-33)

Trama **no toca el código.** Lo único que puede escribir dentro de un repo de código:

| Qué | Cuándo |
|---|---|
| El pointer `.trama-loomref.json`, con un commit que **solo** incluye ese archivo (D-41) | `repo :add`, `repo :remove`, `project :migrate` |
| Los links que declaran los adapters (p. ej. `CLAUDE.md`, `.claude/skills/<skill>`) | `project :link` / `:unlink` |
| Su propio bloque marcado en `.git/info/exclude` | Al crear o quitar links |

Operaciones de git permitidas en un repo de código:

| Tipo | Comandos |
|---|---|
| Lectura | `rev-parse`, `remote get-url`, `status`, `show` |
| Red sin tocar el código | `clone` (al agregarlo), `fetch` (solo actualiza las referencias remotas dentro de `.git`) |
| Escritura acotada | `git add -- .trama-loomref.json` + `git commit --only -- .trama-loomref.json` |
| **Prohibidas siempre** | `pull`, `push`, `checkout`, `reset`, `clean`, `stash`, `merge`, `rebase`, `add` o `commit` de cualquier otra ruta |

Salvaguardas:
1. **Lista blanca central:** toda escritura dentro de un repo pasa por un único módulo que la rechaza si la ruta no está en la lista.
2. **Nunca se pisa un archivo real:** si en la ruta de un link ya existe un archivo o carpeta que no es un link de Trama, se aborta y se avisa.
3. **El pointer solo se reescribe si lo creó Trama** (se reconoce por su campo `format`).
4. **El commit del pointer se rechaza** si el repo está en medio de un merge, rebase o cherry-pick, o con HEAD desacoplado. Nunca usa `--no-verify`: si un hook del usuario falla, el archivo queda escrito pero sin comitear, y Trama lo informa. Los cambios que el usuario tuviera en el *staging* no se incluyen ni se alteran (`--only`).
5. **Prueba de integridad:** en las pruebas automáticas, el árbol de cada repo (sin la lista blanca) debe dar el mismo hash antes y después de cada comando.
6. `project :doctor` detecta y reporta cualquier archivo inesperado que Trama no reconozca como suyo.

---

## Vinculación de agentes (ronda 12, por validar)

**Quién decide:** el loom **declara** qué agentes soporta el proyecto; cada persona **activa** en su state local los que usa (D-55). A nadie le llegan archivos de agentes que no usa.

**Modos (D-51, D-56):**

| Modo | Dónde se abre el agente | Qué ve | Caso típico |
|---|---|---|---|
| **repo** (principal, por defecto) | Dentro de `repos/<repo>/` | Ese repo + el knowledge + lo que el knowledge exponga de documents y tools | OpenCode programando |
| **project** | En la raíz del project (no es repo git: no ensucia nada) | Todo: loom completo y todos los repos | Claude planificando y discutiendo arquitectura |

**Comandos:**

| Comando | Qué hace | Modificadores (por defecto) |
|---|---|---|
| `trama agent :add "<agente>"` | Activa un agente que el loom soporte y lo materializa en el modo elegido. | `--mode repo\|project` (el del adapter; normalmente **repo**) |
| `trama agent :remove "<agente>"` | Lo desactiva y quita sus archivos materializados. | — |
| `trama agent :list` | Agentes soportados por el loom, los activos en tu project y su modo. | — |

**`knowledge.json` (esbozo ampliado):**
```json
{
  "skills": ["*"],
  "agents": ["claude", "opencode"],
  "expose": {
    "documents": ["hu/**", "models/**"],
    "tools": []
  }
}
```
`agents` = los que el proyecto soporta. `expose` = lo que, además de las instrucciones y las skills, ve un agente en modo repo (D-57).

**Estructura de un knowledge: común + carpeta por agente (D-58, igual que la capa AGT actual):**
```
knowledge/main/
  AGENTS.md            instrucciones comunes
  context/  commands/  agents/  templates/     comunes: todos los agentes los ven
  adapters/
    claude/            lo propio de Claude: CLAUDE.md (p. ej. "@AGENTS.md" + su rol), su configuración
    opencode/          lo propio de OpenCode: opencode.json, plugins/, su rol
```
Así funciona hoy la capa AGT: las carpetas comunes se exponen en las rutas que espera cada agente (`.opencode/commands`, `.claude/skills`…) y la carpeta del agente aporta sus archivos propios. El rol (Claude planifica, OpenCode programa) se escribe en la carpeta de cada agente.

**Choque de nombres (H-45):** "adapter" nombraría dos cosas distintas: la **definición interna de Trama** (qué rutas espera cada agente y con qué estrategia se materializa) y la **carpeta del knowledge** con el contenido propio de cada agente. Propuesta: la carpeta del knowledge conserva `adapters/`, que es tu nombre; la definición interna de Trama pasa a llamarse **driver**. *Por confirmar (P-35).*

---

## Cómo organiza cada agente sus piezas (ronda 13, verificado en la documentación)

| Agente | Instrucciones | Skills (estándar Agent Skills) | Comandos | Subagentes |
|---|---|---|---|---|
| **Claude Code** | `CLAUDE.md` (admite `@import`) | `.claude/skills/` | `.claude/commands/`, ya fusionados con las skills (`/nombre`) | `.claude/agents/*.md` |
| **OpenCode** | `AGENTS.md` + `instructions` en `opencode.json` | `.opencode/skills/`, y también `.claude/skills/` y `.agents/skills/`; se cargan con su *skill tool* | `.opencode/commands/` (`/nombre`) | `.opencode/agents/*.md` con `mode: subagent`; se invocan con `@` |
| **Codex** | `AGENTS.md` | `.agents/skills/`; se mencionan con `$` o `/skills` | `~/.codex/prompts` (obsoleto, reemplazado por las skills) | `.codex/agents/*.toml` (**TOML**) |
| **Cline** | `.clinerules/`, `AGENTS.md` | `.cline/skills/` (recomendado), `.clinerules/skills/`, `.claude/skills/`, `.agents/skills/`; también con `/nombre` | *workflows* en `.clinerules/workflows/` (`/nombre`) | `.cline/` (agents) |
| **Cursor** | `.cursor/rules/` | `.cursor/skills/`, `.agents/skills/` (y por compatibilidad, los de Claude y Codex) | `.cursor/commands/` (en migración a skills) | `.cursor/agents/*.md`; también lee `.claude/agents` y `.codex/agents` |
| **Gemini CLI** | `GEMINI.md` (admite `@import`) | Skills (vía extensiones) | `.gemini/commands/*.toml` (**TOML**) | Gestionados con `/agents` |
| **GitHub Copilot** | `.github/copilot-instructions.md`, `AGENTS.md` | `.github/skills/`, `.claude/skills/`, `.agents/skills/` | `.github/prompts/*.prompt.md` (solo VS Code) | `.github/agents/*.agent.md` |

**Conclusiones para el diseño (H-47 a H-49):**
- **Las skills ya convergieron:** todos usan el mismo `SKILL.md`. `.agents/skills/` lo leen Codex, OpenCode, Cline, Cursor y Copilot; `.claude/skills/` lo leen Claude Code, OpenCode, Cline y Copilot. → Las skills **no necesitan traducción**.
- **Los comandos están convergiendo hacia las skills** (Claude ya los fusionó, Cursor los migra, Codex dejó obsoletos sus prompts). Hay dos excepciones con formato propio: Gemini (TOML) y Copilot (`.prompt.md`).
- **Los subagentes son la pieza más heterogénea:** Markdown con frontmatter distinto en cada agente, y TOML en Codex. → Necesitan un **formato canónico en el loom** y una **traducción en cada driver**, con la carpeta `adapters/<agente>/` como reemplazo manual cuando haga falta.

---

## Escenarios de validación (ronda 11)

### E-1. Migrar Cuentera (`cuentera-api` y `cuentera-bot`, con HU, modelos y archivos .md de agentes)

Flujo con el modelo actual:
1. Crear un repo vacío `cuentera-loom` en GitHub.
2. `trama project :new --loom-remote "<url-cuentera-loom>" "cuentera"`
3. `trama repo :add "<url-cuentera-api>"` y `trama repo :add "<url-cuentera-bot>"`. Se clonan, se registran en el manifest y se comitea el pointer en cada repo.
4. **Hueco G-1:** si los repos ya tienen comiteados `AGENTS.md`, `CLAUDE.md` o `.claude/`, Trama no los toca (D-50). El agente no recibe el knowledge y no hay forma de llevar ese contenido al loom.
5. **Hueco G-4:** las HU y los modelos viven dentro de los repos. ¿Se quedan ahí o pasan a `loom/documents/`? Trama no puede moverlos (D-33).
6. Ordenar el loom a mano (knowledge, documents), luego `trama project :link` y `trama loom :push`.
7. **Hueco G-3:** hay que hacer push del commit del pointer en cada repo de código a mano. Sin ese push, nadie puede usar `:join --from repo`.
8. Los demás miembros del equipo: `trama project :join "<url-cuentera-loom>"`.

### E-2. Proyecto nuevo: visor web público de archivos de MS Project / ProjectLibre

Flujo con el modelo actual:
1. `trama project :new --loom-remote "<url>" "<nombre>"`
2. Llenar el loom: visión y reglas en `knowledge/main/AGENTS.md`, investigación de formatos en `knowledge/main/context/`, especificación e HU en `documents/`.
3. **Hueco G-6:** todavía no hay repo de código, y `repo :add` exige uno que exista en remoto. Durante la fase de diseño, el agente no tiene dónde trabajar con el knowledge materializado.
4. Crear el repo en GitHub y luego `trama repo :add "<url>"`. **Hueco G-6b:** ¿qué hace `repo :add` con un repo vacío (sin rama ni commits)?
5. **Hueco G-7:** si el repo de código es público y el loom privado, el pointer publica la URL del loom.

### Huecos encontrados

| ID | Hueco | Propuesta |
|---|---|---|
| G-1 | No hay forma de traer al loom los archivos de agente que ya existen en un repo. | `trama knowledge :import --from-repo "<name>"`: **copia** (sin tocar el repo) `AGENTS.md`, `CLAUDE.md` y las skills a `knowledge/main/context/imported/<repo>/` y `skills/`, y luego **imprime** los `git rm` que el usuario debe ejecutar. |
| G-2 | La migración desde la capa v0.0.0 quedó fuera de la v1 (D-10), y es justo el primer caso real de Adolfo. | Reconsiderar: puede resolverse con G-1 más un `--from-path` que apunte a una carpeta AGT vieja. |
| G-3 | El commit del pointer queda sin push, porque Trama nunca hace push de los repos de código. | Trama lo avisa con el comando exacto. ¿O se permite un push acotado con un modificador explícito? |
| G-4 | ¿Dónde viven los documents que ya están en los repos (HU, modelos)? | Regla: lo que versiona con el código se queda en el repo; lo transversal al proyecto va al loom. |
| G-5 | **Si el agente trabaja dentro de un repo, no ve `loom/documents` ni `loom/tools`.** Solo recibe instrucciones y skills. | **Modo project:** abrir el agente en la raíz del project. Esa raíz **no es un repo git**, así que Trama puede materializar ahí `CLAUDE.md`, `AGENTS.md` y las skills sin ensuciar nada, y el agente ve el loom y todos los repos. El modo repo queda para trabajar en un solo repo. |
| G-6 | Un proyecto sin repos de código todavía, o con un repo vacío. | Con G-5, el modo project funciona sin ningún repo. Definir además el comportamiento de `repo :add` con repos vacíos. |
| G-7 | Un pointer en un repo público expone la URL de un loom privado. | Avisarlo en `repo :add`. Es solo una URL: sin permisos, no da acceso. |
| G-8 | Al importar, dos repos traen cada uno su `AGENTS.md`, y en la v1 solo hay un knowledge. | Importar cada uno a su propia carpeta `imported/<repo>/`; la consolidación la hace el usuario (o un agente). |

---

## Estado de las dimensiones

| # | Dimensión | Estado |
|---|---|---|
| 1 | Propósito y usuario | **Cerrada** (D-46) |
| 2 | Propuesta de valor y diferenciación | Decidida; queda por verificar (S-06, S-07) |
| 3 | Alcance de la v1 | Decidido (D-10, D-20, D-26) |
| 4 | Modelo de datos y nomenclatura | **Cerrada** |
| 5 | Flujo de uso | Casi cerrada (P-19, P-27) |
| 6 | Lenguaje, stack y estrategia de enlaces | **Decidida** (D-47, D-48); falta verificar con un spike (P-30) |
| 7 | Riesgos técnicos y protección | Parcial (protección de repos definida) |
| 8 | Distribución, adopción y criterio de éxito | **Decidida** (D-46, D-49) |

---

## Decisiones

| ID | Ronda | Decisión |
|---|---|---|
| D-01 | 1 | El primer usuario es Adolfo: Trama se diseña para él (*dogfooding*). |
| D-02 | 1 | El dolor que manda es **agentes desincronizados**: cada agente con su propia configuración y skills, sin una fuente única. |
| D-03 | 1 | "Proyecto serio" significa sobre todo **que otros lo adopten**. |
| D-04 | 1 | La capa v0.0.0 (`link.ps1`) funciona, pero se queda corta. |
| D-05 | 2 | Lo que más falla en `link.ps1`: es rígido, y cambiar la estructura obliga a modificar todos los proyectos o a dejarlos atrás. El dolor personal real es **la evolución de la estructura**. |
| D-06 | 2 | El diferencial es el **contexto multi-repo**. |
| D-07 | 2 | Postura: construir y diferenciar. |
| D-08 | 2 | El adoptante objetivo es un **desarrollador global**. |
| D-09 | 3, 4 | **Inglés en todo** (código, comandos, archivos, documentación). Los demás idiomas, solo en la interfaz; el español va primero. |
| D-10 | 3 | La v1 incluye multi-repo y skills. `migrate` también entra (D-15). La migración desde la capa v0.0.0 queda fuera. |
| D-11 | 3 | Agentes de la v1: OpenCode y Claude Code. |
| D-12 | 4 | El conocimiento vive en **su propio repositorio git** y se comparte. |
| D-13 | 4 | En cada repo solo se comitea **un pointer mínimo**; los links son locales. |
| D-14 | 4 | La unidad que comparte un loom es **el equipo de un proyecto**. |
| D-15 | 4 | La migración de formatos va antes que el resto de funciones avanzadas. |
| D-16 | 5 | **El manifest manda** en la composición; el pointer solo es la puerta de entrada. |
| D-17 | 5 | El manifest dice qué repos y su rama por defecto; **no fija commits**. |
| D-18 | 5 | Documents y tools **viajan dentro del loom**. |
| D-19 | 5 | El pointer contiene **solo la URL del loom y la versión de su formato**. |
| D-20 | 6 | En la v1 todos los repos ven el mismo knowledge; la segregación llega después. |
| D-21 | 6 | El repo central se llama **loom**. |
| D-22 | 6 | Un proyecto puede nacer local o con un remoto vacío. *Precisada por D-24:* son dos variantes explícitas del mismo comando. |
| D-23 | 6 | Para unirse se acepta la URL del loom o la de un repo. *Precisada por D-39:* `--from loom\|repo`. |
| D-24 | 7 | **Intención explícita.** Nada de un `init` que actúe distinto según lo que encuentre; cada acción tiene su comando o argumento. |
| D-25 | 7 | **Nomenclatura:** *project* = el directorio completo (loom + repos + `.trama/`); *loom* = guarda los knowledge, documents y tools. |
| D-26 | 7 | **Las skills no se posponen.** Entran en la v1, con un formato preparado para la segregación futura. |
| D-27 | 7 | **Trama hace pull del loom.** |
| D-28 | 7 | **Sencillez como principio:** sin instalaciones complejas ni ajustes sofisticados. |
| D-29 | 7 | **Lenguaje y stack sin decidir.** Revierte lo de Node/TypeScript de la SPEC 0.1. El único requisito fijo: Windows y Linux. |
| D-30 | 8 | El pointer se llama **`.trama-loomref.json`**. |
| D-31 | 8 | Las skills viven en **un pool dentro del loom** y cada knowledge selecciona cuáles ve. Así se reutilizan entre knowledge sin copiarlas. |
| D-32 | 8 | ~~Formato `trama <sujeto> -<acción> "<argumento>" [--<modificador>]`.~~ *Reemplazada por D-35 y D-36.* |
| D-33 | 8 | **Protección fuerte de los repos de código:** de su contenido versionado, Trama solo toca el pointer. Del resto del código no toca **nada**. |
| D-34 | 8 | **Trama hace commit y push del loom.** Por ahora, un push básico; más adelante, una plantilla de commit que se alimenta de los cambios. |
| D-35 | 9 | Marcador de acción: **`:`** (p. ej. `trama repo :add`). Hay que verificarlo en todos los shells. Reemplaza al `-` de D-32. |
| D-36 | 9 | Orden: **`trama <sujeto> :<acción> [--<mod> "<valor>"] "<arg>"`**. Corrige el orden de D-32. |
| D-37 | 9 | El formato admite **varias acciones por comando**, pero la v1 acepta una sola. |
| D-38 | 9 | **Modificadores con valor por defecto:** si se omiten, se usa el valor por defecto; se puede escribir explícito o elegir una variante. |
| D-39 | 9 | Unirse por un repo es un **modificador**: `project :join --from repo` (por defecto `loom`). Reemplaza a `-join-via-repo`. |
| D-40 | 9 | **No se hace pull de los repos de código.** El pointer remoto se lee con `fetch` + `show`, sin tocar el árbol de trabajo. |
| D-41 | 9 | **Trama comitea el pointer** con un commit acotado a ese único archivo, sin push. |
| D-42 | 9 | **Solo el pool**: no hay skills privadas por knowledge. Una skill "privada" es una que solo un knowledge selecciona. |
| D-43 | 9 | **Un loom por repo** en la v1. |
| D-44 | 9 | Si el loom tiene un formato más nuevo que el que entiende Trama, **se detiene y pide actualizar Trama**. |
| D-45 | 9 | `skill :add --from` vale **`git` por defecto**. |
| D-47 | 10 | **La materialización la decide cada adapter** (`reference`, `link` o `copy`), con respaldo hacia `copy`. Ni "solo enlaces" ni "sin enlaces" para todos. |
| D-48 | 10 | **Lenguaje: Go.** Adolfo delegó la elección entre Go, Rust y C# (Java descartado); la modalidad es *vibecoding* y él interviene en la idea, el flujo y la arquitectura. Motivos en H-40. *Abierta a objeción.* |
| D-49 | 10 | **Instalación v1:** ejecutables en GitHub Releases + un script de una línea para PowerShell y sh. |
| D-50 | 10 | Si el repo ya tiene comiteado un archivo de agente (`CLAUDE.md`, `AGENTS.md`, `opencode.json`), Trama **no lo toca y avisa**. |
| D-51 | 12 | **Se conservan los dos modos**: repo (principal) y project. |
| D-52 | 12 | `knowledge :import` **entra en la v1**, junto con la migración desde la capa v0.0.0. Después de copiar, Trama puede **borrar los restos de agentes del repo**, con confirmación por consola (H-42). |
| D-53 | 12 | **Se permite el push del repo de código**, con un candado (H-43). |
| D-54 | 12 | Aún no se había definido cómo se vinculan los agentes; se define en esta ronda. |
| D-55 | 12 | **El loom declara los agentes soportados; cada persona activa los suyos** en su state local. |
| D-56 | 12 | **El modo se asigna por agente al activarlo** (`agent :add --mode`). El valor por defecto lo trae el adapter (normalmente repo). |
| D-57 | 12 | **En modo repo, el agente ve el knowledge + una selección**: documents y tools solo si el knowledge los declara en `expose`. |
| D-58 | 12 | **Las instrucciones son comunes + una carpeta por agente**, igual que la capa AGT actual. El rol de cada agente se escribe en su carpeta. |
| D-59 | 13 | La definición interna de Trama para cada agente se llama **driver**; `adapters/` queda para la carpeta del knowledge. |
| D-60 | 13 | `agent :add --repos "<lista>|all"`, por defecto **all**. |
| D-61 | 13 | Subagentes y comandos en **formato canónico** dentro del loom, traducidos por cada driver; un archivo en `adapters/<agente>/` reemplaza a la traducción. |
| D-62 | 13 | **Adolfo aprobó la formulación**: se redacta la SPEC 0.2 en inglés (`documents/spec/SPEC.md`); la 0.1 se conserva como `SPEC-0.1.md`. |
| D-63 | — | **M0 cerrado (2026-11-29).** ADR0001 (Go) y ADR0002 (materialización por driver; `copy` por defecto para skills de Claude Code) aceptados; SPEC 0.2.1. |
| D-46 | 9 | **Criterio de éxito:** Adolfo lo usa en todos sus proyectos; un equipo real comparte un loom; alguien desconocido abre un issue o un PR. |

## Supuestos

| ID | Supuesto | Confianza | Cómo verificarlo |
|---|---|---|---|
| S-01 | Lo que le sirve a Adolfo también le servirá a otros. | Baja | Proyecto pequeño de prueba + un usuario externo. |
| S-02 | ~~El problema de la desincronización no está resuelto.~~ Contradicho (H-01). El diferencial se movió al modelo loom + multi-repo. | — | — |
| S-03 | ~~Los symlinks son aceptables en Windows.~~ **Choca con D-28** (ver H-22). | — | Ronda de enlaces. |
| S-05 | Exigir clonar desde una URL (sin `adopt`) es aceptable. | Baja | Ronda de alcance. |
| S-06 | Ninguna herramienta existente ofrece un loom compartido que componga varios repos de un mismo proyecto. | Media | Probar ai-rules-sync y AgentSync con un caso multi-repo. |
| S-07 | Ese diferencial basta para que alguien cambie de herramienta. | Baja | Proyecto pequeño de prueba. |
| S-08 | Claude Code y OpenCode leen skills desde carpetas que contienen links (por skill). | Media | Prueba técnica (spike). |

## Hallazgos

- **H-01 (r1).** Sincronizar agentes ya está resuelto (rulesync, AgentSync, ai-rules-sync…). Hace falta otro diferencial.
- **H-02 (r1).** La SPEC 0.1 decía "no contaminar"; el dolor elegido era la desincronización. Ambas cosas se resolvieron con el modelo loom.
- **H-03 (r1).** Las convenciones personales frenan la adopción. Mitigado por D-09.
- **H-04 (r2).** Dos motores: evolución de la estructura (personal) y multi-repo (mercado).
- **H-07 (r3).** Sin versionado desde el inicio, cada adoptante queda atrapado en el formato de la v1. Resuelto con D-15.
- **H-10 (r4).** Loom propio + repos limpios + multi-repo es la combinación diferencial.
- **H-11 (r4).** Si el knowledge vive en git, los cambios de contenido los combina git. A Trama solo le toca migrar *formatos*: el merge de tres vías de la SPEC 0.1 probablemente sobra.
- **H-12 (r4).** Hay tres archivos con funciones distintas: manifest (compartido), pointer (compartido) y state (local).
- **H-14 (r4).** El project debe poder reproducirse en cualquier máquina: en el manifest, nada de rutas absolutas.
- **H-15 (r5).** Para seleccionar skills hace falta que la selección sea un dato. Resuelto en la ronda 7 con `knowledge.json` y el campo `knowledge` de cada repo.
- **H-17 (r5).** Tools dentro de un repo compartido es un vector de ataque: Trama nunca ejecuta nada de ahí.
- **H-18 (r5).** Las URLs se comparan normalizadas (https, ssh, con y sin `.git`).
- **H-20 (r6).** Un repo en dos proyectos (librería compartida) no cabe en un pointer de una sola URL. En la v1: un loom por repo.
- **H-21 (r6).** `repo add` escribe un archivo versionado en un repo: debe avisarlo, y el commit lo hace el usuario.
- **H-22 (r7). Los symlinks en Windows chocan con la sencillez.** Exigen activar el Modo Desarrollador o tener permisos de administrador. Alternativas:
  - *Junctions* para carpetas: no piden permisos especiales en Windows, pero usan ruta absoluta (si se mueve el project, hay que hacer `trama link` de nuevo).
  - *Hardlinks* para archivos: no piden permisos, pero un `git pull` que modifique el archivo lo reemplaza por uno nuevo y el hardlink queda apuntando al contenido viejo. **Descartados**.
  - *Copias* que Trama regenera en cada `link` o `loom pull`: funcionan en todas partes, pero si alguien edita la copia en el repo, ese cambio se pierde.
  - *Archivos puente* generados que *importan* el original (p. ej. un `CLAUDE.md` que referencia el `AGENTS.md` del loom): depende de que cada agente soporte importar. **Por verificar.**
  Propuesta inicial: junction para carpetas y copia o archivo puente para archivos sueltos. Así nadie tiene que tocar la configuración de Windows.
- **H-23 (r7). El runtime cuenta como instalación.** Node exige tener Node (aunque muchos CLIs de agentes ya lo usan); Python exige Python; Go y Rust producen un **binario único** sin dependencias. Git es obligatorio con cualquier stack. Con D-28, la pregunta es qué tiene que instalar alguien que todavía no tiene nada.
- **H-24 (r7).** `update` y `pull` se confundían: uno migra formatos y el otro trae cambios. Se renombra a `migrate`.
- **H-25 (r7).** Con intención explícita, `loom pull` no clona repos nuevos por su cuenta: los informa y `repo fetch` los clona.
- **H-26 (r7).** El pointer y la carpeta `.trama/` se parecían demasiado. Resuelto con D-30.
- **H-27 (r8). Las acciones con un solo guion chocan con la convención de consola.** Casi todos los analizadores de argumentos interpretan `-new` como `-n -e -w` (banderas cortas combinadas). Hay dos alternativas: sin guion (`trama project new`, como git, docker, gh o kubectl) o con doble guion (`trama project --new`; evita la ambigüedad, pero entonces una acción y un modificador se ven iguales en la línea de comandos). El guion simple se puede implementar con un analizador propio, pero choca con la sencillez (D-28) y con el adoptante global (D-08). **Se recomienda reconsiderarlo.**
- **H-28 (r8). Los comandos sin sujeto natural** (`link`, `unlink`, `status`, `doctor`, `migrate`) se asignaron a `project`, porque actúan sobre el directorio completo.
- **H-29 (r8). Un modificador `--via-repo` en `project -join` cambiaría lo que *significa* el argumento** (URL de loom o de repo). Por eso se hizo una acción propia: `-join-via-repo`.
- **H-30 (r8). `skill -add` acepta una ruta o una URL.** Adivinar cuál es contradice D-24, así que se exige `--from-path` o `--from-git`.
- **H-31 (r8). `project -migrate` puede modificar el loom**, que es compartido. Si el formato del loom cambia, el resultado hay que publicarlo con `loom -push`, y los demás miembros lo reciben con `loom -pull`. Hace falta definir qué pasa si dos personas migran a la vez, o si alguien con una Trama vieja hace pull de un loom ya migrado.
- **H-32 (r8). "No tocar nada" necesita una lista exacta**, porque Trama sí escribe dentro de la carpeta de cada repo (links y su bloque en `.git/info/exclude`), aunque fuera del contenido versionado. La lista blanca y las salvaguardas quedaron en la sección *Protección de los repos de código*.
- **H-34 (r9). Símbolos para marcar acciones.** Descartados: `#` (comentario en bash y PowerShell), `/` (Git Bash lo convierte en ruta), `@` (*splatting* en PowerShell), `!` (historial en bash), `~` (carpeta personal) y `^ % $ & |` (especiales en cmd o en todos los shells). Candidatos: `:` y `+`. El guion simple es seguro en los shells; su problema era solo de convención.
- **H-35 (r9). Los shells quitan las comillas antes de entregar los argumentos.** `"link"` y `link` le llegan iguales a Trama. Por eso, para encadenar acciones hace falta un marcador.
- **H-36 (r9). Un valor por defecto no es lo mismo que una autodetección.** El valor por defecto es fijo y está documentado; la autodetección cambia el comportamiento según lo que encuentre. El primero cumple D-24; la segunda no.
- **H-37 (r9). El commit acotado del pointer tiene sus riesgos:** los hooks del usuario se ejecutan (y pueden fallar), puede haber cambios en el *staging* y el repo puede estar en un estado intermedio (merge, rebase). Las reglas quedaron en la sección *Protección*.
- **H-38 (r10). Claude Code tiene bugs repetidos con skills enlazadas:** la app de escritorio salta las entradas que son symlink, una regresión dejó de cargar `~/.claude/skills` cuando era un symlink, una carpeta enlazada completa no se recorre y una actualización automática borró symlinks de skills. En cambio, **sus imports en `CLAUDE.md` están documentados**: rutas relativas (al archivo que importa) o absolutas, hasta cuatro saltos, y los espacios de una ruta se escapan con `\`.
- **H-39 (r10). OpenCode es más tolerante.** Busca skills en `.opencode/skills` y, por compatibilidad, en `.claude/skills` y `.agents/skills`. Además, su `opencode.json` acepta un arreglo `skills` con carpetas adicionales y un arreglo `instructions` con archivos y patrones. No interpreta referencias dentro de `AGENTS.md`. Hay instalaciones populares que dependen de symlinks en OpenCode. *Efecto colateral:* si están activos los adapters de Claude Code y de OpenCode, OpenCode puede ver la misma skill dos veces; gana una por nombre.
- **H-40 (r10). Go frente a C# y Rust, con *vibecoding*:**
  - **Go:** un ejecutable estático pequeño; compila para Windows y Linux **desde una sola máquina**; un lenguaje pequeño, fácil de revisar para quien solo supervisa la arquitectura, y que los agentes generan con soltura.
  - **C#:** el más cercano a Java, así que es fácil de leer. Pero Native AOT **no compila entre sistemas operativos** (hace falta construir en cada sistema, p. ej. con una matriz de CI), y un binario hecho en una versión de Linux solo corre en esa versión o en posteriores. Además impone límites: nada de carga dinámica ni generación de código en tiempo de ejecución, y trimming obligatorio.
  - **Rust:** el más robusto, pero el *borrow checker* hace que los agentes iteren más, y el código es más difícil de auditar.
  Para una herramienta cuya virtud principal es instalarse sin fricción, Go gana.
- **H-41 (r10). Cursor también tiene varios bugs con skills y reglas enlazadas** (es relevante para cuando se agregue su adapter). Refuerza D-47: la estrategia es por agente.
- **H-42 (r12). La limpieza tras `knowledge :import` es la segunda excepción a la protección,** así que va acotada:
  - solo borra archivos que **sí copió** al loom y cuyo hash coincide con la copia;
  - muestra la lista exacta y pide confirmación por consola (`y/N`, por defecto **no**);
  - borra con `git rm` y un commit acotado a esos archivos.
- **H-43 (r12). Candado del push en repos de código:** Trama solo hace push si **todos** los commits locales que faltan subir son suyos (el del pointer o el de la limpieza). Si hay commits del usuario sin subir, se niega y avisa. Así nunca publica trabajo ajeno.
- **H-44 (r12). Los agentes son una elección personal, no del proyecto.** Si el loom los impusiera, cada persona recibiría archivos de agentes que no usa. Por eso el loom solo declara cuáles soporta.
- **H-45 (r12). Choque de nombres con "adapter"** (definición interna de Trama frente a la carpeta del knowledge). Ver la sección *Vinculación de agentes*.
- **H-46 (r12). Los comandos y subagentes comunes pueden necesitar un formato distinto en cada agente** (el frontmatter de `.claude/commands` y el de `.opencode/commands` no son idénticos). La carpeta de cada agente debería poder reemplazar a una común con el mismo nombre. *Por verificar.*
- **H-47 (r13). Las skills son portables entre agentes** (mismo `SKILL.md`, rutas compartidas `.agents/skills` y `.claude/skills`). Para la mayoría de los agentes, una sola materialización en `.agents/skills/` alcanzaría; Claude Code necesita `.claude/skills/`. Si OpenCode o Cline leen las dos carpetas, verán la skill dos veces (gana una por nombre).
- **H-48 (r13). Los subagentes y los comandos sí necesitan traducción por driver** (H-46 confirmado). Propuesta: un formato canónico en Markdown con frontmatter mínimo (`name`, `description`, el cuerpo como prompt) en `knowledge/main/agents/` y `commands/`. Cada driver lo traduce al formato de su agente (Claude md, OpenCode md con `mode: subagent`, Codex TOML, Gemini TOML), y un archivo en `adapters/<agente>/` con el mismo nombre reemplaza a la traducción.
- **H-49 (r13). Precisión sobre OpenCode:** según su documentación, los subagentes viven en `.opencode/agents/` (con `mode: subagent`) y se invocan con `@`; las skills las carga el modelo con su *skill tool*, y los comandos se invocan con `/`. No encontré en la documentación el cambio de agente con Shift+Tab de la v3 (puede ser de una versión más nueva).
- **H-50 (r13). El modo repo no decía en qué repos se materializa cada agente.** Propuesta: `agent :add --repos "<lista>|all"` (por defecto **all**). Con `all`, un repo agregado después recibe al agente automáticamente.
- **H-33 (r8). `git add -A` en el loom puede publicar secretos** (un `.env` en tools o documents). El loom necesita un `.gitignore` base, y `loom -push` debe mostrar la lista de archivos antes de comitear.

## Preguntas abiertas

- P-19: ¿El flujo de la v1 (ronda 9) te cuadra?
- ~~P-22~~ D-47, D-48, D-49.
- P-27: Verificar el marcador `:` en bash, zsh, PowerShell, cmd y Git Bash (prueba técnica).
- P-28: Qué pasa si dos personas migran el loom a la vez (H-31).
- P-29: Cómo descubre Cline las instrucciones y las skills, y si sigue enlaces (no se encontró información confiable).
- ~~P-31~~ D-51. ~~P-32~~ D-52. ~~P-33~~ D-53.
- P-34: Formato de commands y subagentes por agente: ¿la carpeta de cada agente puede reemplazar a una común? (H-46)
- ~~P-35~~ D-59.
- ~~P-36~~ D-61. ~~P-37~~ D-60.
- P-30: Prueba técnica (*spike*) en Windows y Linux: ¿una junction cuenta como symlink para OpenCode y para Claude Code? ¿El `@import` funciona con rutas relativas que salen del repo?

*Resueltas en la ronda 9:* P-04 (D-46), P-17 (D-40), P-18 (D-43), P-23 (D-42), P-24 (D-35), P-25 (D-41), P-26 (D-44).

## Riesgos

- R-01: Competir sin diferencial claro. *Mitigado por D-12 y D-16.*
- R-02: Las convenciones personales frenan la adopción. *Mitigado por D-09.*
- R-03: La SPEC 0.1 está desactualizada en casi todo. Se reescribe en inglés al cerrar la formulación.
- R-04: Un loom a medio fusionar (con conflictos sin resolver) no debe romper los links. `loom pull` usa `--ff-only` y se detiene ante conflictos.
- R-05: Enlaces en Windows sin permisos (H-22).

---

## Historial de rondas

### Ronda 1 — Propósito y usuario
Respuestas: para mí primero · agentes desincronizados · que otros lo adopten · `link.ps1` se queda corto. → H-01 a H-03.

### Ronda 2 — Diferenciación
Respuestas: estructura rígida · multi-repo · construir y diferenciar · desarrollador global. → H-04 a H-06.

### Ronda 3 — Alcance de la v1
Respuestas: inglés en todo · ver costos de los hitos · multi-repo + skills · OpenCode + Claude Code. → H-07 a H-09.

### Ronda 4 — Modelo de conocimiento compartido
Planteamiento de Adolfo: dejar el conocimiento en un repo accesible. Respuestas: repo propio · pointer mínimo · equipo de un proyecto · `update` antes de skills. → H-10 a H-14.

### Ronda 5 — Modelo de datos
Respuestas: manda el manifest · solo cuáles repos · documents y tools en el loom · pointer con URL. → H-15 a H-18.

### Ronda 6 — Flujo y nombres
Respuestas: segregación después · loom · local o remoto · ambas URLs. → H-19 a H-21.

### Ronda 7 — Correcciones de Adolfo (2026-11-28)
1) Intención explícita, sin `init` que actúe distinto según lo que encuentre. 2) *project* = directorio completo; *loom* = knowledge, documents y tools. 3) Pide revisar los nombres. 4) Las skills no se posponen y quedan listas para la segregación. 5) Trama hace pull del loom. 6) Sencillez; lenguaje y stack sin decidir; Windows y Linux. → D-24 a D-29, H-22 a H-26, nueva forma y flujo.

### Ronda 8 — Nombres, formato de comando y protección (2026-11-28)
1) Pointer: `.trama-loomref.json`. 2) Pregunta por skills globales frente a la segregación → aclarado: el pool almacena y el knowledge selecciona. 3) Formato `trama <sujeto> -<acción> "<arg>" [--mod]`. 4) Protección fuerte: en los repos de código solo se toca el pointer. 5) Trama hace commit y push del loom, básico por ahora. → D-30 a D-34, H-27 a H-33, tabla de comandos en el nuevo formato.

### Ronda 9 — Formato de comando, modificadores y cierre de pendientes (2026-11-28)
1) Pide evaluar símbolos y corrige el orden: `trama <sujeto> -<acción> [--mod] "<arg>"`, con varias acciones por comando. 2–3) Modificadores con valor por defecto, que se pueden escribir explícitos o con una variante. 4) Si se puede, que Trama solo lea los pointers de los repos. Respuestas: marcador `:` · formato listo para varias acciones, v1 con una · Trama comitea el pointer con un commit acotado · solo el pool · un loom por repo · se detiene ante un formato más nuevo · `--from git` por defecto · éxito = lo usa en todos sus proyectos, un equipo real y un issue o PR de un desconocido. → D-35 a D-46, H-34 a H-37.

### Ronda 10 — Materialización, lenguaje e instalación (2026-11-28)
Respuestas: "sin enlaces" sí, pero sin que los bugs de Claude Code decidan por todos (OpenCode le funciona con symlinks; verificar OpenCode y Cline) · elegir entre Go, Rust y C# (Java descartado), *vibecoding* · Releases + script · no tocar los archivos de agente existentes y avisar. → D-47 a D-50, H-38 a H-41, tabla de materialización por adapter.

### Ronda 11 — Escenarios de validación (2026-11-28)
Adolfo planteó dos escenarios: migrar Cuentera (api + bot, con documentación y archivos de agentes) y arrancar un proyecto nuevo (visor web de archivos de MS Project / ProjectLibre). Recorrerlos con el modelo actual dejó al descubierto los huecos G-1 a G-8. El más importante es G-5: el modo project.

### Ronda 12 — Vinculación de agentes (2026-11-28)
Respuestas a la ronda 11: los dos modos, con el repo como principal (Claude planifica en modo project; OpenCode desarrolla en modo repo y solo necesita su repo y parte del loom) · `knowledge :import` entra en la v1 y Trama puede borrar los restos con confirmación · se permite el push · faltaba definir cómo se vinculan los agentes. Respuestas de la ronda: el loom declara y cada persona activa · el modo por agente al activarlo · en modo repo, el knowledge más una selección · las instrucciones comunes más la carpeta de cada agente, como en la capa AGT actual. → D-51 a D-58, H-42 a H-46.

### Ronda 13 — En qué repo trabaja el agente y formatos por agente (2026-11-29)
Adolfo preguntó a qué repo se conecta un agente en modo repo, aceptó el nombre **driver** y pidió verificar cómo organizan sus comandos y subagentes Claude Code, Codex, Cline y otros clientes. → D-59, H-47 a H-50 y la tabla comparativa de agentes.

### Cierre de la formulación (2026-11-29)
Adolfo aceptó todas las especificaciones. → D-60 a D-62. Siguiente paso: la SPEC 0.2.
