# context/ — Conocimiento del proyecto

Estos archivos **no se cargan siempre**: `AGENTS.md` los indexa y el agente lee el que necesita.
Desde el repo de código esta carpeta se ve como `../../loom/knowledge/main/context/`.
Alguno puede ser un enlace compartido con otra instancia: ver `agents-layer.md`, sección "Compartido".

| Archivo | Qué contiene | Quién lo actualiza |
|---|---|---|
| `environment.md` | Nombres, rutas, credenciales por nombre, comandos | Tú, cuando cambie el entorno |
| `project.md` | Negocio, alcance, restricciones del encargo, glosario | Tú, al inicio y en cada cambio de alcance |
| `architecture.md` | Módulos, capas, modelo de datos y reglas que valida la aplicación | Tú, en cada decisión estructural |
| `conventions.md` | Estilo de código, API, migraciones, git | Tú |
| `status.md` | Hecho / en curso / pendiente / bloqueos | El agente al cerrar tareas; tú revisas |
| `agents-layer.md` | Cómo está montada esta capa: enlaces, compartido, MCP, skills, normas de nombres | Tú, al cambiar la configuración |
| `db-roles-and-grants.md` | Roles de base de datos y cómo se conceden permisos | Tú. **Bórralo si este repo no administra BD** |
| `decisions/` | Un ADR por decisión, con enmiendas `[V<n>]` | Tú o el agente con `/cmd_create_new_adr` |
| `plans/` | Planes de trabajo (`PLN`) e instrucciones para agentes (`INS`) | Quien planifica; el ejecutor solo anota |
| `changelog/` | Registro de cambios, un archivo por mes | El agente al cerrar cada tarea |
| `audits/` | Auditorías de contexto o de código (solo reporte) | Quien audita |
| `api/` | Contratos exportados (OpenAPI…). Se sobrescriben en cada exportación | La exportación |

## Qué SÍ escribir
- Lo que no se deduce leyendo el código: reglas que se validan en la aplicación, restricciones
  del contrato o del cliente, motivos de una decisión.
- Nombres exactos y rutas, para que el agente no adivine.
- Lo que ya salió mal una vez.

## Qué NO escribir
- Documentación que duplique el código (listas de endpoints, campos de una tabla).
- Valores de credenciales, tokens o cadenas de conexión completas.
- Texto largo sin estructura: si no cabe en una tabla o una lista, probablemente sobra.
