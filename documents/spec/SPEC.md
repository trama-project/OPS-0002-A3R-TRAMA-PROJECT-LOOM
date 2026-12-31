# Trama — Specification

> Status: **approved draft 0.10.1** (2026-12-31; 1.7.0 published 2026-12-18). Supersedes draft 0.1 (kept as `SPEC-0.1.md`).
> 0.2.1: M0 results applied (spikes S1-S3, ADR0001, ADR0002).
> 0.2.2: M1-A decisions applied (error codes, value rules, URL form, Windows names, language origin).
> 0.2.3: M1-B closed (git runner, repository protection, `project :new/:join`, `repo :add/:fetch/:remove/:list`, M1-B error and warning codes).
> 0.2.4: M2 closed (drivers, materialization, `agent :add/:remove/:list`, `project :link/:unlink/:status/:doctor`).
> 0.2.5: missing-clone policy `--missing ask|fetch|abort` on `agent :add` and `project :link`.
> 0.2.6: P-31 resolved (Claude skills use `link` by default), H-51 (Worktree) registered, and project destinations inside a git repo or another Trama project refused.
> 0.2.7: M3 closed (`loom :push`, `loom :pull`, `repo :check`), global color flags, `internal/ui` tables and progress, and the `E_LOOM_*` codes and `W_NEW_REPOS`/`W_REPO_REMOVED_UPSTREAM` notices.
> 0.2.8: M4 closed. Pending-migration detection and blocking (`E_MIGRATE_PENDING`), `project :migrate` with backup, atomic apply, guarded pointers, restore (`E_MIGRATE_FAILED`) and `--dry-run`; config migrated in memory with `config.json.bak`. P-28 resolved.
> 0.2.9: M5 closed. Skill pool (`skill :add/:list/:remove`) with `--path`/`--ref`, canonical commands and subagents translated per driver with overrides, new skill/canonical codes and warnings, and faster tests (fixtures and parallelism).
> 0.2.10: M6 closed. `knowledge :import` from a repo or a v0.0.0 path, `--as documents|tools`, `--clean ask|yes|no`, `--dry-run`, safe copy with secret/size/link filters, skill import to the pool, scoped cleanup through `guard`, and the v0.0.0 migration guide.
> 0.3.0: M7 closed. Global `--json` with a stable schema, help per subject and action in English and Spanish, installers with SHA-256 verification, draft release workflow and installer CI, full user documentation, MIT license and community files. Grammar and `format: 1` are fixed as the 1.0 compatibility baseline.
> 0.3.1: fixes from the first real migration. Canonical `name` defaults to the file name, `README.md` in `commands/`/`agents/` is ignored, agent maps accept one nested block (`permission`), installers warn about an earlier `trama` in `PATH`, and the getting-started guide is rewritten.
> 0.4.0: MCP servers designed (§17) from `FORMULACION-MCP.md` (decisions M-D01…M-D13); implementation is milestone M8 (version 1.1), after the spike in §17.10.
> 0.4.1: M8 spike applied (M-D14, M-H17): OpenCode uses the V2 `mcp.servers` layout without a `cmd /c` wrapper; the trust prompt warns that a local server inherits the whole user environment.
> 0.4.2: M8 implemented. Canonical MCP files, Claude and OpenCode translation, per-repo selection, personal opt-out, trust by hash, import with reference conversion, push secret check, doctor findings and `mcp :list/:disable/:enable`; `loom :push` shows the change list before committing. Adds `W_MCP_EXE_MISSING` and `W_MCP_REPO_REFERENCED`; an unknown OpenCode version uses V2.
> 0.4.3: M8 accepted by D-15 with the JL_LOOM validation (local Postgres in Claude CLI and OpenCode); the three Posgrados databases are deferred by Adolfo. OpenCode V2 writes `disabled` and snake_case oauth keys; the Windows doctor reminder includes the OpenCode service/restart and the security docs cover the agent reading the environment and special characters.
> 0.5.0: version 1.2.0. MCP `os` filter and `${TRAMA_LOOM}`; doctor `W_MCP_VAR_CHARS` (the only exception to "presence only", value examined in memory only); `skill :update`; adapter `permission`/`permissions` with `W_ADAPTER_KEY_IGNORED` and `W_ADAPTER_INVALID`; `opencode.jsonc` import with `W_IMPORT_JSONC_INVALID`; `loom :relocate` (resumable through `pendingRelocation`, creates missing pointers) and `repo :relocate` with `W_RELOCATE_MISSING_CLONE`; stale materializations pruned by `project :link`/`loom :pull`; offline `project :migrate --dry-run`; versioning per ADR0003.
> 0.5.1: version 1.2.1. Module path and URLs move to the `trama-project` organization; import ledger and `knowledge :imports/:settle`; embedded `cmd-trama-normalize` with `project :builtins` opt-out and loom precedence; `loom :relocate --from` for an origin that is already new; `project :join --dir` is the parent folder and the destination is announced before cloning; brand assets.
> 0.6.0: version 1.3.0. Several knowledge layers: `main` is the base that always applies and `repos[].knowledge` adds one layer per repo; instructions, commands, subagents and MCP of the layer are added and win name clashes; skills and `expose` are the union. `loom.json` moves to format 2 and the canonical MCP files to format 2 without `repos` (moved to `knowledge/<k>/mcp/`). New `knowledge :new/:assign/:list/:remove`, `skill :enable/:disable --knowledge`, `knowledge :import --into`, the project-mode index `.trama/knowledge-index.md`, the doctor note `knowledge.shadowed` and `W_KNOWLEDGE_SKILLS_ALL`. Segregation controls what is loaded and materialized, not access.
> 0.6.2: version 1.3.2. `loom :push` no longer refuses pending migrations (`E_MIGRATE_PENDING`): it prints them as warnings (`W_MIGRATE_PENDING` in `--json`) and still commits and pushes, so it can leave the loom clean for `project :migrate`; a newer local format is still `E_FORMAT_NEWER`. `project :migrate` keeps requiring a clean loom; `loom :pull` was already exempt.
> 0.7.0: version 1.4.0. Commands, subagents and builtins accept the portable marker `{{loom-absolute-path}}`, replaced at materialization with the absolute local loom path using `/` (repo and project mode get the same path); canonical bodies also render `{{ask-tool}}` per driver. `project :link` and `agent :add` (and the commands that rematerialize) rebuild generated file copies unconditionally, even when edited; `project :doctor` reports `materialization.stale`. New builtin `cmd-create-new-adr` (generic, with the question tool per driver and an ADR standard requested from the user when missing); `cmd-trama-normalize` uses the marker. Trama's loom drops `cmd-analyze-project` and the old `cmd-create-new-adr` file.
> 0.8.0: version 1.5.0. Tab completion (`config :completion <shell>` and the hidden `__complete` subcommand, ADR0004), value kinds in the command table, the `help` subject with topics, detailed help per action and subject, help aliases, `E_CLI_HELP_TRAILING`, and similarity suggestions for unknown subject, action and help-flag typos.
> 0.8.1: version 1.5.1. One file-size limit, `MaxFileSize` = 100 MiB (GitHub's hard per-file limit), shared by `knowledge :import` (files over 100 MB are skipped with `W_IMPORT_TOO_LARGE`) and `loom :push` (changed or new files over 100 MB abort before committing with `E_LOOM_FILE_TOO_LARGE`; deleted files do not count).
> 0.8.2: version 1.5.2. §5.3 clarifies that the final directive `:none` means no path delegation and never suppresses the suggestion lines; only `:files`/`:dirs` delegate to native path completion. Fixes the PowerShell 5.1/7, bash, zsh and fish scripts and requires a behavior test per shell.
> 0.9.0: version 1.6.0. The installers offer to enable tab completion with consent and edit only a marked block in the shell profile; the binary still never edits profiles (§6.7, §14, ADR0004 [V2]).
> 0.9.1: version 1.6.1. Boolean modifiers accept `--flag`, `--flag=true|false` and `--flag true|false`; global `--json` stays before the subject and is corrected in help, docs, builtins and issue templates (§5, §5.3).
> 0.9.2: version 1.6.2. `README.md` (any letter case) in `adapters/<agent>/` is documentation and is no longer loaded as agent instructions in any layer or driver; other `.md` files are unchanged, and a `README.md` from `documents/` chosen in `expose` is still loaded (§7.1, §7.4, §7.6). `E_AGENT_ACTIVE` reports the current `{mode}` along with `{agent}` and the remove/re-add remedy; `agent :add` does not change modes by itself (§6.4, §7.6). `--json` emits `[]` for empty lists, including nested ones (`os` and `plan` are always present), and always includes `warnings` (also on errors; errors still omit `data`); in JSON mode `knowledge :import --into` and `skill :add --knowledge` honor the layer (§5, §6.5, §6.6). Adds the adopting-existing-projects guide and documentation updates.
> 0.10.0: version 1.7.0. `knowledge :import --from path` of a v0.0.0 source reads MCP servers from `adapters/opencode/opencode.json`, `adapters/opencode/opencode.jsonc` and `adapters/claude/.mcp.json` after the root files, imports legacy `permission` into `knowledge/<layer>/adapters/opencode/opencode.json` with rule order preserved and `W_IMPORT_PERMISSIONS`, and keeps only the remaining keys under `context/imported/` with `W_IMPORT_LEGACY_ADAPTER` (`keys`); duplicate MCP servers in one import are compared canonically and conflicts are numbered `-2`, `-3`…; unreadable `opencode.json` is omitted everywhere with `W_MCP_INVALID` and never copied (§10, §17.7, §17.9). `skill :segregate [--dry-run]` replaces `main`'s `"*"` with the pool skills no layer selects explicitly and reports `removedByRepo`; `W_KNOWLEDGE_SKILLS_ALL` also warns when assigning skills to another layer and ends with the `trama skill :segregate --dry-run` remedy; layers with `"*"` warn `W_KNOWLEDGE_LAYER_SKILLS_ALL` from `skill :segregate` (§5.2, §6.5, §7.1).
> 0.10.1: documentation only, no behavior change. 1.7.0 marked as published; the added and removed repositories of `loom :pull` are described as notices, not codes; `skill :enable/:disable` listed in §6.5; size limits written as MiB.
> Every rule here traces to a decision in `FORMULACION.md` (IDs such as D-24 are given in brackets).
> Technical spikes of M0 are recorded in `documents/spikes/M0-RESULTADOS.md`.

---

## 1. Purpose

Trama is a command-line tool that lets a team **share the knowledge their AI coding agents use** (instructions, skills, commands, subagents, documents, tools) across **several code repositories of one project**, while **keeping those repositories clean**.

The knowledge lives in its own git repository, the **loom**. Each code repository receives only a tiny pointer. Trama materializes the knowledge locally, per person and per agent, in the shape each agent expects.

### 1.1 Principles

1. **Simple first.** No complex installation, no special system settings (e.g. no Windows Developer Mode) [D-28].
2. **Explicit intent.** Every action has its own command; Trama never silently changes behavior based on what it finds. Defaults are fixed and documented [D-24, D-38].
3. **Code repositories stay clean and protected.** Trama writes only an allow-listed set of paths in them (§8) [D-13, D-33].
4. **Knowledge is shared through git**, in the loom [D-12].
5. **Agents are a personal choice.** The loom declares which agents a project supports; each person activates the ones they use [D-55].
6. **Windows 10/11 and Linux only** [D-29].
7. **English everywhere** (code, commands, files, docs). Other languages only for console messages; Spanish first [D-09].

### 1.2 Success criteria [D-46]

- Adolfo uses Trama in all his projects (it fully replaces the v0.0.0 layer).
- A real team shares a loom.
- Someone outside his circle opens an issue or pull request.

---

## 2. Glossary

| Term | Meaning | Committed? |
|---|---|---|
| **Project** | The whole local directory: `loom/`, `repos/`, `.trama/`, plus project-mode agent files. One per person. | No |
| **Loom** | The shared central git repository of a project. Holds knowledge, skills, documents and tools. | Yes |
| **Knowledge** | What agents see: instructions, context, commands, subagents and a skill selection. `main` is the base and a repo may add one layer (`knowledge/<k>/`). | Yes (in loom) |
| **Skill** | A folder with `SKILL.md` (Agent Skills standard). Stored once in the loom's skill pool. | Yes (in loom) |
| **Documents / Tools** | Project documentation / project tools. Trama **never executes** anything from `tools/`. | Yes (in loom) |
| **Repo** | A code repository of the project. | Yes (owned by the user) |
| **Manifest** | `loom.json`: the project's repos, supported formats and skill origins. **Source of truth** for composition [D-16]. | Yes |
| **Pointer** | `.trama-loomref.json` in each repo: the loom URL. Entry point only [D-19, D-30]. | Yes |
| **State** | `.trama/state.json`: local facts (versions, paths, active agents, everything Trama created). | No |
| **Driver** | Trama's built-in definition of an agent: expected paths, materialization strategy, translations, version detection [D-59]. | Ships with Trama |
| **Adapter folder** | `knowledge/<k>/adapters/<agent>/`: agent-specific content (entry file, config, role, overrides) [D-58]. | Yes (in loom) |
| **Mode** | Where an agent works: **repo** (inside one repo; default) or **project** (at the project root) [D-51, D-56]. | Local choice |
| **Materialize** | Produce, in a repo or the project root, the files an agent reads (by reference, link or copy). | No |
| **Migration** | A numbered step that upgrades a Trama format (manifest, pointer, state). | — |

---

## 3. Layout

### 3.1 Project (local)

```
cuentera/                          project root (NOT a git repository)
  .trama/
    state.json                     local state
    backup/                        backups taken before migrations
    knowledge-index.md             project-mode index of the knowledge layers
  loom/                            clone of the loom
  repos/
    cuentera-api/                  clone of a code repo
    cuentera-bot/
  CLAUDE.md, .claude/, …           project-mode materialization (only for agents in project mode)
```

### 3.2 Loom (shared)

```
cuentera-loom/
  loom.json                        manifest
  .gitignore                       created by Trama (secrets, OS junk) [H-33]
  skills/<skill-id>/SKILL.md       skill pool
  knowledge/
    main/                          base knowledge (always applies)
      knowledge.json               knowledge descriptor
      AGENTS.md                    common instructions
      context/                     common context
      context/imported/<source>/   imported files that could not map directly
      context/imported/ledger.json import ledger (§4.6)
      commands/                    common commands (canonical format, §7.5)
      agents/                      common subagents (canonical format, §7.5)
      mcp/                         MCP server definitions (canonical JSON, §17)
      templates/
      adapters/
        claude/                    Claude-specific: CLAUDE.md, role, overrides
        opencode/                  OpenCode-specific: opencode.json, plugins/, role, overrides
      context/imported/<repo>/     content brought in by knowledge :import (§10)
    backend/                       optional layer with the same layout; assigned by
                                   repos[].knowledge and added on top of main
  documents/
  documents/brand/                   brand assets (not materialized automatically)
  tools/
```

### 3.3 Code repo

Only these Trama-owned paths may appear (full rules in §8):

```
cuentera-api/
  .trama-loomref.json              pointer (committed by Trama, scoped commit)
  CLAUDE.md, .claude/skills/…      repo-mode materialization (never committed; excluded)
  .git/info/exclude                Trama's marked block
```

---

## 4. File formats

Every Trama file carries an integer `format`. A Trama binary declares the highest format it understands for each file type.

### 4.1 `loom.json`

```json
{
  "format": 2,
  "name": "cuentera",
  "repos": [
    { "name": "cuentera-api", "url": "https://github.com/x/cuentera-api", "branch": "main", "knowledge": "backend" },
    { "name": "cuentera-bot", "url": "https://github.com/x/cuentera-bot", "branch": "main", "knowledge": "main" }
  ],
  "skills": {
    "spring-review": { "source": "git", "url": "https://github.com/x/skills", "path": "spring-review", "ref": "v1.2.0", "commit": "9f1c2a…" },
    "local-helper":  { "source": "path", "path": "C:\\work\\local-helper" }
  }
}
```

- `repos[].knowledge` is a single safe segment naming a knowledge layer (`main` is the base). It must exist as `knowledge/<k>/knowledge.json`; otherwise the manifest is `E_KNOWLEDGE_UNKNOWN`. A 1.x manifest (format 1) accepts only `main` and is migrated to format 2 by `project :migrate`; an old binary refuses it with `E_FORMAT_NEWER`.
- No commit pinning [D-17]. No absolute paths [H-14].
- One loom per repo in v1 [D-43].
- Repo names and skill ids are single folder-safe segments: relative, no `.`/`..`, no separators, no Windows reserved names (`CON`, `PRN`, `AUX`, `NUL`, `COM1`–`COM9`, `LPT1`–`LPT9`, also with an extension), no trailing dot or space, and none of `< > " | ? *`. Skill paths and expose globs are relative and cannot escape their folder.
- `skills[id]`: `source` is `git` or `path`. `git` needs `url`, may have a relative `path` inside the repo and `ref` (branch, tag or SHA) plus the resolved `commit`; `path` stores the absolute source folder. The pool copy lives in `loom/skills/<id>/` and must contain `SKILL.md` with `name` and `description`; `id` is the frontmatter `name`.

### 4.2 `knowledge.json`

```json
{
  "format": 1,
  "skills": ["*"],
  "agents": ["claude", "opencode"],
  "expose": {
    "documents": ["hu/**", "models/**"],
    "tools": []
  }
}
```

- `skills`: `"*"` or a list of pool ids. The pool stores; the knowledge selects [D-31, D-42]. With layers, a destination gets the union of the selections; `"*"` in any layer selects the whole pool.
- `agents`: agents the project supports [D-55]. Only `main` declares them.
- `expose`: what a **repo-mode** agent sees beyond instructions and skills (globs relative to `documents/` and `tools/`) [D-57]. With layers, it is the union of both. Project-mode agents see everything.

### 4.3 Pointer `.trama-loomref.json`

```json
{ "format": 1, "loom": "https://github.com/x/cuentera-loom" }
```

Nothing else [D-19].

### 4.4 `.trama/state.json`

```json
{
  "format": 1,
  "createdWith": "1.0.0",
  "agents": {
    "claude":   { "mode": "project" },
    "opencode": { "mode": "repo", "repos": "all" }
  },
  "materialized": [
    { "target": "repos/cuentera-api/CLAUDE.md", "kind": "file", "strategy": "reference", "agent": "claude", "hash": "sha256:…" }
  ],
  "excludeBlocks": [ { "repo": "cuentera-api", "lines": ["/CLAUDE.md", "/.claude/"] } ],
  "mcpTrust": { "posgrados-railway": "sha256:…" },
  "mcpDisabled": ["jira"],
  "builtinsDisabled": ["cmd-trama-normalize"],
  "pendingRelocation": { "old": "https://host/old-loom.git", "new": "https://host/new-loom.git" }
}
```

`materialized` is the source of truth for undoing anything Trama created.
`mcpTrust` stores the personal approval hash of each local MCP server (type +
command + args) and `mcpDisabled` the personal opt-out; both are optional and
never go to the loom. `pendingRelocation` is optional and local: `loom :relocate`
writes it before changing the origin and removes it when every pointer is done,
so an interrupted run resumes with the same new URL. `builtinsDisabled` is the
personal opt-out of embedded commands.

### 4.5 URL normalization

`https://host/a/b`, `https://host/a/b.git` and `git@host:a/b.git` are the same repository. All comparisons use the normalized form [H-18]: `host/path` for every transport (no scheme), host lowercased, default ports 443 (https) and 22 (ssh) removed (other ports kept), final `.git` and trailing slashes removed, and the path keeps its case. Credentials, control characters, empty, `.` or `..` path segments, and an empty path are rejected.

### 4.6 Import ledger

`knowledge/main/context/imported/ledger.json` (`format: 1`) records what `knowledge :import` wrote:

```json
{
  "format": 1,
  "entries": [
    {
      "path": "knowledge/main/context/imported/api/AGENTS.md",
      "source": "api", "from": "repo", "kind": "imported",
      "sha256": "sha256:…", "imported_at": "2026-12-02T10:00:00Z",
      "trama": "1.2.1", "status": "pending"
    }
  ]
}
```

- `path` is loom-relative with `/`; `source` is what was passed to the import; `from` is `repo` or `path`.
- `kind` is `structural`, `imported`, `skill`, `mcp`, `documents` or `tools`.
- `status` is `pending` or `settled`. A missing file is an empty ledger; a newer `format` is `E_FORMAT_NEWER`.
- `knowledge :import` upserts one entry per written file (the last import of the same path replaces it) and `--dry-run` writes nothing.
- `knowledge :imports` lists pending entries (with `--all`, settled ones too) and whether the file is unchanged, changed or missing; `knowledge :settle "<path>"` (or `--all`) marks entries settled without deleting anything.
- The ledger is versioned content and travels with `loom :push`.

---

## 5. Command-line grammar

```
trama <subject> :<action> [--<modifier> "<value>"]… "<argument>"
```

- **Action marker `:`** [D-35]. Needed because shells strip quotes, so an action cannot otherwise be told apart from an argument [H-35]. Verified 10/10 in bash, zsh, pwsh, cmd and Git Bash (S1, 2026-11-29).
- **One action per command in v1.** The grammar already allows several (`trama repo :add "a" :add "b"`); when enabled: one subject per command, left-to-right execution, stop at the first failure and report what ran, each modifier binds to the preceding action [D-37].
- **Modifiers have fixed, documented defaults.** Omitted → default. The default may be written explicitly. An explicit empty value (`--from ""`, `--lang=`) is an error (`E_CLI_MISSING_VALUE`). Unknown modifiers or values are errors, never ignored (`E_CLI_UNKNOWN_FLAG`) [D-38].
- A modifier or `--lang` value given as a separate token cannot start with `--` or `:`; use `--mod=value` / `--lang=value` for those. A separate value that looks like a flag or an action is `E_CLI_MISSING_VALUE`.
- **Boolean modifiers** accept three forms: `--flag`, `--flag=true|false` and `--flag true|false`. After a bare boolean, the next token is consumed as its value only when it is exactly `true` or `false`; any other token is interpreted as before. A positional argument literally named `true` or `false` right after a bare boolean is taken as its value; pass it as `--flag -- true` or `--flag=true true`. Help shows `--flag [true|false]`.
- Unknown subject → `E_CLI_UNKNOWN_SUBJECT`; known subject without action → `E_CLI_MISSING_ACTION`; unknown action → `E_CLI_UNKNOWN_ACTION`. All usage errors exit with 2.
- Global flags (before the subject): `--help`, `--version`, `--lang <code>` / `--lang=<code>`, `--colorfull` (default), `--offcolor` and `--json`. `--colorfull` colors only when the stream is a terminal; `NO_COLOR` set to any non-empty value behaves as `--offcolor`, which always wins. Using `--colorfull` and `--offcolor` together is `E_CLI_FLAG_CONFLICT`. An unsupported language is ignored and the next source is used (§11). `--help` after a subject or action shows its help and is not an unknown modifier.
- `--json` writes one object to stdout and nothing to stderr (except panics), with schema 1: `{"schema":1,"ok":true,"command":"...","data":{...},"warnings":[{"code","params","message"}]}`; on failure `ok:false` and `error:{code,params,message}`. It implies `--offcolor`, no tables or spinner and non-interactive behavior (no terminal): `--missing ask` aborts with its code and `--clean ask` keeps files with a warning. Exit codes do not change. `--help --json` is `E_CLI_FLAG_CONFLICT`. `data` is a documented struct per command; `--version --json` returns `version`, `commit`, `date`, `go`, `os` and `arch`. Every list in `data` is `[]` when empty, never `null`, including nested lists; `mcp :list` `os` and `knowledge :import` `plan` are always present. `warnings` is always present (`[]` when there are no warnings), including on execution and usage errors; errors never include `data`. The `repos` field of an agent is still omitted when the agent covers every repository or runs in project mode, because `[]` would read as "none".
- **Help** [ADR0004]: `trama --help` lists subjects and global flags; `trama <subject> --help` lists one line per action plus a typical example; `trama <subject> :<action> --help` shows the long description, argument, every modifier with its explanation, allowed values and default, at least two examples and related commands. `trama help` lists the topics and `trama help :<topic>` (`:layers`, `:mcp`, `:completion`, `:modes`) shows a short guide that points to `docs/{en,es}/`. All text is in `en` and `es`.
- **Help aliases** [ADR0004]: besides `--help`, `-help`, `--h`, `--?`, `-h`, `-?`, `/h` and `/?` are accepted in the same positions (global, after the subject or after the action). Aliases exist only for help; help, messages and completion suggest only `--help` and never announce the aliases. Other flags never accept short or `/` forms.
- **Help must be last** [ADR0004]: any token after `--help` or an alias is `E_CLI_HELP_TRAILING` (exit 2) and the message shows the correct form with `{suggestion}` (`trama --help project` suggests `trama project --help`). The subject and action are validated before help: an unknown subject is `E_CLI_UNKNOWN_SUBJECT` and an unknown action `E_CLI_UNKNOWN_ACTION`. Unknown subject, action and help-flag typos (such as `--hlep`, `/help`, `-H`, `--ayuda`) suggest the closest valid name (Levenshtein distance ≤ 2, only when it is unique); a help-flag typo is `E_CLI_UNKNOWN_FLAG` with `--help` as `{suggestion}`. `--json` remains incompatible with help (`--json -h` is `E_CLI_FLAG_CONFLICT`; `-h --json` is `E_CLI_HELP_TRAILING`).
- Every command prints what it did and what is left for the user.
- Errors carry a stable code independent of language (e.g. `E_POINTER_FOREIGN`).

### 5.1 Error codes (M1)

| Code | Exit | Meaning |
|---|---|---|
| `E_CLI_UNKNOWN_SUBJECT` | 2 | Unknown subject (`{suggestion}` may point to the closest valid subject). |
| `E_CLI_UNKNOWN_ACTION` | 2 | Unknown action for a known subject (`{suggestion}` may point to the closest valid action). |
| `E_CLI_UNKNOWN_FLAG` | 2 | Unknown modifier or global flag (`{suggestion}` may point to `--help`). |
| `E_CLI_HELP_TRAILING` | 2 | A token follows `--help` or an alias; help must be the last token (`{suggestion}`). |
| `E_CLI_MISSING_ACTION` | 2 | Known subject without an action. |
| `E_CLI_MISSING_ARG` | 2 | Required argument missing or explicitly empty. |
| `E_CLI_MISSING_VALUE` | 2 | Modifier or `--lang` value missing or empty. |
| `E_CLI_ARG_POSITION` | 2 | Modifier after the argument. |
| `E_CLI_TOO_MANY_ARGS` | 2 | More than one argument, or an argument for a no-argument action. |
| `E_CLI_MULTIPLE_ACTIONS` | 2 | More than one action (v1 rejects them). |
| `E_CLI_DUPLICATE_FLAG` | 2 | Repeated modifier. |
| `E_CLI_INVALID_VALUE` | 2 | Enumerated modifier value not allowed (including an unknown `config :completion` shell). |
| `E_CLI_FLAG_CONFLICT` | 2 | `--colorfull` and `--offcolor` used together. |
| `E_CLI_NOT_IMPLEMENTED` | 1 | Command in the table, not implemented yet. |
| `E_URL_INVALID` | 1 | Malformed URL, credentials, control characters, empty/`.`/`..` segments or empty path. |
| `E_URL_SCHEME` | 1 | Scheme not allowed (`http`, `file` without policy, `ext`, other). |
| `E_FORMAT_INVALID` | 1 | Invalid JSON, missing/zero `format`, or an unsafe path. |
| `E_FORMAT_NEWER` | 1 | `format` newer than supported; nothing is touched. |
| `E_STORE_READ` | 1 | Read failure other than a missing file. |
| `E_STORE_WRITE` | 1 | Write failure. |
| `E_STORE_NOT_FOUND` | 1 | File not found. |
| `E_PROJECT_NOT_FOUND` | 1 | No `.trama/state.json` in the directory or any parent. |
| `E_MIGRATE_MISSING` | 1 | A migration step is missing. |
| `E_MIGRATE_BROKEN` | 1 | A migration did not advance `format` to N+1. |
| `E_MIGRATE_PENDING` | 1 | A writing command found files that need migration (`{files}`); nothing was written. Run `project :migrate`. |
| `E_MIGRATE_FAILED` | 1 | A migration write failed; the backup path is in `{backup}` and the files were restored. |
| `E_CONFIG_INVALID_LANG` | 2 | `config :lang` value is not `en` or `es`. |
| `E_CONFIG_NO_DIR` | 1 | The configuration directory cannot be determined. |
| `E_CONFIG_UNREADABLE` | 1 | Existing configuration is damaged; fix or delete it before writing. |
| `E_GIT_MISSING` | 1 | git is not installed. |
| `E_GIT_TOO_OLD` | 1 | git is older than the supported minimum (2.30), with `{found}` and `{min}`. |
| `E_GIT_TIMEOUT` | 1 | git exceeded the local (30 s) or network (10 min) limit. |
| `E_GIT_AUTH` | 1 | git authentication failed; configure a credential helper. |
| `E_GIT_FAILED` | 1 | any other git failure, with a summarized stderr. |
| `E_GIT_IDENTITY` | 1 | `user.name` or `user.email` is missing for the scoped commit. |
| `E_GIT_HOOK_FAILED` | 1 | a `pre-commit` or `commit-msg` hook rejected the scoped commit; the pointer stays written. |
| `E_GUARD_PATH` | 1 | a symlink or junction is in the way of a Trama write. |
| `E_REPO_BUSY` | 1 | the repo is merging, rebasing, cherry-picking, reverting, bisecting or detached. |
| `E_REPO_EXISTS` | 1 | the repository name or normalized URL is already in the manifest. |
| `E_REPO_NOT_FOUND` | 1 | no manifest entry has that name. |
| `E_REPO_MISSING_CLONES` | 1 | `agent :add`/`project :link` found manifest repos without a clone and the missing policy did not fetch them (`{repos}`); suggests `trama repo :fetch` or `--missing fetch`. |
| `E_REPO_FETCH_FAILED` | 1 | fetching the missing clones failed (`{repos}`, `{stderr}`); nothing was materialized. |
| `E_REPO_INVALID_NAME` | 2 | repository name is not a safe single segment. |
| `E_LOOM_NO_REMOTE` | 1 | the loom has no `origin`; a pointer cannot be written. |
| `E_LOOM_SECRET_SUSPECT` | 1 | `loom :push` found files that look like secrets (`.env`, `.env.*`, `*.pem`, `*.key`, `id_rsa*`, `id_ed25519*`, `*.pfx`, `credentials*.json`); nothing was committed. |
| `E_LOOM_FILE_TOO_LARGE` | 1 | `loom :push` found changed or new files larger than 100 MiB (`{files}`); nothing was committed. Remove them from the loom or use Git LFS on your own. |
| `E_LOOM_BEHIND` | 1 | `loom :push` found commits on the remote that are not local; run `loom :pull`. |
| `E_LOOM_DIRTY` | 1 | `loom :pull` found uncommitted changes in the loom; nothing was integrated. |
| `E_LOOM_DIVERGED` | 1 | `loom :pull` could not fast-forward; nothing was integrated. |
| `E_POINTER_FOREIGN` | 1 | the pointer belongs to another loom. |
| `E_POINTER_NOT_OURS` | 1 | the existing file is not a valid Trama pointer. |
| `E_POINTER_MISSING` | 1 | `project :join --from repo` found no pointer in the repository. |
| `E_PROJECT_DIR_NOT_EMPTY` | 1 | the destination exists and is not empty; nothing is touched. |
| `E_PROJECT_INVALID_NAME` | 2 | the project or loom name is not a safe single segment. |
| `E_PROJECT_INSIDE_REPO` | 1 | the destination would be inside a git working tree (`{repo}`); nothing is created. |
| `E_PROJECT_NESTED` | 1 | the destination would be inside another Trama project (`{project}`); nothing is created. |
| `E_AGENT_NOT_DECLARED` | 1 | the agent is not listed in `knowledge.json.agents`. |
| `E_AGENT_UNKNOWN` | 1 | there is no driver for that agent. |
| `E_AGENT_ACTIVE` | 1 | `agent :add` found the agent already active in `{mode}` (the current mode); one mode at a time. To change its mode or repositories run `agent :remove {agent}` and then `agent :add --mode <repo\|project> {agent}`; `agent :add` never changes mode by itself. |
| `E_AGENT_NOT_ACTIVE` | 1 | the agent is not active. |
| `E_SKILL_MISSING` | 1 | a skill selected by the knowledge is not in the pool, or `skill :remove` names an absent id. |
| `E_SKILL_INVALID` | 1 | the source has no valid `SKILL.md` (`name` and `description`), the id is not safe, or a path escapes the source (`{path}`). |
| `E_SKILL_EXISTS` | 1 | the pool already has that skill id (`{skill}`). |
| `E_SKILL_SOURCE` | 1 | the `--from path` source is not a readable folder (`{path}`). |
| `E_REPO_MISSING` | 1 | `knowledge :import --from repo` names a repo without a local clone (`{name}`); suggests `repo :fetch`. |
| `E_IMPORT_EXISTS` | 1 | the import destination already exists (`{path}`); remove or rename it before reimporting. |
| `E_IMPORT_SOURCE` | 1 | the import source is not an absolute readable folder outside the project (`{path}`). |
| `E_IMPORT_UNKNOWN` | 1 | `knowledge :settle` names a path that is not in the import ledger (`{path}`). |

### 5.2 Warnings (M1)

Warnings go to stderr, never undo work and never make a command fail by
themselves. Codes are stable and independent of language.

| Code | Meaning |
|---|---|
| `W_PUSH_SKIPPED` | the scoped commit exists but the push lock refused it: `no-upstream` (the branch has no upstream) or `foreign-commits` (there are unpushed commits not made by Trama). The command still succeeds. |
| `W_PUBLIC_REPO_PRIVATE_LOOM` | G-7 heuristic: with https URLs only, `git ls-remote` without a credential helper; the repo answered and the loom did not. Undeterminable → no warning. Never blocks. |
| `W_TARGET_TRACKED` | `agent :add`/`project :link`: the target path is git-tracked in the repo, so it was not materialized (`{repo}`, `{path}`). |
| `W_TARGET_EXISTS` | the target exists and is not a Trama materialization; it was left untouched (`{path}`). |
| `W_LOCAL_EDIT` | a copy or generated reference was edited locally; it is neither regenerated nor deleted (`{path}`). |
| `W_STRATEGY_FALLBACK` | the preferred strategy is unavailable and a fallback was used (`{path}`, `{from}`, `{to}`). |
| `W_SKILL_SCRIPTS` | `skill :add` copied files that look like scripts (`.sh`, `.ps1`, `.py`, `.js`, `.bat`, `.cmd` or executable); they are listed for review and never run (`{files}`). |
| `W_SKILL_LOCAL_SOURCE` | the skill came from `--from path`; other members cannot reproduce the source (`{skill}`). |
| `W_SKILL_LINK_SKIPPED` | a symbolic link in the skill was neither followed nor copied (`{path}`). |
| `W_CANONICAL_INVALID` | a canonical command or subagent has invalid frontmatter and was skipped; materialization continues (`{path}`). |
| `W_IMPORT_CONFLICT` | the destination exists with other content; the file was imported under `context/imported/` (`{path}`). |
| `W_IMPORT_LINK_SKIPPED` | a link in the import source was neither followed nor copied (`{path}`). |
| `W_IMPORT_TOO_LARGE` | a file over 100 MiB was skipped (`{path}`). |
| `W_IMPORT_SECRET_SKIPPED` | a possible secret was skipped (path only, never content). |
| `W_IMPORT_SKILL_INVALID` | a skill without valid `SKILL.md` was imported as context (`{path}`). |
| `W_IMPORT_LEGACY_ADAPTER` | a v0.0.0 legacy adapter file or the remaining keys of `adapters/opencode/opencode.json` were imported as context (`{path}`, and `{keys}` with only the key names for the OpenCode adapter). |
| `W_IMPORT_PERMISSIONS` | imported permissions were written to the layer adapter and are already active; review them. `{path}` is the project-relative destination `loom/knowledge/<layer>/adapters/opencode/opencode.json`. |
| `W_IMPORT_CLEANUP_SKIPPED` | cleanup was not confirmed (no terminal) and the files were kept. |
| `W_IMPORT_NOTHING` | the import found no candidates. |
| `W_KNOWLEDGE_SKILLS_ALL` | `main` selects every skill with `"*"`. Doctor reports it when other layers exist; assigning skills to another layer (`knowledge :import --into`, `skill :add --knowledge`, `skill :enable --knowledge`, `knowledge :assign`) warns once without blocking. The message ends with `trama skill :segregate --dry-run`. |
| `W_KNOWLEDGE_LAYER_SKILLS_ALL` | `skill :segregate` found a layer selecting `"*"` (`{knowledge}`); it contributes no explicit names and keeps receiving the whole pool. |
| `W_ADAPTER_KEY_IGNORED` | an adapter settings file carries a top-level key Trama does not read; it is ignored (`{agent}`, `{key}`). Only `permission`/`permissions` are accepted. |
| `W_ADAPTER_INVALID` | an adapter settings file exists but is not valid JSON; it is ignored (`{agent}`, `{path}`). |
| `W_IMPORT_JSONC_INVALID` | an `opencode.jsonc` could not be read as JSONC; it was not imported (`{path}`). |
| `W_RELOCATE_MISSING_CLONE` | `loom :relocate` skipped repositories without a clone (`{repos}`); run `repo :fetch` and repeat. |

### 5.3 Tab completion [ADR0004]

- Every action argument and modifier in `grammar.Commands` carries a value kind (`free`, `dir`, `path`, `url`, `repo`, `skill`, `knowledge`, `agent`, `mcp`, `builtin`, `lang`, `topic`); enumerated and boolean modifiers keep their allowed values. A test fails if an action or modifier lacks a coherent kind.
- Each `config :completion` script calls the hidden subcommand `trama __complete <words…>`, intercepted before `grammar.Parse` and absent from help and completion. It prints one `value<TAB>description` line per suggestion (translated to the active language) and a final directive line: `:files`, `:dirs` or `:none`. The directive only says whether the shell must delegate the current word to native path completion; `:none` means no delegation and never suppresses the suggestion lines above it. Scripts delegate `:files`/`:dirs` to the shell's native path completion.
- Each completion script has a behavior test that loads the embedded script into its shell and checks the suggestions against a temporary compiled binary, skipping the test if that shell is not installed: PowerShell via `TabExpansion2`, and bash, zsh and fish through their completion machinery.
- What is completed comes from `grammar.Commands` plus local project state only (`.trama/state.json`, `loom.json`, `knowledge.json`, canonical MCP files and embedded builtins): global flags before the subject, subjects, `:actions`, modifiers not yet written, enumerated values, help topics, project repos, skills, layers, agents, MCP servers, builtins and languages. After a bare boolean modifier, `true` and `false` are suggested in addition to the normal suggestions; a `true` or `false` following it is treated as the modifier value, not as a positional argument, and after `--flag=value` or a consumed value neither `true` nor `false` is suggested. Nothing is suggested for URLs or free text, after a positional argument, or after `--help` or an alias. Aliases of help are never suggested.
- `__complete` never writes, uses the network, runs git or MCP servers, or reads environment variable values. Outside a project or with damaged state it returns only the static grammar suggestions without messages; always exits 0. If reading the state is too slow it also falls back to static suggestions.

---

## 6. Commands

### 6.1 project

| Command | Behavior | Modifiers (default) |
|---|---|---|
| `project :new "<name>"` | Creates the project and an empty, structured loom (`git init`, base `.gitignore`, `knowledge/main`). Offline unless a remote is given. | `--loom-remote "<url>"` (none) |
| `project :join "<url>"` | Clones the loom, then every repo in the manifest, then materializes active agents (none yet for a new member). With `--from repo`, the URL is a code repo: clone it, read its pointer, continue. The destination is `<--dir>/<name from loom.json>`; the path is announced before cloning repos and returned in `--json`. | `--from loom\|repo` (**loom**) · `--dir "<parent>"` (current dir) [D-39] |
| `project :link` / `:unlink` | Materializes / removes all agent files according to state and manifest. `:link` always deletes and rebuilds generated file copies (commands, subagents and builtins), even when their hash matches or they were edited by hand; a git-tracked target is never overwritten. It also removes recorded materializations that are no longer in the loom (commands, subagents, skills, MCP files) when they are Trama's and were not edited locally; an edited one is kept with `W_LOCAL_EDIT`; copies and references outside generated file copies keep the local-edit rule. Offline. | `--missing ask\|fetch\|abort` (**ask**) on `:link` |
| `project :status` | Loom state, present/missing repos, broken or modified materializations. | - |
| `project :doctor` | Diagnostics: link capability, pointers vs manifest, driver/agent versions, embedded commands with their version and whether a loom file overrides them, unexpected files in repos, pending migrations and `materialization.stale` for generated copies whose hash differs from the regenerated content (suggests `project :link`). | - |
| `project :migrate` | Backs up, applies pending format migrations to state, manifest, knowledge and pointers, re-materializes and reminds to `loom :push`. `--dry-run` prints the plan without a backup or writes and does not use the network; if the remote check would be needed, the plan reports that it will run when applying. | `--dry-run` (off) |
| `project :builtins` | Lists the commands embedded in the binary with their version and whether this member disabled them or a loom file overrides them. `--disable "<name>"`/`--enable "<name>"` stores a personal opt-out in `state.json` and re-materializes. | `--disable`/`--enable` |

Neither `project :new` nor `project :join` creates a project whose destination is inside a git working tree (`E_PROJECT_INSIDE_REPO`, with the repo root) or inside another Trama project (`E_PROJECT_NESTED`, with that project root). Both checks run on the nearest existing parent before anything is created; there is no `--force` in v1.

### 6.2 loom

| Command | Behavior | Modifiers (default) |
|---|---|---|
| `loom :pull` | Refuses with `E_LOOM_DIRTY` if the loom has uncommitted changes. Fetches, reads `loom.json` and `knowledge/main/knowledge.json` from the remote with `git show` and refuses a newer format (`E_FORMAT_NEWER`) before touching anything. `git merge --ff-only`; a non-fast-forward is `E_LOOM_DIVERGED`. Re-materializes the active agents. Reports new manifest repos without cloning them (a notice, `data.new_repos` with `--json`) [H-25] and undoes the materializations of repos removed upstream (a notice, `data.removed_repos`), never deleting a clone. Already up to date → message, exit 0. | — |
| `loom :push` | Shows changed files before committing and pushing, refuses files that look like secrets or MCP definitions with literals (`E_LOOM_SECRET_SUSPECT`) and, before `git add -A`, checks the size with `os.Lstat` (links are not followed) of every changed or new file: one over 100 MiB aborts with `E_LOOM_FILE_TOO_LARGE` (`{files}`) without committing, suggesting removing it from the loom or using Git LFS on your own (deleted files do not count), commits quietly with the template message (or `--message`), fetches and stops with `E_LOOM_BEHIND` if the remote is ahead (asks for `:pull`), then pushes `HEAD:refs/heads/<branch>` explicitly without `--force` (with `-u` when there is no upstream). No changes and no pending commits → "up to date", exit 0. It does **not** demand pending migrations: it reports them as warnings (`W_MIGRATE_PENDING` in `--json`) and still commits and pushes, because that is what leaves the loom clean so `project :migrate` can run. A local file newer than supported is still `E_FORMAT_NEWER`. | `--message "<msg>"` (template) [D-34] |
| `loom :relocate "<url>"` | Validates the URL with the normal policy and changes the loom `origin`. It writes `pendingRelocation` (old and new URL) in `.trama/state.json` before touching the origin; an interrupted run resumes when invoked again with the same new URL and clears the mark when done. For every repo with a clone, rewrites (or creates, like `repo :add`) `.trama-loomref.json` through `guard` with a scoped commit `chore(trama): relocate loom pointer` + `Trama-Generated: true` and pushes under the lock. A pointer with the old URL is recognized; `E_POINTER_FOREIGN` is only for a pointer that is neither the old nor the new URL. `--from "<old-url>"` sets the old URL explicitly when the origin is already the new one (for example after `project :join`). Repos without a clone produce `W_RELOCATE_MISSING_CLONE`. Idempotent; it does not push the loom and reminds to run `loom :push`. | `--dry-run` (off) · `--from "<old-url>"` |

v1 commit template:
```
chore(loom): update via trama

Trama-Generated: true
```

### 6.3 repo

| Command | Behavior | Modifiers (default) |
|---|---|---|
| `repo :add "<url>"` | Clones into `repos/`, adds to manifest, writes the pointer with a scoped commit, pushes it if the push lock allows (§8.3), materializes agents whose `repos` is `all`. Warns if the repo is public and the loom private [G-7]. | `--name "<n>"` (from URL) |
| `repo :fetch` | Clones manifest repos missing from `repos/`. | — |
| `repo :remove "<name>"` | Removes materializations, removes the pointer (scoped commit), removes the manifest entry. Never deletes the clone. | — |
| `repo :list` | Repos and their state. | — |
| `repo :check` | Reads each repo's **remote** pointer with `git fetch` + `git show <remote>/<branch>:.trama-loomref.json`, without touching the working tree, and reports mismatches [D-40]. | — |
| `repo :relocate --name "<repo>" "<url>"` | Updates the repo URL in `loom.json` and the clone `origin`; it does not touch content. The new URL must differ and not be already in the manifest (`E_REPO_EXISTS`). Reminds to run `loom :push`. | `--name "<repo>"` (required) |

### 6.4 agent

| Command | Behavior | Modifiers (default) |
|---|---|---|
| `agent :add "<agent>"` | Activates an agent listed in `knowledge.json.agents` and materializes it. An agent has one mode at a time (`repo` or `project`); an already active agent is `E_AGENT_ACTIVE` with its current mode, and changing mode or repositories requires `agent :remove` and `agent :add` again. | `--mode repo\|project` (driver default, normally **repo**) · `--repos "<a,b>"\|all` (**all**, repo mode only) [D-56, H-50] · `--missing ask\|fetch\|abort` (**ask**) |
| `agent :remove "<agent>"` | Deactivates and removes its materializations. | — |
| `agent :list` | Supported, active, mode, repos. | — |

### 6.5 skill

| Command | Behavior | Modifiers (default) |
|---|---|---|
| `skill :add "<origin>"` | Copies the skill into the pool (validating `SKILL.md`), resolves the ref to a commit, records its origin in the manifest, adds it to an explicit selection, re-materializes and warns about scripts and local sources. | `--from git\|path` (**git**) [D-45] · `--path "<subfolder>"` (root) · `--ref "<branch\|tag\|sha>"` (remote default branch) |
| `skill :update "<id>"` | Brings the skill back from its recorded origin. A git branch or tag is resolved again; a sha is reported as pinned and nothing changes. `--ref` moves the ref. Shows the old and new commit, replaces the pool copy atomically, updates the manifest, warns about scripts like `:add` and re-materializes. A path source is copied again with `W_SKILL_LOCAL_SOURCE`. No change → "up to date", exit 0. Errors: `E_SKILL_MISSING`, `E_SKILL_SOURCE`, `E_SKILL_INVALID`. | `--ref "<branch\|tag\|sha>"` (recorded) |
| `skill :list` | Table of the pool: id, origin, ref/commit, whether the knowledge selects it and the agents where it is materialized. | — |
| `skill :remove "<id>"` | Undoes its materializations (only the recorded ones), deletes its pool copy, removes it from the manifest and from an explicit selection; `"*"` is kept. No confirmation: the loom is git. | — |
| `skill :enable "<id>"` / `skill :disable "<id>"` | Adds or removes a pool skill in the selection of a knowledge and re-materializes. | `--knowledge "<k>"` (**main**) |
| `skill :segregate` | Replaces `"*"` in `main` with the pool skills that no layer selects explicitly, in alphabetical order (it may become `[]`), and re-materializes like `skill :enable`. Prints the new `main` list and, per repository, the skills it stops receiving. An explicit `main` changes nothing and exits 0; a loom without extra layers changes nothing because there is nothing to segregate; a layer with `"*"` contributes no explicit names and warns `W_KNOWLEDGE_LAYER_SKILLS_ALL`. Requires format 2. `--json` returns `knowledge`, `skills`, `changed` and `removedByRepo` (arrays are always `[]`, never `null`). | `--dry-run` (off) |

### 6.6 knowledge

| Command | Behavior | Modifiers (default) |
|---|---|---|
| `knowledge :new "<k>"` | Creates `knowledge/<k>/` with a `knowledge.json` (`skills: []`, empty `expose`), the standard folders and their `.gitkeep`. `<k>` is a safe segment; `main` is `E_KNOWLEDGE_RESERVED`; an existing layer is `E_KNOWLEDGE_EXISTS`. | — |
| `knowledge :assign --to "<k>" "<repo>"` | Changes `repos[].knowledge` and re-materializes the agents. `--to main` removes the assignment. A missing layer is `E_KNOWLEDGE_UNKNOWN`. | `--to "<k>"` (required) |
| `knowledge :list` | Table of knowledge, assigned repositories, selected skills, commands and MCP servers. | — |
| `knowledge :remove "<k>"` | Only a layer without assigned repositories (`E_KNOWLEDGE_IN_USE`). Lists its files and asks for confirmation; `main` is `E_KNOWLEDGE_RESERVED`. | — |
| `knowledge :import "<source>"` | Discovers, plans and applies an import (see §10). `--dry-run` prints the plan without writing. | `--from repo\|path` (**repo**) · `--as knowledge\|documents\|tools` (**knowledge**, path only) · `--clean ask\|yes\|no` (**ask**, repo only) · `--into "<k>"` (**main**) · `--dry-run` (off) |
| `knowledge :imports` | Lists the pending ledger entries (path, kind, source, date, status and whether the file is unchanged, changed or missing). `--all` includes settled entries. | `--all` (off) |
| `knowledge :settle "<path>"` | Marks one ledger entry settled; a missing file can be settled too. It never deletes anything. | `--all` (marks every pending entry) |

`skill :add "<origin>"` and `skill :enable/:disable` accept `--knowledge "<k>"` (**main**). `knowledge :assign --to`, `skill :add --knowledge`, `skill :enable --knowledge` and `knowledge :import --into` (when it imports skills) emit `W_KNOWLEDGE_SKILLS_ALL` once per command if `main` has `"*"` and the destination is a layer other than `main`; the warning does not block or change the exit code.

### 6.7 config (global; works outside a project)

| Command | Behavior |
|---|---|
| `config :lang "<code>"` | Shows or sets the interface language. |
| `config :completion "<shell>"` | Prints the tab-completion registration script for `powershell` (5.1 and 7), `bash`, `zsh` or `fish` on stdout. The script is embedded text; the `trama` binary never edits profiles or runs a shell. An unknown shell is `E_CLI_INVALID_VALUE`. `--json` returns `shell` and `script`. |

**Installer activation of tab completion (v1.6.0, ADR0004 [V2]).** Only the installers `install.ps1` and `install.sh` may edit a shell profile, and only with consent; they never execute the downloaded binary. Order: validate parameters → ask → evaluate the environment → download and verify → install → write the profile. If an evaluation finds a blocking condition, nothing is installed or changed: no binary, no `PATH`, no profile. A blocked message always has four parts in order: what prevents it; that nothing was installed or changed; the exact command and its effect if one exists; and how to continue (repeat the installer, or install without completion by answering no or with `TRAMA_COMPLETION=no`).

- **Question:** `Enable tab completion for <shell>? It adds a marked block to <file>. [y/N]`. Enter keeps the current state: if the block already exists the default is `[Y/n]`. An explicit no removes Trama's block if it exists and continues installing; non-interactive `ask` changes nothing. On Windows with both engines installed the installer asks **once**, for the current console, names every profile file to be touched in the question, and applies the answer to the other engine if its environment allows it (otherwise it only warns). If querying an engine or its profile path fails, the installer stops only when completion was accepted (`yes` or interactive yes); in any other mode it warns and continues installing.
- **Non-interactive:** `TRAMA_COMPLETION=yes|no|ask` (default `ask`; any other value is an error). Without a terminal or with `CI` defined, `ask` neither asks nor touches the profile and prints how to enable completion; `yes` applies the same checks and stops on a blocking condition; `no` means answering no.
- **Marked block:** between `# >>> trama completion >>>` and `# <<< trama completion <<<`, ASCII only. It calls the binary by its quoted absolute path, only if it exists, and gets the script from Trama at every shell start; it never copies the script. Reinstalling replaces the block and never duplicates it. If only one of the two markers is present, the file is not modified and a warning is printed.
- **Manual configuration:** if the profile already has an active line containing `trama config :completion`, no block is added and a warning is printed. If the full script was pasted (`Register-ArgumentCompleter -Native -CommandName trama` or `_trama_complete`), a warning says it may be outdated. What the installer did not write is never removed; on a no, the message says which line to remove.
- **Safe write:** the rest of the file is preserved byte for byte, including encoding (UTF-8 with or without BOM, UTF-16), line endings and permissions. A symlink is written through, never replaced. A profile that only contains the block becomes an existing empty file (never deleted); an existing 0-byte profile is handled in all encodings. On Linux, if the previous copy cannot be made, nothing is written. If the write fails, the temporary backup is kept and its path is shown; the message only claims the profile was restored when restoration succeeded, and if restoration also fails it says so and keeps the backup. If the final profile write fails despite the checks, the binary stays installed and the manual command is reported.
- **Uninstall:** removes only the block (or fish's own file) and leaves the rest of the profile and its folder.
- **Block message layout:** the four parts are separate lines (reason; nothing installed or changed; command and effect or no command; how to continue), and the exact command is alone on its own line so it can be copied.
- **Version gating:** with `TRAMA_VERSION` older than 1.5.0 completion is not offered; 1.5.0 and 1.5.1 print a warning that Tab has known bugs; `latest` assumes the current release.

### 6.8 help (global)

| Command | Behavior |
|---|---|
| `help` | Lists the help topics. |
| `help :layers` / `:mcp` / `:completion` / `:modes` | Shows a short in-console guide and points to `docs/{en,es}/`. |

### 6.9 M1-B decisions (closed)

- **`project :new`:** destination `<cwd>/<name>`; `<name>` must be a safe segment. The nearest existing parent must be outside any git working tree (`E_PROJECT_INSIDE_REPO`) and outside any Trama project (`E_PROJECT_NESTED`); the check runs before anything is created. An existing non-empty folder is `E_PROJECT_DIR_NOT_EMPTY` and nothing is touched; there is no `--force`. The project root is **not** a git repository: only `loom/` is initialized (`git init -b main`), with no commit. `--loom-remote` validates the URL and configures `origin`; it does not push. Empty folders of the loom carry a `.gitkeep` so git keeps them.
- **`project :join`:** destination `<--dir>/<loom.json.name>`, with the same non-empty rule and the same parent check (`E_PROJECT_INSIDE_REPO`/`E_PROJECT_NESTED`) before cloning anything. The whole project is built in a temporary sibling folder inside `--dir` and moved into place at the end, so a fatal failure leaves nothing half-created. The manifest and `knowledge/main/knowledge.json` are validated before the move (a newer format stops with `E_FORMAT_NEWER`). With `--from repo`, the repository is cloned in a temporary folder only to read its pointer (`E_POINTER_MISSING` if absent) and then its loom is followed; the repository is cloned again with the manifest.
- **Repo names:** `--name`, or the last segment of the normalized URL; must be a safe segment. A duplicate by name or normalized URL is `E_REPO_EXISTS`.
- **Branch:** `repo :add` stores the clone's default branch (`git symbolic-ref --short HEAD`) in the manifest.
- **Existing clone:** `repo :add` adopts `repos/<name>` when it is a clone of the same normalized URL, instead of cloning again. This also makes a half-finished add retryable.
- **Manifest changes:** `repo :add` and `repo :remove` write `loom.json` atomically but do not commit or push it in M1-B (that is `loom :push`, M3); the command reminds the user.
- **`repo :remove`:** removes the pointer (scoped commit, push under the lock) and the manifest entry; it never deletes the clone and says so. If the clone is missing, it only edits the manifest.
- **`repo :fetch`:** clones only the manifest repositories whose folder is missing. A failing clone is reported per repo, the others continue, and the command exits with 1.
- **Network credentials:** `clone`, `fetch` and `push` inherit the terminal when stdin is a terminal; otherwise `GIT_TERMINAL_PROMPT=0`. Trama never reads, asks for or stores credentials; authentication failures are `E_GIT_AUTH`.
- **Public repo / private loom [G-7]:** heuristic without credentials, only for https URLs; it warns `W_PUBLIC_REPO_PRIVATE_LOOM` when the repo answers and the loom does not. It never blocks.
- **No interactive confirmations in M1-B:** warnings go to stderr.

---

## 7. Agents

### 7.1 Modes [D-51]

| Mode | Agent opened at | Sees | Typical use |
|---|---|---|---|
| **repo** (default) | `repos/<repo>/` | That repo + instructions + skills + `expose` selection of `main` and the repo's layer | Coding (e.g. OpenCode) |
| **project** | project root (not a git repo, nothing gets polluted) | Everything, plus `.trama/knowledge-index.md` when other layers exist | Planning and architecture (e.g. Claude) |

**Knowledge layers.** `main` is the base that always applies; `repos[].knowledge` adds one layer on top for that repo (K-01, K-02). In repo mode the order is `main` and then the layer:

- **Instructions:** `main/AGENTS.md`, `main/adapters/<a>/*.md` (except `README.md`, any case), `<k>/AGENTS.md`, `<k>/adapters/<a>/*.md` (except `README.md`, any case) and the union of `expose`.
- **Commands, subagents and MCP:** the union; when a name exists in both, the layer wins and `project :doctor` reports `knowledge.shadowed` (a note, never a warning).
- **Skills and `expose`:** the union of both selections. `"*"` in `main` still means the whole pool, so real segregation needs an explicit list in `main`; doctor warns `W_KNOWLEDGE_SKILLS_ALL` when other layers exist, and the same warning (with the `trama skill :segregate --dry-run` remedy) is emitted once when assigning skills to another layer while `main` has `"*"`. `skill :segregate` replaces `"*"` in `main` with the pool skills no layer selects explicitly (alphabetical, possibly `[]`), re-materializes and reports what each repository stops receiving; layers with `"*"` warn `W_KNOWLEDGE_LAYER_SKILLS_ALL` and keep the whole pool.
- **Adapter permissions** (`opencode.json`, `settings.json`): merged by key, the layer wins.
- **Project mode (K-03):** only `main` is loaded, plus `.trama/knowledge-index.md` (one row per layer: name, assigned repos, path and counts) when there is more than one layer. The index is local, never in the loom or a repo, is recorded in `state.materialized` and is regenerated by `project :link`, `loom :pull` and the `knowledge` commands.

**Segregation is not access control.** It decides what an agent loads and what Trama materializes; it is not a security boundary. A repo-mode agent can still read any file of the loom by relative path, and `tools/` is data.

### 7.2 Drivers

A driver declares, for one agent: target paths per mode, preferred strategy per piece, translations (§7.5), and how to detect the installed agent version (fixed executable + arguments, timeout, no shell). `project :doctor` reports `ok`, `newer` (than tested), `older` (than supported) or `unknown`.

### 7.3 Materialization strategies [D-47]

| Strategy | What it does | Requires |
|---|---|---|
| `reference` | A generated file that points to the loom (e.g. `CLAUDE.md` with `@` imports; `opencode.json` with `instructions` / `skills`). | Agent supports imports or configurable paths |
| `link` | Symlink per file/skill; junction for directories on Windows (junctions need neither administrator nor Developer Mode; file symlinks do). Removal deletes the link, never its target. | Agent follows links; symlink permission for files on Windows |
| `copy` | Real copy, regenerated on `:link` and `loom :pull`; a hash detects local edits on skills and references (warn, never overwrite). Generated file copies (commands, subagents, builtins) are rebuilt unconditionally on `:link` and `agent :add`. | Nothing |

Fallback: preferred → next → `copy` (always works). Every fallback is reported.

### 7.4 v1 drivers

| Agent | Instructions | Skills | Commands / subagents |
|---|---|---|---|
| **Claude Code** | `reference`: `CLAUDE.md` importing `AGENTS.md` + `adapters/claude/` content (all `.md` except `README.md` in any case; spaces escaped with `\`; Claude Code asks once to approve external imports) | `link` (junction on Windows, relative symlink on Linux) into `.claude/skills/`, with `copy` fallback (ADR0002 amendment 2026-11-30) | translated into `.claude/commands/`, `.claude/agents/` |
| **OpenCode** | `reference` via `opencode.json` `instructions` (all `.md` in `adapters/opencode/` except `README.md` in any case); `copy` of `AGENTS.md` if the repo already has its own `opencode.json` | `link` (fallback `copy`) into `.opencode/skills/` | translated into `.opencode/commands/`, `.opencode/agents/` (`mode: subagent`) |

Verified on Windows (S2/S3, 2026-11-29; Claude Code 2.1.268, OpenCode v2.4.1): both agents discover and load skills through directory junctions; Claude Code resolves `@` imports with relative paths that leave the repo, including escaped spaces; OpenCode loads `instructions` that point outside the repo. P-31 (2026-11-30; Claude desktop 6.28899.6, Windows 26H2 26300.9974) confirmed that the app also loads and invokes a skill through a junction when the session does **not** use Worktree, so `link` is now the default for Claude Code skills, with `copy` fallback (ADR0002 amendment). Worktree sessions are a separate limitation (H-51, §16).

If a repo already commits `CLAUDE.md`, `AGENTS.md` or `opencode.json`, Trama does not touch it and warns; that agent does not get the knowledge in that repo [D-50].

Known duplication: OpenCode also reads `.claude/skills`; with both drivers active it may see a skill twice (one wins by name) [H-47]. Observed in S2a: OpenCode listed both the junction and the control copy.

### 7.5 Canonical formats and overrides [H-48]

- **Skills**: Agent Skills standard; no translation. `skill :add` validates `SKILL.md`, copies only regular files (never links), records a git `commit` when applicable and warns about scripts.
- **Commands and subagents**: canonical Markdown with frontmatter `description` (required) and `name` (optional; defaults to the file name without `.md`, which must be a safe segment); body = prompt. The frontmatter subset is scalars plus the maps `claude:` and `opencode:`, whose keys are copied only to that agent; one nested block inside an agent map is allowed for structures such as `permission`. Each driver translates to its agent's format (Claude Markdown, OpenCode Markdown with `mode: subagent`; future: Codex TOML, Gemini TOML). A `README.md` (any case) inside `commands/`, `agents/` or their adapter overrides is ignored silently. Invalid canonical files are skipped with `W_CANONICAL_INVALID`.
- **Override**: a file with the same name in `adapters/<agent>/commands/` or `adapters/<agent>/agents/` replaces the translation for that agent, verbatim.
- **Adapter permissions**: `knowledge/main/adapters/opencode/opencode.json` may carry only `permission`, merged into the generated `opencode.json`; `knowledge/main/adapters/claude/settings.json` may carry only `permissions`, materialized as `.claude/settings.json` (repo or project mode). Any other top-level key is ignored with `W_ADAPTER_KEY_IGNORED`; `.claude/settings.local.json` is never touched. These files can never change commands, MCP servers, plugins, hooks, the environment or secrets; an adapter file that exists but is not valid JSON is ignored with `W_ADAPTER_INVALID` and never merged.
- **Loom path marker**: a command, subagent or builtin file may contain `{{loom-absolute-path}}` in its body, frontmatter or an adapter override. At materialization Trama replaces every occurrence with the absolute path of the local `loom/` checkout using `/` separators (also on Windows: forward slashes work in its shells and match git paths, and the loom content stays portable across machines). Repo mode and project mode receive the same absolute path. A file without the marker is materialized exactly as before. Canonical command/subagent bodies may also use `{{ask-tool}}`, which `Document.Render` replaces with the driver's question tool: `AskUserQuestion` for Claude Code and `question` for OpenCode.
- **Builtins**: `cmd-trama-normalize` (normalize imported knowledge) and `cmd-create-new-adr` (draft an ADR) are embedded in the binary (`internal/builtin/commands/*.md`), canonical, with `source: builtin` and the version in the frontmatter (1.4.0). They are materialized like a loom command, carry the marker in their routes, are recorded with the agent and are rebuilt like any generated copy; a loom file with the same name wins and is reported by `project :doctor` as `builtin.overridden`. `project :builtins --disable` is a personal opt-out in `state.json` that is never pushed. `cmd-create-new-adr` writes under `knowledge/main/context/decisions/` (decisions belong to the whole project), first looks for the loom's ADR standard (`templates/ADR.md`, `context/decisions/README.md`, `context/conventions.md`), asks with the agent's question tool when no standard exists (format: Nygard classic, MADR, Y-statement or other; numbering; index location) and writes the standard to the loom before continuing, asks missing context/options the same way, drafts the next free `ADR####` or an amendment, shows it, asks approval with the question tool and only then writes the file and updates the index. It never invents a standard.
- **Materialization**: translated files use `copy`, are recorded in state with their hash and follow the M2 rules (never overwrite a tracked or unmanaged target, exclude the paths). Generated file copies (commands, subagents and builtins) are always rebuilt by `project :link`, `agent :add`, `knowledge :assign/:new/:remove`, `knowledge :import`, `project :migrate` and `loom :pull`, even when the hash matches or the user edited them by hand; tracked targets are still never overwritten. Copied skills and references keep the local-edit rule.
- **Role**: each agent's role instructions live in `adapters/<agent>/` and are layered after the common `AGENTS.md` [D-58]. Every `.md` file there is loaded except `README.md` in any letter case, which is documentation; `README.md` files in `commands/` and `agents/` are likewise ignored. A `README.md` selected from `documents/` through `expose` is still loaded because it was requested explicitly.

### 7.6 M2 materialization decisions (closed)

- **Link capability** is probed once per invocation by creating and removing a test link inside `.trama/`. Windows directories are **junctions** created with `FSCTL_SET_REPARSE_POINT` through `syscall`, without `mklink`, `cmd` or a shell. Individual files are not linked on Windows (they would need a privilege): `copy` is used. Linux uses relative symlinks. Removing a link never touches its target.
- **Strategy chain**: preferred → next → `copy`; every fallback is reported (`W_STRATEGY_FALLBACK`). Claude skills use `copy` (ADR0002 until P-31); OpenCode skills use `link` with `copy` fallback. Instructions are always `reference`.
- **Generated references**: Claude's `CLAUDE.md` has a one-line generated header, `@` imports relative to the file for `knowledge/main/AGENTS.md`, `adapters/claude/*.md` (excluding `README.md` in any case) in alphabetical order and the selected markdown documents/tools, with spaces escaped as `\ `; non-markdown exposed files are listed under “Exposed files”. OpenCode's `opencode.json` contains only `instructions` with relative paths (same `README.md` exclusion in `adapters/opencode/`). A repository's own `opencode.json` is never merged.
- **Skills**: selected by `knowledge.json.skills` (`["*"]` is the whole pool); a selected id without a `SKILL.md` is `E_SKILL_MISSING`.
- **Never overwrite**: a target that is git-tracked (`git ls-files --error-unmatch`) or exists without a `state.materialized` entry is skipped (`W_TARGET_TRACKED`/`W_TARGET_EXISTS`) and reported by `project :doctor`. For skills and references, a copy whose current hash differs from the recorded one is a local edit: it is not regenerated and `:unlink` leaves it (`W_LOCAL_EDIT`). Generated file copies (commands, subagents, builtins) are the exception: `project :link` and the other rematerializing commands delete and rebuild them even if their hash changed or they were edited by hand, so a substituted loom path is never stale; a non-regular target is kept with `W_LOCAL_EDIT`. `project :doctor` reports `materialization.stale` when the hash of a recorded generated copy differs from the regenerated one.
- **State**: every materialization is recorded in `.trama/state.json` (`target` project-relative, `kind`, `strategy`, `agent`, `hash`). A parent folder created by Trama is recorded with `kind: "dir"` and `strategy: "mkdir"`, so only those folders are pruned when empty. `state.materialized` is the source of truth for undoing; `project :unlink` removes the entries and files but keeps `state.agents`, while `agent :remove` also drops the agent.
- **Exclusion block**: in `git rev-parse --git-path info/exclude`, between `# >>> trama (managed, do not edit)` and `# <<< trama`, with the root-level paths materialized in that repo (`/CLAUDE.md`, `/.claude/`). The block is rewritten atomically, the rest of the file is preserved, and it is removed when the repo has no materializations. `state.excludeBlocks` mirrors it.
- **Modes**: a repo-mode agent materializes in `repos/<repo>/` for `--repos` (`all` = every manifest repo) and is excluded with the block; a project-mode agent materializes at the project root, which is not a git repository (no exclude block, no pointer). `--repos` in project mode is `E_CLI_INVALID_VALUE`.
- **`agent :add`**: the agent must be declared in `knowledge.json.agents` and have a driver; already active is `E_AGENT_ACTIVE` with the current `mode` parameter and the remove/re-add remedy; `agent :add` does not change mode by itself. Claude's activation reminds that the agent may ask once to approve external imports.
- **Missing clones:** `agent :add` and `project :link` accept `--missing ask|fetch|abort` (**ask**). Before writing anything they list the manifest repos whose clone is missing. `ask` prompts once on stderr (`Clone missing repositories now? [y/N]`; only `y`/`yes`/`s`/`si` mean yes) when stdin is a terminal; without a terminal it behaves as abort. `fetch` clones them with `repo :fetch` semantics and continues; `abort` stops. Without fetching, the command exits with `E_REPO_MISSING_CLONES` and suggests `trama repo :fetch` or `--missing fetch`. If any clone fails while fetching, the command stops with `E_REPO_FETCH_FAILED` and nothing is materialized in any repo.
- **`project :link`** is idempotent and regenerates copies/references whose source changed but that were not edited, except generated file copies (commands, subagents, builtins), which it always rebuilds; **`:unlink`** restores the working tree (only empty folders that Trama created and recorded in `state.materialized` are removed; a pre-existing empty folder is kept); **`:status`** reports the loom branch and local changes, missing repos and, per agent, entries that are ok, missing, edited or broken links. **`:doctor`** reports link capability, pointer/manifest mismatches, agent versions (`ok`/`newer`/`older`/`unknown`, 10 s probe, no shell), unexpected agent files, current `W_TARGET_TRACKED` cases, pending migrations, `materialization.stale` copies and the H-47 duplicate note. Findings do not fail the command.
- **P-31** (junctions with the Claude desktop app) is a manual spike; its guide lives in `documents/spikes/M2-P31.md` and its result is pending. Until then Claude skills use `copy`.

---

## 8. Code-repository protection [D-33]

### 8.1 Allowed writes

| What | When |
|---|---|
| Pointer `.trama-loomref.json`, with a commit that includes **only** that file | `repo :add`, `repo :remove`, `project :migrate` |
| Materialized agent files at driver-declared paths, **only if no real file exists there**, always recorded in state and excluded | `project :link`, `agent :add/:remove` |
| Trama's marked block in `.git/info/exclude` (path from `git rev-parse --git-path info/exclude`) | with materializations |
| Removal of agent leftovers after `knowledge :import`, with confirmation (§10) | `knowledge :import` |

### 8.2 Allowed git operations

| Kind | Commands |
|---|---|
| Read | `rev-parse`, `remote get-url`, `symbolic-ref`, `config --get`, `cat-file`, `ls-files`, `status`, `show`, `log` |
| Network without touching code | `clone` (on add, join and fetch), `fetch`, `ls-remote` (G-7) |
| Scoped write | `git add -- <trama path>` + `git commit --only -- <trama paths>` |
| Remote URL | `git remote set-url origin <url>` for the loom and a clone, only in `loom :relocate`/`repo :relocate`; it changes no content |
| Import cleanup | `git rm --quiet -- <confirmed paths>` + `git commit --only -m "chore(trama): remove agent files imported into the loom" -m "Trama-Generated: true" -- <confirmed paths>` |
| Import cleanup rollback | `git restore --source=HEAD --staged --worktree -- <paths deleted by a failed Trama cleanup>`, only to revert Trama's own failed cleanup |
| Scoped push | `git push -- <remote> HEAD:<merge>` to the configured upstream, only under the lock (§8.3) |
| **Always forbidden** | `pull`, `checkout`, `reset`, `clean`, `stash`, `merge`, `rebase`, `add`/`commit` of any other path, `--force`, bare `git push` |

### 8.3 Safeguards

1. **Central allow-list:** all writes inside a repo go through one module that rejects any path not on the list.
2. **Never overwrite a real file:** if a target exists and is not a Trama materialization, abort and warn.
3. **Pointer ownership:** a pointer is rewritten only if it is a Trama pointer (has `format`). If it points to **another** loom → `E_POINTER_FOREIGN`; if the file is not a Trama pointer → `E_POINTER_NOT_OURS`; if it already points to this loom → nothing is committed. A pointer that was never committed is unstaged (`git rm --cached`) and deleted without a commit.
4. **Scoped commits** are refused during merge, rebase, cherry-pick, revert, bisect or detached HEAD (`E_REPO_BUSY`). Never `--no-verify`: staged user changes are neither included nor altered (`--only`), and the commit includes exactly the pointer. A commit failure is `E_GIT_HOOK_FAILED` only when the **effective** hooks directory (`git rev-parse --git-path hooks`, which respects `core.hooksPath`) has an executable `pre-commit` or `commit-msg`; otherwise it is `E_GIT_FAILED`. Both carry the summarized stderr, and the pointer stays written and uncommitted after a hook failure.
5. **Push lock [D-53, H-43]:** push only the current branch to its configured upstream (`git push -- <remote> HEAD:<merge>`), only if the branch has an upstream and **every** unpushed commit carries `Trama-Generated: true`. Otherwise skip and warn (`W_PUSH_SKIPPED` with `no-upstream` or `foreign-commits`); the command still succeeds. Never `--force`, and never a bare `git push` (it would obey `push.default` and could publish other branches).
6. **Integrity test:** in automated tests, a hash of each repo tree (minus the allow-list and `.git`) must be identical before and after every command. `guard.TreeHash(repo)` implements it.
7. `project :doctor` reports any unexpected file Trama does not recognize as its own.
8. **Agent files:** materialization never overwrites a tracked or unmanaged target (`W_TARGET_TRACKED`/`W_TARGET_EXISTS`). Generated file copies (commands, subagents, builtins) are rebuilt unconditionally by `project :link` and `agent :add`, even when edited; other copies and references edited locally are never regenerated or deleted (`W_LOCAL_EDIT`). Removal only touches entries recorded in `state.materialized` and never follows a link.

### 8.4 Test remotes

No automated test uses the network. Integration tests use bare repositories in
temporary folders through `file://` URLs, enabled only by an injected
`urlnorm.Policy{AllowFile: true}`; the `trama` binary accepts only https and ssh.
Test git identity is injected through a temporary `HOME`, never the machine's
global configuration.

---

## 9. Versioning and migrations [D-15, D-44]

- Each file type has its own `format` integer and its own registry of numbered migrations (`0001-description`), ordered and idempotent; they are the only place version-specific code lives. In 1.3 the manifest registry has `0001` (1→2: only the format number and a default `"knowledge": "main"`), the MCP registry has `0001` (1→2: removes `repos`, which is `E_MIGRATION_MCP_REPOS` when it names concrete repositories) and the other types stay at format 1; the full machinery is also exercised with an injected test registry.
- The tool version follows ADR0003: `vN.x.x` for structural changes, `vx.N.x` for focused structural changes and `vx.x.N` for fixes. The `format` integers are independent of the tool version and every format change ships its migration.
- A migration goes from N to N+1 and must leave `format` exactly at N+1. A gap is `E_MIGRATE_MISSING`; a step that does not advance the format is `E_MIGRATE_BROKEN`.
- **Detection:** `project :status`, `:doctor`, `repo :list`, `agent :list` and `repo :check` report pending files and keep working. Writing commands (`repo :*`, `agent :*`, `project :link/:unlink`, `knowledge :*`, `skill :*`) refuse with `E_MIGRATE_PENDING` and list the files. `loom :pull` is exempt because it is the path that receives a migrated loom; it still validates the remote formats before touching the tree. `loom :push` is also exempt: it reports pending migrations as warnings (`W_MIGRATE_PENDING` in `--json`) and still commits and pushes, because it is the command that leaves the loom clean so `project :migrate` can run; `project :migrate` itself keeps requiring a clean loom (`E_LOOM_DIRTY`).
- **Newer format than supported** (e.g. an old Trama pulling a migrated loom): stop without touching anything and explain how to update Trama (`E_FORMAT_NEWER`). `project :status` and `:doctor` also fail for a newer project file; a newer global config is ignored like any unreadable config.
- **`project :migrate` [P-28]:** require a clean loom (`E_LOOM_DIRTY`), fetch its origin and refuse if the remote has commits that are not local (`E_LOOM_BEHIND`): pull first, because another member may already have migrated. Two members therefore never migrate over different bases, and migrations are deterministic, so the same base yields the same content.
- **Backup:** before writing, `.trama/backup/<AAAAMMDD-HHMMSS>/` holds `state.json`, `loom.json`, the `knowledge.json` of `main`, the `knowledge.json` of every layer, every `knowledge/<k>/mcp/*.json`, `pointers/<repo>.json` and a `manifest.json` describing the sources. The five most recent own backups are kept; an older folder is deleted only when its name matches the stamp and it carries a readable Trama backup manifest. Foreign folders are never touched.
- **Order and atomicity:** migrate every file in memory first; any error (`E_MIGRATE_MISSING`, `E_MIGRATE_BROKEN`, invalid output) leaves everything untouched. Write state, manifest and knowledge atomically; write pointers through `internal/guard` with a scoped commit `chore(trama): migrate loom pointer` + `Trama-Generated: true`, pushing under the lock (§8.3). If a write or commit fails, restore the backup and report `E_MIGRATE_FAILED` with the backup path.
- **Afterwards:** re-materialize the active agents (same rules as `project :link`, never cloning) and remind the user to publish the migrated loom with `loom :push`. `--dry-run` prints the plan (file, N→M) with no backup and no writes.
- **Config:** migrated in memory when loaded and written migrated only when a command saves it (`config :lang`), which first writes `config.json.bak`. It never blocks a command.
- Content changes inside the loom are merged by git; Trama migrates **formats**, not content [H-11].

---

## 10. Import [D-52]

`trama knowledge :import [--from repo|path] [--as knowledge|documents|tools] [--clean ask|yes|no] [--into "<k>"] [--dry-run] "<source>"`

With `--into`, a knowledge import lands in `knowledge/<k>/` (default `main`); `--as documents|tools` only accepts `main`. The import ledger always lives in `main` and records the full path (§4.6).

The operation is **discover → plan → apply**. Discovery and planning never write; they produce one entry per file with an action `copy`, `skill`, `skip-identical`, `conflict` or `excluded`. `--dry-run` prints that table and exits 0. Import requires a project without pending migrations (`E_MIGRATE_PENDING`).

**Safe copy (both sources):** only regular files, never links or junctions (`W_IMPORT_LINK_SKIPPED`); paths cannot escape the source; files over 100 MiB are skipped (`W_IMPORT_TOO_LARGE`, the same `MaxFileSize` limit used by `loom :push`); candidates for secrets are never copied (`.env*`, `*.pem`, `*.key`, `*.p12`, `*.pfx`, `id_rsa*`, `credentials*`, `secrets*`, `settings.local.json`, `CLAUDE.local.md`, `*.local.*`; `W_IMPORT_SECRET_SKIPPED`, path only). Nothing imported is ever executed. Writes are atomic and the manifest is written atomically.

**Never overwrite:** an existing destination with the same hash is `skip-identical`; a different one is a `conflict` and goes to `knowledge/main/context/imported/<source>/<original path>` with `W_IMPORT_CONFLICT`. If `imported/<source>/` already exists, the import stops with `E_IMPORT_EXISTS` before writing (a reimport never mixes).

**`--from repo`:** `<source>` is a manifest repo name with a local clone (`E_REPO_MISSING` otherwise, suggesting `repo :fetch`). Candidates are `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `opencode.json`, `opencode.jsonc`, `.claude/`, `.opencode/`, `.agents/`, `.cursor/rules/`, `.cursorrules`, `.windsurfrules`, `.clinerules` (file or folder) and `.github/copilot-instructions.md`. Paths recorded in `state.materialized` for that repo, anything inside a link and `.trama-loomref.json` are excluded. Everything else is copied to `knowledge/main/context/imported/<repo>/` with its relative path, except valid skills (`.claude/skills/<id>/`, `.opencode/skills/<id>/` or `.../skill/<id>/`, `.agents/skills/<id>/` with `SKILL.md`), which go to the pool with `source: "import"`, `repo` and `path`. An existing pool id with the same content is `skip-identical`; different or invalid stays in `imported/` with `W_IMPORT_CONFLICT` or `W_IMPORT_SKILL_INVALID`. Imported commands and subagents are not activated; they stay under `imported/` for manual consolidation.

**`--from path`:** `<source>` is an absolute folder. A v0.0.0 knowledge is recognized by `AGENTS.md` plus one of `context/`, `commands/`, `agents/`, `skills/`, `adapters/`. It maps `AGENTS.md`, `context/**`, `commands/*.md`, `agents/*.md`, `templates/**` and `adapters/claude|opencode/**` to the same path under `knowledge/main/`, and `skills/<id>/` to the pool. The loom's template `AGENTS.md` is replaced when it is still identical to the embedded template. Legacy `adapters/opencode/opencode.json` is translated: its `mcp` servers follow the normal MCP import, its `permission` is written to `knowledge/<layer>/adapters/opencode/opencode.json` as a JSON object with only that key and the rule order preserved (`copy` when absent, `skip-identical` when the same, `conflict` when different with the proposal at `context/imported/<source>/adapters/opencode/opencode.json`, and `W_IMPORT_PERMISSIONS` when written), `$schema` is dropped, and any remaining keys (`instructions`, `model`, `plugin`…) go to `context/imported/<source>/adapters/opencode/opencode.json` without `mcp` or `permission` with `W_IMPORT_LEGACY_ADAPTER` (`path`, `keys`); if no key remains there is no copy or warning. A permission conflict and remaining keys share that imported file. Legacy `adapters/claude/CLAUDE.md` goes to `imported/` with `W_IMPORT_LEGACY_ADAPTER`. In a v0.0.0 source MCP servers are also read, after the root files, from `adapters/opencode/opencode.json`, `adapters/opencode/opencode.jsonc` and `adapters/claude/.mcp.json`, all through the same safe-file filters. MCP duplicates compare canonical forms: identical to one already planned produces no extra write; same name with different content is a conflict at `context/imported/<source>/mcp/<name>.json` (then `-2`, `-3`…); against the destination layer identical is `skip-identical` and different is a conflict; with `--into` a layer, a server identical to `main` is `skip-identical` (the layer inherits it) and a different one is copied to the layer. Plan and `--dry-run` entries use `adapters/opencode/opencode.json#<server>` and `...#permission`; everything written goes to the ledger. Any unreadable `opencode.json`, at the root or in an adapter, is omitted and never copied with `W_MCP_INVALID` and its full path in `name`, also for `--from repo` and `--as documents|tools`. A folder that is not a v0.0.0 knowledge is copied whole to `imported/<folder>/`. `README.md` files are ordinary files. A canonical command or subagent without valid frontmatter is still imported and will be reported by materialization with `W_CANONICAL_INVALID`.

**`--as documents|tools`:** path only; copies the tree to `loom/documents/<folder>/` or `loom/tools/<folder>/` (`E_IMPORT_EXISTS` if present). Nothing in `tools/` is executed.

**After applying:** re-materialize the active agents (no cloning), print a summary (copied, identical, conflicts, excluded, skills) and remind to `loom :push`. Every written file gets an entry in the import ledger (§4.6); a previous entry for the same path is replaced and `--dry-run` writes nothing. Nothing is committed in the loom.

**Cleanup (repo source only):** candidates are copied files that are version-tracked (`git ls-files`), have no local change (`git status --porcelain` empty) and whose hash matches the copy. Untracked, ignored, modified, Trama materializations and the pointer are never removed. `ask` (default) lists them and asks `Remove these files from the repo? [y/N]` (default no) only on a terminal; otherwise it keeps them and warns `W_IMPORT_CLEANUP_SKIPPED`. `yes` removes without asking; `no` does nothing. Removal goes through `internal/guard` with one scoped commit `chore(trama): remove agent files imported into the loom` + `Trama-Generated: true`, the same safeguards (`E_REPO_BUSY`, hooks, no `--no-verify`) and the push lock. The confirmation is injected by the caller; tests never read the terminal.

- Consolidating several imported `AGENTS.md` into one is left to the user or an agent.
- The migration guide for v0.0.0 instances is `documents/guides/MIGRATING-FROM-V0.md`.

---

## 11. Internationalization [D-09]

- One dictionary per language (`en` default, `es` first additional), stable keys with parameters.
- Missing key → English.
- Selection order: `--lang` → `TRAMA_LANG` → global config → `en`.
- `config :lang` reports the effective language and its origin: `flag`, `env`, `config` or `default`.
- A configuration that cannot be read (damaged JSON, invalid format, newer format, read error) is ignored with one warning on stderr; defaults are used and the command keeps its exit code. `config :lang <code>` refuses to overwrite it: `E_FORMAT_NEWER` if it is newer, `E_CONFIG_UNREADABLE` otherwise.
- Tests check keys and error codes, never text.

## 12. Security

- External processes (git, agent version probes) run without a shell, with fixed arguments; URLs go after `--`. Only `https://` and `ssh`/`git@` URLs; the `ext::` transport is disabled. `file://` exists only in tests (§8.4).
- git must be **2.30** or newer; operations have a 30 s local and a 10 min network limit. Git runs with `-c protocol.ext.allow=never` and `LC_ALL=C`; the inherited environment drops `GIT_DIR`, `GIT_WORK_TREE`, `GIT_INDEX_FILE`, `GIT_OBJECT_DIRECTORY`, `GIT_ALTERNATE_OBJECT_DIRECTORIES`, `GIT_CEILING_DIRECTORIES`, `GIT_NAMESPACE` and `GIT_CONFIG_*` parameters, so nothing external redirects an operation.
- Trama never handles credentials; git's own configuration resolves them. Network commands inherit the terminal when stdin is one; otherwise `GIT_TERMINAL_PROMPT=0`.
- Nothing from the loom, a repo or an agent is executed or treated as an instruction; `tools/` is data [H-17]. Trama never runs a file from a skill or an import; scripts are only listed with `W_SKILL_SCRIPTS`. `skill :add` copies regular files only (never follows or copies links) and rejects paths that leave the source. `knowledge :import` never copies secret candidates and never follows links.
- `knowledge :import --clean` removes only version-tracked, unmodified files whose hash matches the copy, with one scoped commit and the push lock; untracked or modified files are never deleted.
- `documents/guides/MIGRATING-FROM-V0.md` is the step-by-step guide for moving a v0.0.0 instance; the old instance is never deleted by Trama.
- `loom :push` shows files before committing; the loom ships with a base `.gitignore` [H-33]. Files matching the secret patterns (`.env`, `.env.*`, `*.pem`, `*.key`, `id_rsa*`, `id_ed25519*`, `*.pfx`, `credentials*.json`) abort the commit with `E_LOOM_SECRET_SUSPECT`; changed or new files over 100 MiB abort with `E_LOOM_FILE_TOO_LARGE`. Pushes are explicit (`HEAD:refs/heads/<branch>`) and never forced.
- Writes are limited to the project, the global config folder, and §8 paths in repos.
- `project :migrate` writes only `.trama/` (state and backups), `loom/` (manifest and knowledge) and pointers through `internal/guard`; it never touches user files or other repositories.

## 13. Platforms

- Windows 10/11 and Linux. No Developer Mode required: the `copy` strategy always works.
- Paths with spaces are valid everywhere (and escaped where an agent requires it).
- CI runs on Ubuntu and Windows.

## 14. Stack and distribution

- **Go** [D-48, ADR0001]: single static executable, cross-compiled with `CGO_ENABLED=0 -trimpath -ldflags "-s -w"` for `windows/amd64`, `windows/arm64`, `linux/amd64`, `linux/arm64` from one machine. Version, commit and date are injected with `-X internal/version.{Version,Commit,Date}`.
- **Distribution** [D-49]: binaries and `SHA256SUMS` in GitHub Releases. `install.sh` (Linux, POSIX sh) installs to `${TRAMA_INSTALL_DIR:-$HOME/.local/bin}`, accepts `curl` or `wget`, verifies with `sha256sum` or `shasum -a 256`, prints the exact PATH line and does not edit `PATH`. `install.ps1` (Windows 10/11, PowerShell 5.1+) installs to `%LOCALAPPDATA%\Programs\trama`, verifies the download with .NET SHA-256 (`SHA256.Create()` over a `FileStream`, closing both in `finally`, never `Get-FileHash`, so it works in 5.1 even when it inherits a PowerShell 7 `PSModulePath`; a hashing failure stops the install and never skips verification) and adds that folder to the **user** PATH only when missing (never the machine PATH). Both support `-Uninstall`/`--uninstall`, warn about git < 2.30 and never execute downloaded content beyond the script itself.
- **Installers and tab completion (v1.6.0, ADR0004 [V2], §6.7):** both installers ask, evaluate before downloading and edit only a marked block with safe writes. `install.ps1` configures the PowerShell engine running the installer and, when the other engine (5.1 or 7) is installed, configures it too if its environment allows it; a block in an engine that is not in use is only a warning, and there is a single question naming the files to be touched. The current executable comes from `$PSHOME\powershell.exe` or `$PSHOME\pwsh.exe` (process path only as fallback). Each engine is queried separately with `-NoProfile -NonInteractive` (clearing `PSModulePath`) for `$PROFILE`, policies and language mode. The policy that counts is the first defined among `MachinePolicy`, `UserPolicy`, `CurrentUser` and `LocalMachine`; `Process` (`-ExecutionPolicy Bypass`, `PSExecutionPolicyPreference`) is ignored, and when none is defined the engine's OS default applies. `RemoteSigned`, `Unrestricted` and `Bypass` continue. It stops (before downloading) for `Restricted` or `AllSigned` in `CurrentUser`/`LocalMachine` or undefined with default `Restricted` (shows `Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned`, explains it allows local scripts of that user, and is never executed); for `MachinePolicy`/`UserPolicy` group policy (no command; consult the administrator or install without completion); for `RestrictedLanguage`/`ConstrainedLanguage`/`NoLanguage` language mode (same output as group policy); for an existing profile marked as downloaded from the Internet with `RemoteSigned` (shows `Unblock-File` with the path and asks to review the file first); for a profile on a network/UNC path (`\\server\…`, which can fail or warn and is not supported by Microsoft); for a profile or folder that is read-only, not writable or blocked by Controlled Folder Access (probable cause explained; permissions are never changed). `cmd` has no programmable completion; the PowerShell running the installer is configured. Under `irm | iex` errors use the existing exception (no `exit`); `exit 1` is used only when run as a file.
- **Linux completion blocks:** the shell comes from `$SHELL` (fallback `getent passwd`) and appears in the question. `bash` edits `~/.bashrc`; `zsh` resolves `ZDOTDIR` with `zsh -c` when zsh is available (so a non-exported value from `~/.zshenv` is honored), falling back to the environment variable and `$HOME`, edits `$ZDOTDIR/.zshrc` and loads `compinit -i` only when `compdef` is missing; `fish` uses `${XDG_CONFIG_HOME:-$HOME/.config}/fish/conf.d/trama.fish` (an existing file without Trama's marker is left untouched with a warning); another shell continues without completion and warns that it is unsupported. With `curl … | sh` the question is read from `/dev/tty` when it can be opened; otherwise it is non-interactive. It stops before downloading for: `rc` file or folder not writable or owned by another user (shows the owner and exact `chown`/`chmod` command, never executed); when the `rc` file already exists only the file's owner, write permission and read-only filesystem are checked (the parent folder may be unwritable); when it must be created the folder is checked too; immutable (`chattr +i`), or a symlink to `/nix/store` (Nix/Home Manager; a normal editable profile on NixOS is not blocked), or read-only filesystem (shows the line to add in the configuration manager, or the immutable-attribute command); `sudo` (`SUDO_USER` set and uid 0; asks to repeat without `sudo`; real root such as a container continues); install folder mounted `noexec` (detected with Trama's own temporary script, not the binary; suggests a different example folder with a `curl … | sh` command that sets `TRAMA_INSTALL_DIR`, and says the folder must allow execution and be on `PATH`). SELinux, AppArmor and fapolicyd cannot be detected without running the binary: they are documented, and the block must not print errors on every terminal. A folder not in `PATH` continues writing the block and keeps the current `PATH` warning; bash also warns when the first existing login file (`~/.bash_profile`, `~/.bash_login` or `~/.profile`) does not mention `~/.bashrc`, without editing it. WSL is a separate environment where Trama must also be installed.
- **Test download base:** `TRAMA_DOWNLOAD_BASE` (sh) / `$env:TRAMA_DOWNLOAD_BASE` (ps1) accepts only an `https://` URL or a local folder; anything else is an error. It is documented as test/mirror only.
- **PATH warning:** after installing, both scripts look for the first `trama` in `PATH`; if it is not the binary just installed, they print its path and explain that it has priority and must be removed or reordered. They never delete it.
- **Release:** pushing a `v*.*.*` tag runs vet + test, builds the four binaries with the tag version, writes `SHA256SUMS` and creates a **draft** GitHub release with that version's `CHANGELOG.md` section. The maintainer reviews and publishes it manually. CI also builds `0.0.0-dev+<sha>` and tests both installers against local binaries.
- **Runtime dependency:** git only. **Package managers:** later.
- The TypeScript scaffold was replaced in M0 (archived outside the repo). Windows checkouts need `.gitattributes` with `eol=lf` for `gofmt`.

---

## 15. Milestones

| Milestone | Content |
|---|---|
| **M0 — Spikes and scaffold** ✅ (2026-11-29) | Verify `:` marker in five shells; junction behavior with Claude Code and OpenCode; `@` import with a relative path outside the repo and with spaces. Go scaffold, CI (Ubuntu + Windows), release pipeline skeleton, i18n skeleton. |
| **M1 — Core** ✅ (2026-11-29) | Grammar parser; formats (manifest, knowledge, pointer, state) with `format` fields; migration engine (empty) and newer-format refusal; `project :new`, `:join`; `repo :add`, `:fetch`, `:remove`, `:list`; protection module, scoped commit, push lock. |
| **M2 — Agents** ✅ (2026-11-29) | Drivers for Claude Code and OpenCode; modes; strategies and fallback; `agent :add/:remove/:list`; `project :link`, `:unlink`, `:status`, `:doctor`. |
| **M3 — Loom sync** ✅ (2026-11-30) | `loom :pull`, `loom :push`, `repo :check`; color flags, tables and progress. |
| **M4 — Migrations** ✅ (2026-11-30) | Registry per file type (empty in v1); pending detection and blocking; `project :migrate` with backup, restore, `--dry-run` and guarded pointers; config migrated in memory with `.bak`. |
| **M5 — Skills** ✅ (2026-11-30) | `skill :add/:list/:remove` with `--path`/`--ref`; canonical commands and subagents translated per driver with overrides; skill security warnings. |
| **M6 — Import** ✅ (2026-11-30) | `knowledge :import --from repo|path`, `--as documents|tools`, `--clean ask|yes|no`, `--dry-run`; skills to the pool, safe copy with secret/size/link filters, scoped cleanup, v0.0.0 migration guide. |
| **M7 - Release 1.0** ✅ (2026-12-01) | `--json`, help per subject/action, installers with SHA-256, draft release workflow and installer CI, user docs (en/es), LICENSE (MIT), CHANGELOG and community files. |
| **M8 - MCP servers (1.1)** ✅ accepted (2026-12-02, D-15) | Canonical `knowledge/main/mcp/<name>.json`, strict validation with references only, translation to Claude `.mcp.json` and OpenCode `opencode.json` (V1/V2), per-repo selection and personal opt-out, trust for local servers by hash, import of `.mcp.json`/`opencode.json` with secret conversion, `loom :push` secret check, `project :doctor` variable and executable checks, `mcp :list/:disable/:enable`, and English/Spanish `mcp.md`. Accepted with the JL_LOOM real validation (local Postgres in Claude CLI and OpenCode); the three Posgrados databases are deferred by Adolfo's decision. |
| **M9 - Release 1.2** ✅ (2026-12-02) | Pending items 1-12, 14 and 15: MCP `os` filter and `${TRAMA_LOOM}`; doctor `W_MCP_VAR_CHARS`; `skill :update`; adapter `permission`/`permissions`; `opencode.jsonc` import; `loom :relocate` and `repo :relocate`; offline `project :migrate --dry-run`; faster Windows tests and `.gitattributes`; docs, SPEC 0.5.0 and ADR0003. |
| **M10 - Release 1.2.1** ✅ (2026-12-02) | Module path and URLs move to `trama-project`; import ledger with `knowledge :imports/:settle`; embedded `cmd-trama-normalize` and `project :builtins`; `loom :relocate --from`; `project :join` parent-folder wording and destination message; brand assets. |
| **M11 - Release 1.3.1** ✅ (2026-12-16) | Knowledge layers: `main` base plus one layer per repo, `loom.json` format 2 with its migration, canonical MCP format 2 without `repos`, project-mode index, `knowledge :new/:assign/:list/:remove`, `skill :enable/:disable --knowledge`, `knowledge :import --into`, doctor `knowledge.shadowed` and `W_KNOWLEDGE_SKILLS_ALL`; review R fixes. v1.3.0 was tagged but never published (CI failed); its content shipped in 1.3.1. |
| **M12 - Release 1.3.2** ✅ (2026-12-16) | `loom :push` no longer refuses pending migrations: it warns (`W_MIGRATE_PENDING` in `--json`) and still commits and pushes, breaking the dead end with `project :migrate` (which keeps requiring a clean loom). |
| **M13 - Release 1.4.0** ✅ (2026-12-17) | `{{loom-absolute-path}}` marker in commands, subagents and builtins (absolute local loom path with `/`), `{{ask-tool}}` per driver, unconditional rebuild of generated file copies, doctor `materialization.stale`, generic builtin `cmd-create-new-adr`, marker in `cmd-trama-normalize`, loom clean-up of `cmd-analyze-project` and old `cmd-create-new-adr`. |
| **M14 - Release 1.5.0** ✅ (2026-12-18) | Tab completion (ADR0004): value kinds in the command table, `internal/complete` engine and hidden `__complete` subcommand, embedded scripts for PowerShell 5.1/7, bash, zsh and fish via `config :completion <shell>`; detailed help per action and subject, `help` subject with topics, help aliases, `E_CLI_HELP_TRAILING`, validation before help and similarity suggestions; docs and SPEC 0.8.0. |
| **M15 - Release 1.5.1** ✅ (2026-12-18) | One file-size limit, `MaxFileSize` = 100 MiB, shared by import (`W_IMPORT_TOO_LARGE`) and `loom :push` (`E_LOOM_FILE_TOO_LARGE`, checked with `os.Lstat` before `git add -A`; deleted files do not count). |
| **M16 - Release 1.6.0** ✅ (2026-12-18) | Installers offer to enable tab completion with consent (ADR0004 [V2]): marked block, `TRAMA_COMPLETION`, evaluation before download with Windows/Linux known blocks, safe profile writes, uninstall of the block only, behavior tests by shell (including zsh and fish in CI) and end-to-end new-shell check; SPEC 0.9.0. |
| **M17 - Release 1.6.1** ✅ (2026-12-18) | Global `--json` moved before the subject in help, docs, builtins and issue templates; help examples validated against the grammar; boolean modifiers accept `--flag`, `--flag=true|false` and `--flag true|false`, help shows `[true|false]`, completion suggests `true`/`false` after a bare boolean and treats a following `true`/`false` as its value; SPEC 0.9.1. |
| **M18 - Release 1.6.2** ✅ published (2026-12-18, tag `v1.6.2` on ea84e6b) | `README.md` (any case) in `adapters/<agent>/` is documentation and is not loaded as instructions; `E_AGENT_ACTIVE` reports `{agent}` and the current `{mode}` with the remove/re-add command and long help explains the one-mode rule; `--json` emits `[]` for empty lists and nested lists (`os` and `plan` always present) and always includes `warnings`; JSON mode honors `knowledge :import --into` and `skill :add --knowledge`; adopting-existing-projects guide and docs; SPEC 0.9.2. |
| **M19 - Release 1.7.0** ✅ published (2026-12-18, tag `v1.7.0` on 40ac705) | Legacy v0.0.0 adapter MCP and `permission` import into the layer (`W_IMPORT_PERMISSIONS`), remaining keys as imported context (`W_IMPORT_LEGACY_ADAPTER` with `keys`), canonical duplicate handling for MCP, unreadable `opencode.json` omission everywhere (`W_MCP_INVALID`); `skill :segregate [--dry-run]` and `W_KNOWLEDGE_SKILLS_ALL` on layer skill assignment with the `trama skill :segregate --dry-run` remedy, `W_KNOWLEDGE_LAYER_SKILLS_ALL`; SPEC 0.10.0. |

> **M1 closed (2026-11-29).** M1-A delivered the grammar, formats, store, migration engine, project location, configuration and i18n. M1-B delivered the git runner, repository protection (pointer, scoped commit, push lock, integrity check) and `project :new`/`:join` plus `repo :add`/`:fetch`/`:remove`/`:list`, with the M1-B error and warning codes. Everything Trama writes in a code repository goes through `internal/guard`; no command touches user files or other branches. Integration tests use local bare remotes through an injected policy and run on Ubuntu and Windows in CI; no test uses the network.
>
> **M2 closed (2026-11-29).** `internal/linkfs`, `internal/driver` and `internal/materialize` deliver the two v1 drivers, the strategy chain with copy fallback, generated references and the state-driven undo. `agent :add/:remove/:list` and `project :link/:unlink/:status/:doctor` are implemented. No materialization overwrites a tracked or unmanaged file or a local edit; every repo write goes through `internal/guard`; the exclude block is atomic. The M2 end-to-end test runs through `cli.Run` with an injected `file://` policy. P-31 (junctions with the Claude desktop app) remains a manual spike.
>
> **M3 closed (2026-11-30).** `loom :push` commits and publishes the loom without force, with the secret check, `E_LOOM_BEHIND` and an explicit push refspec. `loom :pull` refuses a dirty loom, validates remote formats before merging, fast-forwards only, re-materializes, reports new repos without cloning and undoes removed ones without deleting clones. `repo :check` reads the remote pointer with `fetch` + `show` and reports `ok`/`missing`/`foreign`/`invalid`/`unreachable`/`no-clone`. `internal/ui` adds the color flags, symbols, tables and progress; `--offcolor` and `NO_COLOR` keep the output plain. The M3 end-to-end test runs two projects through `cli.Run` over a local bare loom.
>
> **M4 closed (2026-11-30).** `internal/migrate` has a registry per file type, empty in v1, and `Pending` inspects state, manifest, knowledge, every cloned pointer and the global config. Pending files block writing commands with `E_MIGRATE_PENDING` and are reported by `:status`/`:doctor`; `loom :pull` is exempt because it receives the migrated loom. `project :migrate` checks a clean and not-behind loom (P-28), plans in memory, backs up to `.trama/backup/<stamp>/` (five kept), writes atomically, migrates pointers through `guard` with a scoped commit and push lock, restores on failure (`E_MIGRATE_FAILED`) and re-materializes. `--dry-run` has no effects. The global config migrates in memory and `config :lang` writes `config.json.bak`. The M4 end-to-end test plays an old and a new binary against the same loom.
>
> **M5 closed (2026-11-30).** `skill :add` brings a skill from a git remote (clone without checkout + `git archive`, `--path` and `--ref`, resolved commit) or a local path, validates `SKILL.md`, copies regular files only and warns about scripts and local origins. `skill :list` shows origin, ref/commit, selection and agents; `skill :remove` undoes only its materializations and cleans the pool, manifest and explicit selection. `internal/canonical` translates commands and subagents to Claude Code and OpenCode with `adapters/<agent>/` overrides, and materialization follows the M2 rules. The M5 end-to-end test publishes a skill and canonical files from one project and sees them materialized in a second one. Test speed improved with copied fixtures, `t.Parallel()` and disabled git auto-maintenance; the CI target is still being measured.
>
> **M6 closed (2026-11-30).** `knowledge :import` discovers, plans and applies without overwriting. A repo source imports its agent files into `context/imported/<repo>/` and valid skills into the pool, excluding Trama materializations, links, secrets and files over 100 MB. A path source maps a v0.0.0 knowledge into `knowledge/main/`, keeps legacy adapters in `imported/`, and supports `--as documents|tools`. `--dry-run` has no effects; `--clean ask|yes|no` removes only version-tracked, unmodified copies through `guard` with one scoped commit and the push lock; without a terminal it keeps them and warns. The M6 end-to-end test imports from a repo and a v0.0.0 fixture, materializes the imported commands and skills, and shows them to a second member. `documents/guides/MIGRATING-FROM-V0.md` documents the migration.
>
> **M7 closed (2026-12-01).** Trama 1.0.0 is ready to publish. Every command has a stable `--json` envelope with documented `data`, warnings and errors; help exists per subject and action in English and Spanish; installers verify SHA-256 and install without admin rights; the release workflow builds four platforms and creates a draft release from `CHANGELOG.md`; CI tests the installers. The repository includes the English and Spanish user documentation, the v0.0.0 migration guide, MIT `LICENSE`, `CHANGELOG.md`, `CONTRIBUTING.md`, `SECURITY.md` and issue/PR templates. Grammar and `format: 1` are the compatibility baseline for 1.x. The maintainer still has to commit, tag `v1.0.0`, review the draft and publish it.
>
> **1.2.0 implemented (2026-12-02).** `loom :relocate` and `repo :relocate` cover moving repositories to another organization; `skill :update` refreshes the pool; the MCP `os` filter, `${TRAMA_LOOM}` and `W_MCP_VAR_CHARS` close the accumulated MCP items; adapters can contribute only `permission`/`permissions`; `opencode.jsonc` is imported after normalization; `project :migrate --dry-run` is offline; Windows CI runs the representative `-short` subset and the full suite stays on Linux. ADR0003 fixes the versioning convention. No `format` changed.
>
> **1.2.1 implemented (2026-12-02).** The repository, module and URLs move to the `trama-project` organization. `knowledge :import` records a ledger and `knowledge :imports/:settle` drive the embedded `/cmd-trama-normalize`; `project :builtins` toggles the embedded command per member and a loom file still wins. `loom :relocate --from` handles an origin that is already new, `project :join --dir` is documented and announced as the parent folder, and the brand assets live under `documents/brand/`.

## 16. Open items

| ID | Item |
|---|---|
| P-28 | ~~Concurrent migrations by two team members~~ **resolved 2026-11-30**: `project :migrate` refuses a dirty loom and a behind remote (`E_LOOM_BEHIND`), so members pull before migrating; migrations are deterministic, and a second member pulling a migrated loom gets `E_FORMAT_NEWER` with an old binary or an up-to-date loom with a new one. |
| P-29 | Cline discovery details (for a future driver). |
| P-31 | ~~Junction behavior with the Claude Code desktop app~~ **resolved 2026-11-30**: the app discovers and invokes a skill through a junction when the session does not use Worktree; `link` is now the default for Claude Code skills (ADR0002 amendment). |
| H-51 | Claude desktop Worktree mode creates a git worktree at `<repo>/.claude/worktrees/<name>` with only tracked files, so no Trama materialization (link, copy, `CLAUDE.md`, `opencode.json`) reaches that session. Pending; a possible route is `.worktreeinclude`, not investigated. |
| - | ~~License of the repository~~ **resolved 2026-12-01**: MIT, copyright 2026 Adolfo Arenas (`LICENSE`). |
| M-S03 | ~~Expansion of user environment variables and `cmd /c` for OpenCode~~ **verified 2026-12-01** for local servers (`env`): Claude Code CLI 2.1.268, the desktop app (Code tab) and OpenCode 2.4.3 expand them; OpenCode needs no wrapper. Remote `headers` expansion is checked in the M8 acceptance (M-P15). |

---

## 17. MCP servers (M8, version 1.1)

Decisions come from `documents/formulation/FORMULACION-MCP.md`; they are cited as `M-Dnn` to avoid clashing with the IDs of `FORMULACION.md`.

### 17.1 Purpose and scope [M-D01, M-D02]

The loom defines the **team's** MCP servers for the project, and every member's agents receive them the same way. Personal MCP servers stay in each agent's user configuration; Trama never reads or writes user-level agent configuration. Both `local` (stdio) and `remote` (Streamable HTTP) servers are supported.

### 17.2 Canonical format [M-D05, M-D11]

One file per server: `knowledge/<k>/mcp/<name>.json`, `<name>` a safe segment. A file in `knowledge/main/mcp/` reaches every repo; a file in `knowledge/<k>/mcp/` reaches only the repos whose `repos[].knowledge` is `<k>` (K-05). Project mode receives only `main`.

```json
{
  "format": 2,
  "type": "local",
  "command": "npx",
  "args": ["-y", "@hovecapital/read-only-postgres-mcp-server"],
  "env": {
    "DB_HOST": "${JLM_DB_DB_HOST}",
    "DB_PASSWORD": "${JLM_DB_DB_PASSWORD}"
  },
  "claude": {},
  "opencode": {}
}
```

- `type`: `local` (requires `command`, optional `args`, `env`) or `remote` (requires `url`, optional `headers`).
- `repos` was **removed in format 2**: the folder is the selection. `project :migrate` 1→2 drops a missing or `["*"]` filter; a concrete list stops with `E_MIGRATION_MCP_REPOS` and asks to create a layer and move the file. Until it is migrated, a format-1 file with a missing or `["*"]` filter is still read (the field is discarded); a format-1 file with a concrete list is not materialized and produces `W_MCP_MIGRATION_PENDING` naming the server.
- `os`: optional list of `windows` and/or `linux`; omitted means every system. An unknown value (or a duplicate) makes the definition invalid. A server whose filter does not include the current system is not materialized; `mcp :list` shows the column and the filter is not part of the trust hash.
- `${TRAMA_LOOM}`: reserved reference allowed only in `command` and `args`; it resolves to the absolute loom path with native separators at materialization. It is invalid in `env`, `headers`, `url` and `oauth`. The trust hash uses the unresolved text and the trust prompt shows the resolved command; OpenCode writes it resolved, like Claude. `loom :push` accepts it because it is not a literal secret.
- `claude` / `opencode`: per-agent overrides. They are restricted, never free-form: `claude` accepts only `timeout`; `opencode` accepts only `timeout`, `enabled`/`disabled` and `oauth` (`enabled` and `disabled` are booleans and cannot be used together). `oauth` is `false`, `{}` or an object whose string values are all `${NAME}` references, except `scope`, which may be literal. Any other key or value — including `command`, `args`, `env`, `environment`, `url`, `headers` and `type` — makes the definition invalid (`W_MCP_INVALID`), so an override can never change the command that is trusted, its arguments, its environment or its URL.
- References: only `${NAME}` with `NAME` matching `[A-Z_][A-Z0-9_]*`. Default values (`${NAME:-x}`) are invalid.
- **Only references in `env` and `headers`** [M-D09, M-H14]: a literal value there makes the definition invalid. Credentials inside a `url` must also be references.
- An invalid definition is skipped with `W_MCP_INVALID` (`{name}`, `{reason}`); it never fails the command.

### 17.3 Translation per driver [M-H01…M-H04, M-D13]

| | Claude Code | OpenCode |
|---|---|---|
| File (repo mode) | `.mcp.json` at the repo root | `mcp` section of the `opencode.json` Trama already generates |
| File (project mode) | `.mcp.json` at the project root | the project's generated `opencode.json` |
| Local | `command` (string) + `args` | `type: "local"`, `command` as an array (`[command, ...args]`), `environment` |
| Remote | `type: "http"`, `url`, `headers` | `type: "remote"`, `url`, `headers` |
| Reference syntax | `${NAME}` (unchanged) | `{env:NAME}` |
| Schema version | — | V2 nests servers in `mcp.servers.<name>`; V1 used `mcp.<name>`. The driver writes V2 for OpenCode 2.x and for an unknown version, and V1 only for a detected 1.x (spike: 2.4.3 reads V2). |
| Enable/disable | — | V2 writes `disabled` (`enabled: false` → `disabled: true`); V1 writes `enabled` (`disabled: true` → `enabled: false`). |
| OAuth keys | — | V2 writes `client_id`/`client_secret`; V1 keeps `clientId`/`clientSecret`. The remaining oauth keys and `scope` are unchanged, and values stay `{env:NAME}` in both layouts. |

On Windows, the Claude driver wraps a local command that resolves to a `.cmd` or `.bat` file (`npx`, `pnpm`, `yarn`) as `command: "cmd"`, `args: ["/c", <command>, ...args]` [M-D13, M-H12]. The OpenCode driver never wraps: OpenCode 2.4.3 launches `npx` directly (spike, M-D14). Claude Code 2.1.268 also works without the wrapper; it is kept because it works on every version. The canonical file never contains OS-specific wrappers.

Generated files follow §7.6 and §8: recorded in state with a hash, excluded from git, never overwriting a tracked or foreign file, local edits kept with `W_LOCAL_EDIT`.

### 17.4 Selection and personal opt-out [M-D04, M-D06]

A server reaches a repo when it lives in `knowledge/main/mcp/` or in that repo's layer, the agent is active, the member has not disabled it, and (for `local`) the member trusts it (§17.6). When a name exists in both `main` and the layer, the layer wins. In project mode only the `main` servers are materialized at the project root under the same rules.

- `mcp :list`: table of name, layer, type, effective repos, command or URL, references, trusted (local), disabled, and the agents where it is materialized.
- `mcp :disable "<name>"` / `mcp :enable "<name>"`: personal opt-out stored in `.trama/state.json` (never in the loom), followed by re-materialization.

### 17.5 Conflicts [M-D07]

If a repo **tracks** `.mcp.json` (or has its own `opencode.json`), Trama does not touch it: `W_TARGET_TRACKED` as in §7.6, and that agent gets no loom MCP servers in that repo. The warning suggests `knowledge :import` with confirmed cleanup.

### 17.6 Trust for local servers [M-D10]

The first time a `local` server would be materialized on a member's machine, Trama prints its command, arguments and referenced variable names, states that the command will be able to read **every** environment variable of the member and that its output reaches the model provider [M-H17], and asks `Trust MCP server <name>? [y/N]` (default no). The answer is stored in `.trama/state.json` as a hash of `type + command + args` **and the normalized `claude`/`opencode` overrides**; a changed command, argument or override asks again. Without a terminal or with `--json`, an untrusted server is not materialized and `W_MCP_UNTRUSTED` lists it. `mcp :enable` of an untrusted server asks the same question. Remote servers do not ask (they run nothing locally). Trama itself never runs an MCP command.

### 17.7 Secrets [M-D03, M-D09]

- The loom stores references only. `loom :push` refuses to commit an MCP definition with a literal value in `env` or `headers`, or with credentials in a URL (`E_LOOM_SECRET_SUSPECT`, extended to MCP definitions).
- `knowledge :import --from repo|path` recognizes `.mcp.json` and the `mcp` section of `opencode.json`/`opencode.jsonc` (V1 and V2); for a v0.0.0 `--from path` source it also reads `adapters/opencode/opencode.json`, `adapters/opencode/opencode.jsonc` and `adapters/claude/.mcp.json` after the root files. It writes one canonical file per server (`knowledge/<layer>/mcp/<name>.json`), converts **every** literal value of `env` and `headers` (and URL credentials) into a reference named `<SERVER>_<KEY>` (upper case, non-alphanumerics as `_`, e.g. `posgrados-railway` + `MYSQL_HOST` → `${POSGRADOS_RAILWAY_MYSQL_HOST}`) [M-H13]. Existing `${NAME}` references are kept; `{env:NAME}` is converted to `${NAME}`. A mixed header such as `Bearer {env:X}` becomes a new variable that must contain the whole value including `Bearer`. The import prints every variable it created, never the values, and the values never reach the loom or any Trama file. Duplicate MCP servers in one import compare canonical `mcp.Marshal` forms: identical to one already planned produces no extra write; same name with different content is a conflict at `context/imported/<source>/mcp/<name>.json` (then `-2`, `-3`…); against the destination layer, identical is `skip-identical` and different is a conflict; with `--into` a layer, a server identical to `main` is `skip-identical` (the layer inherits it) and a different one is copied to the layer. Any unreadable `opencode.json` at the root or in an adapter is omitted and never copied with `W_MCP_INVALID` (full path in `name`), for `--from repo`, `--from path` and `--as documents|tools`. `opencode.jsonc` is normalized first (comments and trailing commas outside strings are removed); if it is not valid JSONC it is skipped with `W_IMPORT_JSONC_INVALID` and not imported. The raw `.mcp.json` is never copied, and the `mcp` section is removed from an imported `opencode.json`/`opencode.jsonc`. Legacy v0.0.0 `adapters/opencode/opencode.json` permissions are imported into `knowledge/<layer>/adapters/opencode/opencode.json` with `W_IMPORT_PERMISSIONS`; remaining keys go to `context/imported/` without `mcp` or `permission` with `W_IMPORT_LEGACY_ADAPTER` (`keys`).
- Each member defines the variables in their own environment.

### 17.8 Doctor [M-D08, M-H16]

`project :doctor` reports, per materialized server: each referenced variable as `defined` or `missing` (presence only; the value is never read into output, logs or files), and for `local` servers whether the executable is found in `PATH` (`W_MCP_VAR_MISSING` and `W_MCP_EXE_MISSING`). The single exception to "presence only" is `W_MCP_VAR_CHARS`: for variables of servers that reach an active OpenCode agent, a present value is examined **in memory** for `$`, `{`, `}` and `%`; the value is then discarded and is never printed, stored or logged, nor is its length (decision V-02). On Windows, when an MCP finding exists, it reminds that agents opened before a variable was created must be reopened. Findings never fail the command.

### 17.9 Codes

| Code | Kind | Meaning |
|---|---|---|
| `W_MCP_INVALID` | warning | an MCP definition is invalid and was skipped (`{name}`, `{reason}`); an unreadable `opencode.json` is omitted, never copied, with its full path in `name` |
| `W_MCP_MIGRATION_PENDING` | warning | a format-1 definition with a concrete `repos` list was not materialized; create a layer, move the file and run `project :migrate` (`{name}`) |
| `W_MCP_UNTRUSTED` | warning | a local server was not materialized because it is not trusted on this machine (`{names}`) |
| `E_MIGRATION_MCP_REPOS` | error | a format-1 MCP definition names concrete repos (`{name}`, `{repos}`); create a layer, move the file and migrate again |
| `W_MCP_VAR_MISSING` | warning (doctor) | a referenced variable is not defined (`{name}`, `{var}`) |
| `W_MCP_VAR_CHARS` | warning (doctor) | a referenced variable of a server that reaches OpenCode contains `$`, `{`, `}` or `%` (`{name}`, `{var}`); the value is examined in memory and discarded |
| `W_MCP_EXE_MISSING` | warning (doctor) | the local executable is not in `PATH` (`{name}`, `{command}`) |
| `E_MCP_UNKNOWN` | error (1) | `mcp :enable/:disable` names a server that does not exist (`{name}`) |

### 17.10 Spike and success criterion [M-D12, M-S03]

Done 2026-12-01 (`documents/spikes/M8-MCP.md`, results in `FORMULACION-MCP.md`). The spike verified: user environment variables expanded by the Claude Code CLI, the Claude desktop app (Code tab, Worktree off) and OpenCode; Claude's `cmd /c` requirement for `npx`; whether OpenCode needs it; and which OpenCode `mcp` layout (V1 or V2) the installed version reads. M8 is implemented in 1.1 and its automated tests are green; it is **accepted by D-15** with the real JL_LOOM validation (local Postgres answered through the MCP in Claude CLI and OpenCode). The three Posgrados databases are deferred by Adolfo's decision and do not block 1.1.

