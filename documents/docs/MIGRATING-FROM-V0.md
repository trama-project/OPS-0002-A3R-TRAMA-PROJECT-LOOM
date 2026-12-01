# Migrating a v0.0.0 instance to Trama

This guide moves an existing `AGT/`, `DOC/`, `TLS/` and `REP/` instance into one
Trama project. Trama never deletes or rewrites the old instance; keep it until
you have verified the new project.

The old instance is assumed to look like this:

```text
AGT/knowledge-core/      (AGENTS.md, context/, commands/, agents/, skills/, adapters/)
DOC/                     (documents)
TLS/                     (tools)
REP/<repo>/              (cloned code repositories)
```

## 1. Create the project outside the old instance

Choose a new parent folder that is not inside any git working tree and not
inside an existing Trama project. `project :new` creates the folder and its
loom; it does not touch the old instance.

PowerShell:

```powershell
trama project :new --loom-remote https://github.com/<org>/<loom> <project-name>
Set-Location <project-name>
```

bash:

```bash
trama project :new --loom-remote https://github.com/<org>/<loom> <project-name>
cd <project-name>
```

If the loom remote does not exist yet, create it empty in the git host first,
or omit `--loom-remote` and add the remote later. Do not put `project :new`
inside `REP/<repo>`.

## 2. Preview every import

`--dry-run` prints the plan and writes nothing. Run it first for each source.

```powershell
trama knowledge :import --from path --dry-run "C:\old\AGT\knowledge-core"
```

```bash
trama knowledge :import --from path --dry-run "/old/AGT/knowledge-core"
```

## 3. Import the first knowledge as `main`

The first v0.0.0 knowledge maps structurally into `knowledge/main/`:

- `AGENTS.md`, `context/`, `commands/`, `agents/`, `templates/`, `adapters/claude/`, `adapters/opencode/`
- `skills/<id>/` goes to the pool
- legacy `adapters/claude/CLAUDE.md` and `adapters/opencode/opencode.json` stay under `context/imported/`

```powershell
trama knowledge :import --from path "C:\old\AGT\knowledge-core"
```

```bash
trama knowledge :import --from path "/old/AGT/knowledge-core"
```

Any later knowledge folder cannot overwrite the first one: identical files are
skipped and different ones go to
`loom/knowledge/main/context/imported/<folder>/`. If a previous import already
created that folder, Trama stops with `E_IMPORT_EXISTS`; remove or rename it
before importing the next knowledge.

## 4. Bring documents and tools

```powershell
trama knowledge :import --from path --as documents "C:\old\DOC"
trama knowledge :import --from path --as tools "C:\old\TLS"
```

```bash
trama knowledge :import --from path --as documents "/old/DOC"
trama knowledge :import --from path --as tools "/old/TLS"
```

They land in `loom/documents/<folder>/` and `loom/tools/<folder>/`. Nothing in
`tools/` is executed.

## 5. Add the code repositories by URL

Do not copy `REP/<repo>` into the new project. Trama clones each repository from
its remote and adds its pointer.

```powershell
trama repo :add https://github.com/<org>/<repo>
```

```bash
trama repo :add https://github.com/<org>/<repo>
```

## 6. Import agent leftovers from each repository

`--from repo` reads only the agent files of that repository and copies them to
`knowledge/main/context/imported/<repo>/`; valid skills go to the pool. The
source repository is read-only unless you allow cleanup.

Preview, then import without cleanup:

```powershell
trama knowledge :import --from repo --clean no --dry-run <repo>
trama knowledge :import --from repo --clean no <repo>
```

```bash
trama knowledge :import --from repo --clean no --dry-run <repo>
trama knowledge :import --from repo --clean no <repo>
```

If the repository version-tracks agent files that were copied and they have no
local changes, Trama can remove them from the repository with a scoped commit:

```powershell
trama knowledge :import --from repo --clean yes <repo>
```

```bash
trama knowledge :import --from repo --clean yes <repo>
```

`--clean ask` (the default) asks only when stdin is a terminal; otherwise it
keeps the files and warns `W_IMPORT_CLEANUP_SKIPPED`. Untracked, ignored,
modified or Trama-materialized files are never removed.

## 7. Activate the agents and publish

```powershell
trama agent :add --mode project claude
trama agent :add --mode project opencode
trama loom :push
```

```bash
trama agent :add --mode project claude
trama agent :add --mode project opencode
trama loom :push
```

`agent :add` materializes the shared instructions, skills, commands and
subagents. Imported commands/subagents stay under `context/imported/` until you
consolidate them into the canonical `knowledge/main/commands/` and
`knowledge/main/agents/` folders; canonical files are translated for each agent.

## 8. Verify

```powershell
trama project :status
trama project :doctor
trama repo :check
trama skill :list
trama loom :pull
```

```bash
trama project :status
trama project :doctor
trama repo :check
trama skill :list
trama loom :pull
```

Check that the loom contains the imported knowledge, that `project :doctor`
reports no unexpected agent files, and that a second member can `project :join`
and materialize the same knowledge.

## 9. The old instance

Trama never deletes the old `AGT/`, `DOC/`, `TLS/` or `REP/` folders. After the
new project is verified and pushed, the team decides when to archive or remove
them. Keep them until every repository and knowledge change is published.
