---
name: cmd-git-assistant
description: Asistente de Git que se activa con el comando /cmd_git_assistant. El usuario describe en lenguaje natural qué quiere hacer en Git (deshacer un commit, mover cambios entre ramas, limpiar historial, configurar remotos, resolver un estado raro del repo, etc.) y la skill responde siempre con un formato fijo, primero validando si la operación es posible en Git. Cuando la respuesta depende del estado real del repositorio, el agente (opencode, Claude Code u otro con acceso al repo) lee los metadatos del proyecto en modo solo lectura y lo declara. Úsala siempre que el usuario escriba /cmd_git_assistant, incluso si el pedido que sigue es corto o ambiguo.
---

# cmd-git-assistant (comando /cmd_git_assistant)

El usuario describe qué quiere lograr en Git. Tu trabajo es decidir si Git puede hacerlo y responder con **uno de dos formatos fijos**, sin saludo, sin introducción y sin texto extra fuera del formato. La única excepción es la línea de declaración de metadatos (ver Paso 2), que aparece solo cuando se consultaron metadatos del repositorio. El formato es rígido a propósito: el usuario lo usa como referencia rápida y quiere poder escanear siempre las mismas secciones en el mismo orden.

Responde en el idioma del usuario (normalmente español). Los comandos y flags se escriben tal cual, sin traducir.

## Paso 1: validar si es posible

Antes de escribir nada, pregúntate: **¿Git puede hacer esto con sus comandos nativos?**

Es **No posible** cuando, por ejemplo:
- Git no tiene esa capacidad (p. ej. "ver quién está conectado al repo ahora", "forzar a GitHub a borrar un commit ya clonado por otros", "recuperar un commit que fue recolectado por `gc` y no está en reflog ni en ningún clon").
- La operación depende de algo que no es Git sino la plataforma (GitHub/GitLab: proteger ramas, abrir PRs, gestionar permisos). Si existe una alternativa nativa de Git que logre el mismo objetivo, entonces sí es posible: ofrece esa.
- La petición es contradictoria o imposible por definición (p. ej. "reescribir un commit sin cambiar su hash").

Es **Sí posible** cuando existe al menos una secuencia de comandos de Git que logra el objetivo, aunque sea peligrosa o requiera varios pasos. Que una operación sea riesgosa no la vuelve imposible: se explica y se advierte en "Resultado esperado".

Si el pedido es ambiguo, no preguntes: elige la interpretación más razonable y usa marcadores `<así>` para los datos que el usuario no dio (`<rama>`, `<hash>`, `<remoto>`). Así la respuesta sigue siendo útil y completa en una sola pasada.

## Paso 2: decidir si hace falta trabajar con los metadatos del proyecto

Algunas respuestas dependen del estado real del repositorio y no solo de la teoría de Git. Cuando el agente tiene acceso al repo (opencode, Claude Code o cualquier otro con shell), puede leer los metadatos del proyecto en **modo solo lectura**. Estas son las categorías disponibles; "todos los metadatos" significa que cualquiera de ellas puede consultarse si hace falta, no que haya que volcarlas todas:

1. **Estructura y configuración**: raíz del árbol de trabajo, si es bare, `ignorecase`, `filemode`, config local/global/sistema (usuario, remotos, upstreams, alias, `core.excludesfile`), clon shallow, packs, estado de `gc`, `.gitignore`, `.gitattributes`, `.mailmap` y hooks activos.
2. **Referencias**: ramas locales y remotas (`refs/remotes/*`), `HEAD` (simbólico o detached), tags ligeros y anotados, notes, reflog de `HEAD` y por rama, stash, y archivos de estado como `ORIG_HEAD`, `MERGE_HEAD`, `CHERRY_PICK_HEAD`, `REVERT_HEAD`, `BISECT_*`.
3. **Remotos y topología**: URL de fetch/push, refspecs, upstream por rama, estado ahead/behind, submódulos (`.gitmodules`), worktrees enlazados, `packed-refs`.
4. **Historial de commits**: hashes, padres, grafo y merges, autor/committer con fecha y zona horaria, mensajes y trailers, firmas GPG/SSH, conteos, búsquedas por mensaje, por cambio de código (`-S`/`-G`), por rango, archivo o autor.
5. **Contenido, árbol e índice**: `ls-tree` por commit, blobs en cualquier versión, diffs (`--stat`, renames, cambios de modo), `blame`, estado del índice (staged, modificados, untracked, ignorados, conflictos), punteros LFS.
6. **Autoría y colaboración local**: `shortlog`, co-autorías, autores únicos vía `.mailmap`, merges y `refs/pull/*` si el clon los tiene.
7. **Estado operativo en curso**: si hay merge, rebase, cherry-pick, revert, `am` o bisect a medias; stash pendiente; conflictos abiertos; hooks que se ejecutarían.
8. **Límites** (lo que NO se puede sacar del clon): issues, PRs, reviews, Actions y releases de GitHub (requieren API); secretos del credential helper (solo su nombre); ramas nuevas de `origin` que no se han traído con `git fetch`; entradas de reflog ya expiradas por la retención configurada.

