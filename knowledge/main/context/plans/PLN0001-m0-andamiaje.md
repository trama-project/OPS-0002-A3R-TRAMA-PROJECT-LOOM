# PLN0001 — M0: andamiaje, diccionarios, detección de instancia y CI

> **Estado:** reemplazado (2026-11-29) por PLN0002. Autor: Claude (diseño). Ejecuta: OpenCode, por tandas.
> Prerrequisito: INS0001 cerrada (existen `package.json`, `tsconfig*.json`, `src/hola.ts`, `src/cli/principal.ts`, `test/hola.test.ts`, `bin/trama.js`).
> Cada tanda cierra con `npm run typecheck` y `npm test` en verde, revisión del usuario y registro (changelog del mes y `status.md`). Al cerrar una tanda se detiene y se espera aprobación. Si algo del código contradice el plan, se detiene y se consulta. No hay commit ni push por parte del agente.

## 1. Objetivo y alcance
| Incluye | No incluye |
|---|---|
| Andamiaje TypeScript y scripts | `init`, manifiesto, registro global (M1) |
| Diccionarios `es` y `en` y función de traducción | Clonar repos, enlaces, `doctor` (M2) |
| Selección de idioma (`--idioma`, `TRAMA_IDIOMA`, `es`) | Config global en disco (llega con M1; aquí solo se lee si existe un archivo, sin crearlo) |
| Detección de instancia hacia arriba desde el cwd (`trama.json`) y `--instancia` | Publicar en npm |
| CLI mínimo: `--version`, `--ayuda`, comando desconocido | Skills, actualizar, exportar |
| CI en ubuntu y windows | |

## 2. Lugar en la arquitectura
Ver `context/architecture.md`. `nucleo` es puro y testeable; `cli` es el único que imprime y que fija el código de salida.

## 3. Estructura
| Ruta | Pieza |
|---|---|
| `src/i18n/es.ts`, `src/i18n/en.ts` | Diccionarios `Record<string,string>` con `{param}` |
| `src/i18n/indice.ts` | `traducir(clave, params?)`, `resolverIdioma(...)` |
| `src/nucleo/errores.ts` | `ErrorTrama { codigo, clave, params }` |
| `src/nucleo/instancia.ts` | `localizarInstancia(cwd, override?)` |
| `src/cli/principal.ts` | Despacho y salida |
| `test/*.test.ts` | Un archivo por módulo |
| `.github/workflows/ci.yml` | CI |
| `.nvmrc` | `22` |

## 4. Decisiones (cerradas)
| Tema | Decisión |
|---|---|
| Código de error | Cadena estable `E_<AREA>_<CAUSA>` (por ejemplo `E_INSTANCIA_NO_ENCONTRADA`); la clave de diccionario es `error.<codigo en minúsculas con puntos>` o la que fije el plan de la tanda |
| Salida | Éxito 0; error de uso 2; otro error 1 |
| Argumentos | `node:util` `parseArgs`; sin librerías |
| Idioma inválido | Se ignora y se pasa al siguiente origen; no es error |
| Diccionarios | Mismo conjunto de claves en `es` y `en`; una prueba lo exige |

## 5. Contratos
- `traducir("clave.x", {n: 3})` devuelve el texto con `{n}` sustituido; si la clave falta en el idioma activo usa `es`; si falta en `es` devuelve la propia clave (nunca lanza).
- `localizarInstancia(cwd, override?)` devuelve `{ raiz: string }` o lanza `ErrorTrama`. Sube desde `cwd` hasta la raíz del sistema buscando un archivo `trama.json`; gana el más cercano. Con `override`, valida que esa carpeta contenga `trama.json`.

## 6. Tandas
### T1 — Limpieza y scripts
- Quitar `src/hola.ts` y `test/hola.test.ts`; `principal.ts` queda como esqueleto. Agregar `.nvmrc`.
- Verificación: typecheck y test (sin pruebas todavía: aceptar "0 tests"); `npm run dev` no falla.

### T2 — i18n
- Crear `src/i18n/*` con claves: `cli.version`, `cli.ayuda`, `cli.comando_desconocido`, `error.instancia_no_encontrada`, `error.instancia_invalida`.
- Pruebas: sustitución de parámetros, fallback a `es`, clave inexistente, paridad de claves `es`/`en`, prioridad de `resolverIdioma` (flag > env > por defecto).
- Verificación: typecheck y test en verde.

### T3 — Errores y detección de instancia
- Crear `src/nucleo/errores.ts` y `instancia.ts`.
- Pruebas con carpetas temporales (`node:fs` + `os.tmpdir`): encuentra en el cwd, encuentra en un ancestro, gana la más cercana, no encuentra, `override` válido e inválido. Sin depender de separadores de ruta propios de un sistema: usar `node:path`.
- Verificación: typecheck y test en verde.

### T4 — CLI mínimo
- `trama --version` imprime la versión de `package.json`; `--ayuda` imprime el texto traducido; comando desconocido imprime el error traducido y sale con 2; `--idioma en|es` cambia el idioma.
- Pruebas ejecutando el CLI con `execFile(process.execPath, [...])`, comparando salida con `traducir(...)` (no con texto fijo).
- Verificación: typecheck, test, `npm run build` y `node bin/trama.js --version`.

### T5 — CI
- `.github/workflows/ci.yml`: disparadores `push` y `pull_request`; matriz `os: [ubuntu-latest, windows-latest]` y `node: [22, 24]`; pasos `actions/checkout`, `actions/setup-node`, `npm ci`, `npm run typecheck`, `npm test`, `npm run build`, `node bin/trama.js --version`. Permisos mínimos (`contents: read`).
- Verificación: el archivo es YAML válido. El resultado real en verde lo confirma el usuario tras subirlo.

### T6 — Cierre de M0
- Revisar que no queden `<PLACEHOLDER>` ni textos sueltos fuera de `src/i18n/`.
- Proponer (sin crear) el borrador de ADR0001: "TypeScript sin transpilación en desarrollo, JS compilado en publicación". Esperar aprobación.
- Registro final, `status.md` y marcar el plan como cerrado con nota fechada.

## 7. Registro
| Fecha | Tanda | Resultado |
|---|---|---|

## Nota (2026-11-29)
Reemplazado por **PLN0002 — M0: pruebas técnicas (spikes) y andamiaje en Go**. La SPEC 0.2 cambió el stack de TypeScript a Go (D-48 en `documents/formulation/FORMULACION.md`). Este plan no se ejecutó.
