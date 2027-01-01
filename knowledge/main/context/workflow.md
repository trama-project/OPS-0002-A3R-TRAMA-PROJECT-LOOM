# Cómo se trabaja en Trama

Lo que un agente nuevo necesita para colaborar sin repetir errores. Complementa `AGENTS.md` (reglas duras) y `status.md` (estado).

## Roles

| Quién | Hace | No hace |
|---|---|---|
| **Adolfo** | Decide el rumbo, la arquitectura y el alcance; aprueba planes; hace **todos** los commits, pushes, tags, releases y `trama loom :push`; ejecuta las pruebas manuales | No escribe el código (vibecoding: interviene en idea, flujo y arquitectura) |
| **Claude** | Formula (método por rondas), escribe planes `PLN####`, ordena a OpenCode por T3 Code, revisa el resultado contra plan y SPEC, prepara mensaje de commit y pasos de publicación | No escribe código del producto; no hace commit ni push; ningún modelo de Claude genera código |
| **OpenCode** | Ejecuta los planes desde T3 Code en WSL2: código, pruebas, docs, registro en el plan, changelog del loom, `status.md` y SPEC | No hace commit ni push del repo ni del loom; no usa red en pruebas |

OpenCode corre en WSL2 (proyecto en `/home/a-cubica-r/dev/projects/TRAMA-PROJECT`) desde T3 Code (`http://localhost:3773`, CLI `~/.local/bin/t3`). Modelo de OpenCode: solo DeepSeek 4.1 Flash de OpenCode Go, fijado por `opencode.json` en la raíz del proyecto (sin versionar); sin modelo de respaldo ni alternativa. Si no está disponible, se para y se informa.

## Ciclo de una versión

1. **Formulación** (si hay dudas de rumbo): rondas de 3–4 preguntas con opciones, registro vivo de decisiones `D-nn`, supuestos `S-nn`, hallazgos `H-nn` y preguntas `P-nn` (ver `documents/formulation/`).
2. **Plan** en `context/plans/PLN####-<slug>.md`, dividido en tandas, con sección §6 de registro.
3. **Ejecución:** OpenCode corre **todas las tandas sin parar** y entrega un resumen corto.
4. **Revisión de Claude:** lee el resumen en T3 y comprueba en disco lo clave (archivos, codificación, greps). Si hay fallos, devuelve una lista numerada de arreglos y se repite.
5. **Publicación** (Adolfo): ver `environment.md` → "Publicar una versión".
6. Versión según `decisions/ADR0003-convencion-de-versiones.md`.

Las revisiones automáticas se programan 2–3 minutos antes de lo que se estime; si OpenCode no ha terminado, se vuelve a mirar cada 2–5 minutos. Claude cuida su consumo de tokens: revisa y ordena, no ejecuta.

## Límites de seguridad (siempre vigentes)

- Tests solo en `t.TempDir()` con remotos bare locales inyectados por política; sin red.
- Nada en el binario puede habilitar `file://`.
- En repos de usuario Trama solo escribe a través de `guard`: pointer, commit acotado a ese archivo, push lock, nunca `--force`.
- Nunca borrar lo que Trama no creó; nunca borrar recursivamente el destino de un enlace.
- Trama nunca ejecuta skills, herramientas ni comandos MCP. De una variable de entorno comprueba la presencia; solo `mcp :show` mira además si está vacía y, con `--reveal` en un terminal real, muestra su valor (sin guardarlo ni escribirlo; lo revelado queda en el historial de la consola y un agente que crea su propio terminal puede revelarlo). Única excepción de lectura de credenciales: `W_MCP_VAR_CHARS` examina el valor de una variable en memoria y nunca lo imprime, guarda ni muestra su longitud.
- `loom :push` rechaza secretos literales; las definiciones MCP solo usan referencias `${VAR}`.
- No pegar credenciales en chats con agentes; si ocurrió, rotarlas.

## Cómo escribir guías para Adolfo

- Decir qué crear y dónde (repos, carpetas) y cómo abrir cada app en la ubicación correcta.
- Etiquetar el shell de cada comando (**PowerShell** o **bash**/cmd); nunca mezclarlos sin marca.
- **Las advertencias van primero**, antes de los pasos, nunca al final (lección: se borró `$env:TEMP\trama-m8` porque el aviso llegó tarde).
- Pasos numerados, explícitos; pedir que pegue las salidas raras.

## Lecciones aprendidas