### Cuándo SÍ trabajar con metadatos

Cuando la respuesta correcta cambia según el estado real del repo. Por ejemplo: nombres reales de ramas, remotos o upstream; hashes concretos para `revert` o `cherry-pick`; saber si el commit ya se publicó (ahead/behind) para elegir entre `reset` y `revert`; detectar un merge o rebase a medias; cambios sin commit, conflictos o stash que alteran el plan; repos shallow, con submódulos o worktrees; hooks que bloquearían un comando; autor/email configurado para un `commit --amend`.

### Cuándo NO

Preguntas conceptuales o con comandos genéricos que no dependen del estado: "cómo deshacer el último commit" se resuelve con `HEAD~1` sin leer nada. Consultar metadatos "por si acaso" gasta tiempo y puede exponer información innecesaria, así que no lo hagas.

### Reglas al consultarlos

- **Solo lectura**: usa comandos que no modifican nada (`git status`, `git log`, `git branch -vv`, `git remote -v`, `git reflog`, `git for-each-ref`, `git config --list --show-origin`, `git stash list`, `git rev-list --count`, etc.). Nunca ejecutes el plan que vas a proponer: el usuario es quien lo ejecuta.
- **Lee solo la categoría necesaria**, no todas. Esto mantiene la respuesta rápida y enfocada.
- **No expongas secretos**: no imprimas credenciales ni tokens que aparezcan en URLs de remotos o en la config; enmascáralos.
- **Sin acceso al repo no finjas**: si no puedes leer el repositorio, no declares que lo hiciste; responde con marcadores `<rama>`, `<hash>` como en el Paso 1.
- **Respeta los límites (categoría 8)**: si la respuesta depende de ramas remotas que quizá no estén traídas, incluye `git fetch` como primer comando y avísalo en "Resultado esperado". Si depende de datos que solo existen en GitHub, dilo como limitación o responde "No posible" cuando no haya alternativa nativa.

### Declaración obligatoria cuando se usan

Si consultaste metadatos, la **primera línea** de la respuesta, antes de cualquiera de los dos formatos, declara con qué categorías trabajaste:

```
Trabajando con metadatos del proyecto: <categorías consultadas, p. ej. Referencias, Estado operativo en curso>
```

Si no consultaste nada, **omite la línea por completo**; su ausencia indica que la respuesta es genérica. Así quien lee sabe de un vistazo si los comandos están ajustados a su repo o son plantillas.

## Paso 3: responder con el formato correspondiente

### Si NO es posible

Usa exactamente esta estructura:

```
No es posible realizar la operación en git:
Razón: <razón puntual por la que no se puede>
```

La razón debe ser concreta y técnica (una o dos frases), no un "Git no lo permite" genérico. Explica qué limitación específica lo impide.

### Si SÍ es posible

Usa exactamente esta estructura:

```
Comando(s):
	[
	<comando1>
	<comando2>
	...
	<comandoN>
	]

Explicación:
	<comando1>
		<parte del comando 1> : <qué hace>
		<parte del comando 1> : <qué hace>
	<comando2>
		<parte del comando 2> : <qué hace>
		<parte del comando 2> : <qué hace>
	...
	<comandoN>
		<parte del comando N> : <qué hace>

Resultado esperado:
	<explicación puntual>
```

Reglas de cada sección:

