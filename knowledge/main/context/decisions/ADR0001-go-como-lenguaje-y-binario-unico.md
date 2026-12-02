# ADR0001: Go como lenguaje y binario único

- **Estado:** Aceptado
- **Fecha:** 2026-11-29

## Contexto
La formulación (D-28, D-29) exige una herramienta sencilla de instalar, sin runtime propio, que funcione en Linux y Windows 10/11. El primer andamiaje era TypeScript sobre Node (PLN0001), que obliga a tener Node instalado. M0 necesitaba además un binario único que reciba argumentos con el marcador `:` sin que los shells los alteren, y que se compile para las cuatro plataformas objetivo desde una sola máquina. El desarrollo se hace con agentes (vibecoding): Adolfo interviene en idea, flujo y arquitectura, no escribe el código.

## Opciones consideradas
1. **TypeScript/Node:** ecosistema conocido y andamiaje ya hecho, pero exige Node para ejecutar; el binario único (Bun/Deno compile) es pesado.
2. **Go:** binario estático pequeño, compilación cruzada trivial desde una máquina, lenguaje pequeño y fácil de auditar; obliga a escribir a mano el parser de la CLI y la i18n.
3. **Rust:** binario robusto y rápido, pero con más iteraciones del agente contra el compilador y código más difícil de auditar para quien supervisa.
4. **C#:** el más cercano a Java (fácil de leer para Adolfo), pero Native AOT no compila entre sistemas operativos (hay que construir en cada SO) y un binario de Linux solo corre en esa versión de glibc o posteriores; impone además trimming y prohíbe carga dinámica.
5. **Java:** descartado por Adolfo (exige JVM o GraalVM native-image).
6. **Python:** exige runtime y empaquetado adicional.

## Decisión
Go (1.27.4 en M0), solo biblioteca estándar, un binario `trama` compilado con `CGO_ENABLED=0` para `windows/amd64`, `windows/arm64`, `linux/amd64` y `linux/arm64`. La versión se inyecta con `-ldflags "-X …/internal/version.Version=…"`.

## Consecuencias
- **Se gana:** distribución en un solo archivo (la única dependencia de ejecución es git), compilación cruzada desde una máquina, `gofmt`/`vet`/`test` reproducibles en CI.
- **Se paga:** parser de CLI e i18n propios (hechos en M0); ninguna dependencia externa sin consultarlo; el checkout de Windows necesita `.gitattributes` con `eol=lf` para que `gofmt` pase.
- **Pendiente:** pipeline de Releases y scripts de instalación (M7).
- **Evidencia:** PLN0002 T1–T6; CI verde en Ubuntu y Windows; `documents/spikes/M0-RESULTADOS.md` (S1 10/10: el binario recibe `:` intacto en bash, zsh, pwsh, cmd y Git Bash).
