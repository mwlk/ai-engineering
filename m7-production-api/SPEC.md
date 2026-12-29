# M7 · API de producción y monitoreo activo — consigna

Módulo 7: observabilidad, FastAPI y Redis. Parte del código de M6 (copiado).

## Qué hay que entregar

Estructura de referencia:

```
app/
  main.py           # POST /tasks → encola, devuelve job_id; GET /tasks/{id} → estado
  graph.py          # orquestador de M6 + checkpointer Redis (RedisSaver)
  worker.py         # ejecuta en background, estado PENDING/RUNNING/FAILED/DONE en Redis
  observability.py  # init Phoenix (OpenInference) o LangSmith
  hitl.py           # interrupt + POST /tasks/{id}/approve
pyproject.toml + uv.lock
docker-compose.yml  # app + redis (+ phoenix)
.env.example        # REDIS_URL y claves
screenshots/        # capturas del dashboard de trazas
README.md           # cómo levantar Redis + API y probar 5 requests concurrentes
```

- Guardar estado PENDING en Redis **antes** de encolar.
- Excepciones del worker → estado FAILED (si no, el polling queda infinito).
- Nada sync en endpoints.
- HITL: pausa en una acción crítica hasta aprobación.
- Prueba de carga: 5 requests concurrentes, ver trazas y latencia.

## Rúbrica

| Criterio | Peso |
|---|---|
| API async | 30 |
| Redis (cola, estado, checkpointer) | 25 |
| Observabilidad | 20 |
| HITL | 15 |
| Documentación | 10 |

## Stack

`fastapi`, `uvicorn`, `redis`, `arq`, `langgraph-checkpoint-redis`,
`arize-phoenix` + `openinference-instrumentation-langchain` (o `langsmith`).
Docker + docker compose.

## Checklist de cierre

- [ ] `docker compose up` levanta app + redis (+ phoenix)
- [ ] Job fallido queda en FAILED
- [ ] 5 requests concurrentes OK, con trazas
- [ ] Flujo HITL: pausa y `approve` reanuda
- [ ] Capturas en `screenshots/`
- [ ] ruff, pyright y pytest en verde
