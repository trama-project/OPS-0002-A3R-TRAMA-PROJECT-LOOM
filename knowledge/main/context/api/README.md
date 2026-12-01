# Contratos de API

Contratos exportados (OpenAPI, esquemas) que el agente consulta en vez de adivinar rutas o formas.

- Nombre fijo por grupo: `P-<CODIGO>-AGT-APIS-API#### - <GRUPO>.json`. **Cada exportación sobrescribe
  el mismo archivo**: el número identifica el grupo, no la versión.
- Se exportan del sistema que publica la API; no se editan a mano.
- Si un front y un back comparten la API, compartir esta carpeta (`-Sharing "context\api"`) evita dos
  copias desfasadas.

| Código | Grupo | Cómo se exporta |
|---|---|---|
| API0001 | <grupo> | <comando o URL de la especificación> |