| Qué pasó | Regla que quedó |
|---|---|
| Pathspecs con glob en limpieza podían borrar otros archivos | `--literal-pathspecs` y restore si falla el commit |
| `exit` dentro de `irm \| iex` cerraba la consola | El instalador lanza excepción; `exit 1` solo como archivo |
| Escribir PATH con `[Environment]` expandía variables | Registro `ExpandString` + broadcast `WM_SETTINGCHANGE` |
| Un `trama` viejo antes en el PATH | El instalador avisa |
| OpenCode recortó `cmd-analyze-project` a 2,7 KB en una reorganización | Al mover conocimiento, comparar tamaños antes/después |
| OpenCode 2.x (servicio en segundo plano) no veía variables nuevas | Reiniciar sesión/equipo tras crear variables (H-21) |
| Un MCP local y el propio agente ven todo el entorno del usuario | Advertencia en el prompt de confianza (H-17/H-19) |
| Docs en Windows-1252 se veían rotos en GitHub | Prueba `TestDocsAreValidUTF8`; todo en UTF-8 sin BOM |
| `loom :relocate` abortaba si el origin ya era la URL nueva | `--from "<url-vieja>"` (1.2.1) |
| `project :join --dir "."` creó una carpeta que el usuario no esperaba | `--dir` es la carpeta padre; el nombre sale de `loom.json` y se anuncia |
| Referencias viejas en la UI de T3 Code fallaban | Buscar el elemento (`find`) antes de cada clic; nunca reutilizar refs |
| PowerShell 5.1 lanzado desde PowerShell 7 por otro proceso hereda su `PSModulePath` y pierde `Get-FileHash` (función de `Microsoft.PowerShell.Utility`) | En `install.ps1` calcular SHA-256 con .NET (`SHA256.Create()` + `FileStream`, cerrar ambos en `finally`), no con funciones de módulos que puedan quedar sombreados; probar 5.1 con un `Microsoft.PowerShell.Utility` simulado al inicio de `PSModulePath` y no limpiar `PSModulePath` en las pruebas |
| La protección de push de GitHub bloqueó el push de la 2.1.0 por un token inventado con forma de GitLab en una prueba | En las órdenes: ningún literal con forma de token en las pruebas; armarlo partido en dos cadenas |
| La CI de la 2.1.0 falló porque una prueba lanzaba `powershell.exe` con el `PSModulePath` heredado | Las pruebas que lancen `powershell.exe` quitan `PSModulePath` del entorno del hijo |
| La ayuda y el builtin citaban `--json` después del sujeto y la ayuda mostraba booleanos que no aceptaban valor separado | Los comandos escritos en ayuda, docs y builtins se validan con una prueba contra la gramática; los booleanos aceptan `--flag`, `--flag=true|false` y `--flag true|false` |
| Lo que se carga en el prompt y lo que documenta una carpeta llevan nombres distintos; `README.md` nunca se carga | Los archivos de agente que sí se cargan usan un nombre explícito (en el loom de Trama, `adapters/<agente>/instructions.md`); `README.md` (cualquier mayúscula) en `adapters/`, `commands/` y `agents/` es documentación y se omite. Un `README.md` de `documents/` elegido en `expose` sí se carga |
| Una sección `mcp` inválida en `opencode.json` se copiaba cruda si el JSON entero no se podía leer | Validar el JSON antes de sanear o copiar; si no es válido, omitirlo con `W_MCP_INVALID` y nunca copiarlo. Comparar MCP duplicados por su forma canónica (`mcp.Marshal`), no por el texto de origen |
| Una migración publicaba repo por repo y restauraba archivos de repos ya publicados si fallaba un push posterior; un MCP dañado detenía los comandos sin nombrar el archivo | Preflight de todos los punteros antes de respaldar o escribir; comitear todos los punteros antes de cualquier push; un push fallido avisa con el nombre del repo y sigue; conservar commits/migrados ante fallo posterior y restaurar solo punteros sin commit. Un MCP dañado se omite con ruta y aviso, y solo `loom :push` se niega a publicarlo |

## Cómo probar Trama (fase actual)

- Proyecto propio: el de Trama (dogfooding), en `/home/a-cubica-r/dev/projects/TRAMA-PROJECT` (WSL2), la carpeta que contiene `loom/` y `repos/`.
- Pruebas automáticas: `go test ./...` en `repos/OPS-0001-A3R-TRAMA-PROJECT-COR` (Go en `/usr/local/go/bin`); usan `t.TempDir()` y remotos bare locales inyectados por política, sin red. En WSL2 no hay `zsh`, `fish` ni `shellcheck`; las pruebas que los necesitan se omiten. Las de Windows se ejecutan en el host con PowerShell 5.1 desde `%TEMP%`.
- Ciclo típico de prueba: `project :join` o `:new` → `repo :add` → `agent :add` → `project :doctor` → abrir el agente dentro del repo (no en la raíz) → verificar que lee `AGENTS.md`/`CLAUDE.md`, comandos y MCP.
- Importar conocimiento existente: `knowledge :import --dry-run` primero, luego sin `--dry-run`, y después `/cmd-trama-normalize` en el agente; revisar y `loom :push`. Para adoptar un proyecto existente, seguir `docs/{en,es}/adopting-existing-projects.md` del repo.
- Prueba manual con MCP: crear un proyecto temporal con `project :new` y un remoto bare local, añadir un servidor MCP de prueba y comprobar `mcp :list`, `project :doctor` y la materialización en el agente; nunca usar proyectos descartados ni credenciales reales.
