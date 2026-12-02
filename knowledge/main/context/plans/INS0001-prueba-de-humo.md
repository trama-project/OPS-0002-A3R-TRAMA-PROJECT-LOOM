# INS0001 — Prueba de humo: OpenCode escribe, prueba y ejecuta un "hola" en TypeScript

> **Estado:** aprobado (2026-10-18). Autor: Claude (diseño). Ejecuta: OpenCode.
> Propósito: comprobar que la capa de agentes llega a OpenCode, que el entorno compila y prueba TypeScript, y que el repo sigue limpio. No es parte de M0: M0 parte de lo que esto deja.
> No hacer commit ni push. Al terminar, detenerse y reportar.

## 0. Antes de tocar nada
1. Leer `AGENTS.md` y `context/status.md`. Decir en una frase qué es el proyecto y cuáles son tres de las reglas duras (demuestra que el contexto cargó).
2. Ejecutar `node --version`. Si es menor que 22.18, detenerse y avisar.
3. Ejecutar `git status`. Debe estar limpio salvo, quizá, `docs/SPEC.md` sin seguimiento. Si aparecen `AGENTS.md`, `.agents`, `.opencode`, `opencode.json` o `CLAUDE.md`, detenerse: la exclusión local falló.

## 1. Archivos (en la raíz del repo)
**`package.json`**
```json
{
  "name": "trama",
  "version": "0.1.0",
  "private": true,
  "type": "module",
  "engines": { "node": ">=22.18.0" },
  "scripts": {
    "typecheck": "tsc --noEmit",
    "test": "node --test",
    "dev": "node src/cli/principal.ts",
    "build": "tsc -p tsconfig.build.json"
  }
}
```
Luego: `npm install -D typescript @types/node@22`.

**`tsconfig.json`**
```json
{
  "compilerOptions": {
    "target": "es2022", "module": "nodenext", "moduleResolution": "nodenext", "lib": ["es2023"],
    "strict": true, "erasableSyntaxOnly": true, "verbatimModuleSyntax": true,
    "allowImportingTsExtensions": true, "noEmit": true, "skipLibCheck": true,
    "noUncheckedIndexedAccess": true, "types": ["node"]
  },
  "include": ["src", "test"]
}
```

**`tsconfig.build.json`**
```json
{
  "extends": "./tsconfig.json",
  "compilerOptions": { "noEmit": false, "outDir": "dist", "rootDir": "src", "rewriteRelativeImportExtensions": true },
  "include": ["src"]
}
```

**`src/hola.ts`**
```ts
export function saludar(nombre: string): string {
  return `Hola, ${nombre}`;
}
```

**`src/cli/principal.ts`**
```ts
import { saludar } from "../hola.ts";

console.log(saludar("Trama"));
```

**`test/hola.test.ts`**
```ts
import { test } from "node:test";
import assert from "node:assert/strict";
import { saludar } from "../src/hola.ts";

test("saluda por nombre", () => {
  assert.equal(saludar("Ana"), "Hola, Ana");
});
```

**`bin/trama.js`**
```js
#!/usr/bin/env node
import "../dist/cli/principal.js";
```

## 2. Verificación (todo debe pasar)
| # | Comando | Resultado esperado |
|---|---|---|
| 1 | `npm run typecheck` | sin errores |
| 2 | `npm test` | 1 prueba, 1 pasa, 0 fallan |
| 3 | `npm run dev` | imprime `Hola, Trama` |
| 4 | `npm run build` y luego `node bin/trama.js` | existe `dist/cli/principal.js`; imprime `Hola, Trama` |
| 5 | Crear temporalmente `src/e.ts` con `export enum E { A }`, correr `npm run typecheck`, borrar `src/e.ts` | falla con error TS1294 |
| 6 | `git status --short` | solo aparecen `package.json`, `package-lock.json`, `tsconfig*.json`, `src/`, `test/`, `bin/` (y `docs/` si seguía sin seguimiento). `dist/` y `node_modules/` no aparecen |

## 3. Cierre
1. Registro en `context/changelog/` (archivo `2026-10`; si no existe, crearlo con el nombre de la norma) con la tabla de archivos y los seis resultados.
2. Actualizar `context/status.md`: mover "Siguiente: INS0001" a Hecho.
3. Reportar: versión de Node, versiones instaladas de `typescript` y `@types/node`, y cualquier diferencia con lo esperado. No arreglar nada fuera de esta lista.
