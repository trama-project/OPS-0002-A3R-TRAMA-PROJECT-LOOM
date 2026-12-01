# Registro de cambios — 2026-10

## 2026-10-18 — INS0001 (prueba de humo): OpenCode escribe, prueba y ejecuta un "hola" en TypeScript

Autor: OpenCode.

| Archivo | Qué | Por qué |
|---|---|---|
| `package.json` | Manifiesto con `type: module`, `engines >=22.18.0` y scripts `typecheck`, `test`, `dev`, `build` | Andamiaje mínimo de la herramienta |
| `tsconfig.json` | TS estricto: `erasableSyntaxOnly`, `verbatimModuleSyntax`, `noUncheckedIndexedAccess`, ESM `nodenext`, `noEmit` | Base de tipos de todo el proyecto |
| `tsconfig.build.json` | Emite a `dist/` con `rewriteRelativeImportExtensions` | Publicar JS compilado |
| `src/hola.ts` | `saludar(nombre)` | Pieza mínima que demuestra compilación y prueba |
| `src/cli/principal.ts` | Imprime el saludo | Punto de entrada del CLI en desarrollo |
| `test/hola.test.ts` | Prueba con `node:test` | Demuestra que el runner toma `.ts` sin transpilar |
| `bin/trama.js` | Ejecutable que importa `dist/cli/principal.js` | Demuestra el artefacto compilado |
| `package-lock.json` | Bloqueo de dependencias | Reproducibilidad de `npm ci` en CI |
| `.agents/status.md` | Estado al día | Cierre de la tarea |

Dev-dependencies fijadas en exacto por decisión previa a la ejecución: `typescript@7.0.2` y `@types/node@22.20.5` (el plan las instalaba sin versión y hoy el registro sirve TypeScript 7.0.2). Cero dependencias en runtime.

**Verificación**
- `node --version` → v24.19.0 (mínimo exigido 22.18). `npm` 11.17.0.
- `git status` al empezar → limpio. La capa de agentes (`AGENTS.md`, `.agents`, `opencode.json`, `.opencode`, `CLAUDE.md`, `.claude`) queda excluida por `.git/info/exclude` y no aparece: la exclusión local funciona.
- `npm run typecheck` → sin errores.
- `npm test` → 1 prueba, 1 pasa, 0 fallan.
- `npm run dev` → imprime `Hola, Trama`.
- `npm run build` y `node bin/trama.js` → existe `dist/cli/principal.js` (import reescrito de `../hola.ts` a `../hola.js`) e imprime `Hola, Trama`.
- `src/e.ts` con `export enum E { A }` (borrado después) → `error TS1294: This syntax is not allowed when 'erasableSyntaxOnly' is enabled.`
- `git status --short` → solo `bin/`, `package.json`, `package-lock.json`, `tsconfig.json`, `tsconfig.build.json`, `src/` y `test/`. `dist/` y `node_modules/` no aparecen: están ignorados por `.gitignore` (líneas 83 y 41).
- **No verificado:** el patrón de `node --test` para archivos `.ts` en Node 22.18 (aquí solo hay 24.19). Lo confirma la matriz de CI de M0.

**Notas de cierre**
- El riesgo previsto de `TS5096` en `npm run build` no se materializó: `typescript@7.0.2` admite `allowImportingTsExtensions` con emisión cuando `rewriteRelativeImportExtensions` está activo.
- Excepción temporal a la regla 5: `src/hola.ts` y `src/cli/principal.ts` imprimen texto literal, no clave de diccionario. Es deliberado en la prueba de humo; PLN0001 T1 los elimina y T2 introduce `src/i18n/`.
- `bin/trama.js` existe, pero `package.json` todavía no declara `bin` ni `files`. Queda pendiente para M0, antes de publicar.
- `docs/SPEC.md` no está en el repo: la especificación vigente vive en `DOC\docs\SPEC.md`, el área `DOC/` de la instancia. `AGENTS.md`, `project.md` y `status.md` la citan como si estuviera en el repo; la redacción se corrige en otra tanda.
- Sin commit ni push.
