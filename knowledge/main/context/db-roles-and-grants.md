<!--
CÓMO LLENAR ESTE ARCHIVO
- Solo si el proyecto administra su propia base de datos. Si no, BÓRRALO.
- Explica qué rol existe, qué puede hacer y con qué sentencia se le concedió. El agente no
  ejecuta esto: lo propone y lo aplicas tú con el usuario administrador.
- Usa placeholders y deja los nombres reales en environment.md, para no duplicarlos.
-->
# Roles y permisos de base de datos

> Los nombres concretos están en `.agents/environment.md`; las contraseñas, solo en el archivo
> de secretos y en variables de entorno.

## Placeholders
| Placeholder | Significado |
|---|---|
| `<DB>` | base de datos del proyecto |
| `<ADMIN>` | rol dueño; ejecuta DDL y migraciones |
| `<APP>` | rol de la aplicación |
| `<AI>` | rol de solo lectura para agentes / MCP |

## Quién puede qué
| Rol | Puede | No puede | Lo usa |
|---|---|---|---|
| <superusuario> | todo | — | Solo tú, para crear base, roles y permisos |
| `<ADMIN>` | <…> | <…> | <herramienta de migraciones> |
| `<APP>` | <…> | <…> | La aplicación |
| `<AI>` | <…> | <…> | El MCP de los agentes |

## Sentencias
```sql
-- <crear rol>
-- <aislar la base>
-- <permisos de la aplicación: existentes y futuros>
-- <permisos de solo lectura>
-- <excepciones por tabla: bitácoras inmutables, tablas internas de herramientas>
```

## Verificación
```
<comandos para listar roles, permisos y privilegios por defecto>
```
<Prueba funcional: conectarse con cada rol y comprobar lo que debe y lo que no debe poder hacer.>

## Reglas para el agente
- <Qué nunca debe proponer: elevar permisos de la app, usar el rol admin en la aplicación…>
- <Qué exige un paso manual previo y obliga a detenerse.>
- Nunca imprimir contraseñas ni abrir el archivo de secretos.
