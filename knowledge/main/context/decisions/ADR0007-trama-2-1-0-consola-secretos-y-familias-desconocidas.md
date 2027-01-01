# ADR0007: Trama 2.1.0: consola, secretos, `mcp :show` y familias desconocidas

- **Estado:** Aceptado (Adolfo, 2026-12-31, al aprobar el plan de la 2.1.0)
- **Fecha:** 2026-12-31

## Contexto

- La 2.0.0 se publicó el 2026-12-31. La 2.1.0 reúne los pendientes P14, P18, P20, P22, P24,
  P25, P28, P30, P32, P33, P34 y P35 de `pending.md`; P21 y P27 solo se documentan.
- Ningún pendiente cambia un formato de archivo: 2.0.0 y 2.1.0 leen los mismos archivos y el
  equipo puede actualizar de uno en uno.
- Ocho piezas en orden, PLN0033 a PLN0040 (cada hilo de pieza escribe su plan): 1 entrada de
  consola (P30, P14); 2 detección de secretos (P28, P25, P24 y documentar P27); 3 entrada
  oculta en los comandos sugeridos (P34); 4 `mcp :show` (P33); 5 SSH o HTTPS (P32);
  6 cabos de `project :migrate` (P18, P20, P22 y documentar P21); 7 familia desconocida
  (P35); 8 cierre.

## Opciones consideradas

1. **Quién puede revelar valores (`mcp :show --reveal`).** Siempre, o solo en un terminal
   real (elegida).
2. **SSH o HTTPS.** Opción por comando sin recordar nada (elegida), en vez de una preferencia
   guardada.
3. **Mensaje multilínea.** `--message-file` (propuesta de Claude, descartada) o seguir
   escribiendo hasta la comilla de cierre (elegida).
4. **Familia desconocida en un proyecto.** Detener (2.0.0) o avisar y seguir leyendo
   (elegida).
5. **Secreto literal en `args` o en la URL.** Escribirlo como hasta ahora o que `:link` omita
   ese servidor (elegida).

## Decisión

- **C1 (P33):** `mcp :show --reveal` solo funciona en un terminal real; se rechaza con
  `--json` y con la salida redirigida o en tubería. La mayoría de los agentes de IA ejecutan
  sin terminal; uno que cree el suyo pasaría.
- **C2 (P32):** `--transport ssh|https` en `project :join` y `repo :fetch`; no se recuerda
  nada. Solo HTTPS, no HTTP sin cifrar.
- **C3 (P14):** se escribe `--message "`, Enter, y se sigue línea a línea hasta la `"` de
  cierre. No hay `--message-file`.
- **C4 (P35):** ante una familia desconocida se avisa y se sigue leyendo, incluido
  `project :link`. Trama nunca sobrescribe, migra ni descarta un archivo que no puede leer
  por completo. `project :migrate` y `loom :push` siguen deteniéndose, y también una versión
  más nueva de una familia conocida (`cherenkov-2`). Riesgo aceptado: una familia futura
  podría conservar la forma y cambiar el significado.
- **C5 (P24):** `:link` omite el servidor con un secreto literal, lo nombra en un aviso y
  retira lo que había escrito para él; `mcp :list` enmascara el valor.

### Resuelto sin consultar

- `cmd.exe` recibe un rechazo claro en lugar de entrada multilínea.
- Trama no reconstruye las comillas que PowerShell 5.1 descarta.
- `--main` y `--knowledge` son excluyentes, igual que `--hide` y `--reveal`.
- `mcp :show` sin nombre no muestra las traducciones por agente.
- El comando sugerido para definir una variable sigue la shell del usuario.
- P35 cubre solo familias desconocidas, no versiones más nuevas.
- Las mejoras de detección (P28, P25) van antes que P24.

## Consecuencias

- Más estricto: `loom :push` y `:link` pueden detener una definición que la 2.0.0 acepta;
  `loom :push` rechaza un mensaje vacío y, en Windows, una comilla sin cerrar.
- Más laxo: una familia desconocida ya no detiene todos los comandos.
- Cambia la salida de texto de `mcp :show`; el JSON solo gana campos.
- La entrada redirigida desde el dispositivo nulo deja de contar como terminal.
- La regla dura 11 cambia (Trama lee el valor de una variable para mostrar su estado o con
  `--reveal`); se actualiza en `AGENTS.md`, la SPEC y `docs/security.md` con la pieza 4.
- La SPEC pasa a 0.12.0 con las piezas.

## Enmiendas

Ninguna.
