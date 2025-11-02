# Branching & Environments

## Branches
- `DEV`: integración continua de desarrolladores.
- `QA`: control de calidad; sólo entra por *merge request* desde `DEV`.
- `PROD`: producción; sólo entra por *merge request* desde `QA` con aprobación.

## Reglas
1. Todo commit dispara CI (Jenkins multibranch).
2. Sólo se despliega automáticamente el branch correspondiente a su entorno.
3. Versiona por tags semánticos en `PROD` (e.g., `v1.2.0`).

## Flujo
`feature/*` → PR a `DEV` → Jenkins (build+tests+Sonar) → merge → PR a `QA` → pruebas (Postman/SoapUI) → PR a `PROD` → deploy y smoke.