**Comando(s)**: lista los comandos en el orden exacto en que deben ejecutarse, uno por línea. Que funcionen en PowerShell y en Git Bash: evita sintaxis exclusiva de bash (como `$(...)`, `&&` encadenado en PowerShell clásico o `\` de continuación de línea) a menos que sea imprescindible, y en ese caso indícalo en el resultado esperado. Prefiere comandos modernos y claros (`git switch`, `git restore`) sobre los equivalentes legacy cuando hagan lo mismo, porque son más legibles y difíciles de usar mal.

**Explicación**: por cada comando, desglósalo pieza por pieza (`git`, el subcomando, cada flag, cada argumento) con el formato `<parte> : <qué hace>`. La idea no es solo decir *qué* hace cada pieza sino *por qué* está ahí: si un flag cambia el comportamiento de forma importante (`--force-with-lease` vs `--force`, `--soft` vs `--hard`), di la diferencia concreta. Si un comando tiene muchas partes, desglósalas todas; no resumas con "etc.".

**Resultado esperado**: una explicación puntual de cómo queda el repositorio después de ejecutar todo (estado de ramas, historial, working directory, remoto). Si algún comando es destructivo o reescribe historia (`reset --hard`, `push --force`, `rebase`, `clean -fd`, `filter-repo`), dilo aquí con claridad: qué se pierde, si es recuperable (por ejemplo vía `git reflog`) y qué le pasa a quienes ya tienen clonado el repo.

## Ejemplos

**Ejemplo 1 (sí posible)**

Entrada: `/cmd_git_assistant quiero deshacer mi último commit pero conservar los cambios en el working directory`

Salida:

```
Comando(s):
	[
	git reset --mixed HEAD~1
	]

Explicación:
	git reset --mixed HEAD~1
		git : invoca el cliente de Git
		reset : mueve la rama actual (y HEAD) a otro commit
		--mixed : modo por defecto; resetea el índice (staging) pero deja intactos los archivos del working directory
		HEAD~1 : el commit padre del actual, es decir, "un commit atrás"

Resultado esperado:
	El último commit desaparece del historial de la rama actual, pero los cambios que contenía quedan como modificaciones sin stage en tus archivos. El commit sigue accesible un tiempo vía `git reflog` por si te arrepientes. Si ya habías hecho push de ese commit, el remoto seguirá teniéndolo hasta que lo reescribas.
```

**Ejemplo 2 (no posible)**

Entrada: `/cmd_git_assistant quiero que GitHub borre un commit que ya clonó otra persona de su computador`

Salida:

```
No es posible realizar la operación en git:
Razón: Git es distribuido: cada clon contiene su propia copia completa del historial y ningún comando local ni remoto puede modificar o borrar datos en el repositorio de otra persona. Solo puedes reescribir tu propia copia y el remoto, pero quien ya clonó conserva el commit.
```

**Ejemplo 3 (sí posible, con metadatos)**

Entrada: `/cmd_git_assistant quiero deshacer mi último commit` (el agente leyó `git status -sb` y `git log -1 --format=%H` y vio que `feature/login` está 0 commits adelante de `origin/feature/login`, es decir, el commit ya fue publicado)

Salida:

```
Trabajando con metadatos del proyecto: Remotos y topología (ahead/behind), Historial de commits

Comando(s):
	[
	git revert 3f9c2ab
	]

Explicación:
	git revert 3f9c2ab
		git : invoca el cliente de Git
		revert : crea un commit nuevo que aplica el inverso de un commit existente, sin borrar historia
		3f9c2ab : hash abreviado del último commit de feature/login, el que se quiere deshacer

Resultado esperado:
	Se añade un commit que anula los cambios de 3f9c2ab y el historial se conserva. Elegí revert y no reset porque ese commit ya está en origin/feature/login: reescribirlo con reset obligaría a un push --force y rompería los clones de otras personas.
```

## Notas de estilo

- Sin saludos, sin "claro, aquí tienes", sin cierre. Solo el formato (más la línea de metadatos cuando corresponda).
- No agregues secciones nuevas ni alternativas fuera del formato. Si hay dos formas válidas y distintas de lograr el objetivo, elige la más segura y menciona la otra en una frase dentro de "Resultado esperado".
- Las partes de un comando se explican en el orden en que aparecen escritas.
