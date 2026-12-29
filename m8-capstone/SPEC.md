# M8 · Capstone: sistema Intelligence de grado de producción — consigna

Módulo 8: proyecto integrador.

## Qué hay que entregar

Integrar M3/M4 (RAG) + M6 (supervisor) + M7 (API, Redis, trazas) en un solo
repo (copiando y refactorizando, no importando de otras carpetas):

- Todo async; checkpointer de LangGraph para no perder conversaciones al
  reiniciar; Pydantic en entradas/salidas de API y tools.
- Sin hard-coding (índices, modelos → variables de entorno).
- Nada de `requests` dentro de `async def` (usar `httpx` o SDKs async).
- ≥5 pruebas con trazas visibles en Phoenix o LangSmith.
- README con diagrama del grafo y decisiones de arquitectura.
- Se levanta con un solo comando (`docker compose up` o `run.sh`).
- No se pide CI/CD ni nube.

## Rúbrica

| Criterio | Peso |
|---|---|
| Arquitectura | 30 |
| Async y validación | 25 |
| Persistencia y observabilidad | 20 |
| Documentación y despliegue | 15 |
| Entorno y estándares | 10 |

## Stack

Unión de M3/M4, M6 y M7 + `httpx` si hace falta. `docker-compose.yml` con
app, worker, redis, phoenix.

## Checklist de cierre

- [ ] Un solo comando levanta todo
- [ ] Reinicio no pierde conversaciones
- [ ] ≥5 pruebas con trazas visibles
- [ ] Sin valores hard-codeados
- [ ] README con diagrama y decisiones
- [ ] ruff, pyright y pytest en verde
