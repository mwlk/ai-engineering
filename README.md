# AI Engineering — Coderhouse

Workspace del curso **AI Engineering** de Coderhouse: el programa completo,
las consignas de cada entrega, los ejercicios de práctica y las herramientas
para trabajar con agentes. Cada entrega vive en su propio repo de GitHub.

- Cómo se trabaja con agentes en este repo: [`AGENTS.md`](AGENTS.md)
- Estado de cada módulo: [`PROGRESS.md`](PROGRESS.md)
- Consigna de cada entrega: [`specs/`](specs/)

## Arranque rápido (notebook Linux)

```bash
git clone <url-de-este-repo> ~/ai-engineering
cd ~/ai-engineering
claude    # y pedir: "Hacé la sesión de setup del AGENTS.md"
```

O a mano:

```bash
curl -LsSf https://astral.sh/uv/install.sh | sh   # si no está uv
bash scripts/bootstrap.sh                          # herramientas + practice/ (Python 3.12)
bash scripts/new-delivery.sh m1                    # crea deliveries/m1-llm-client (repo propio)
```

Las sesiones de Claude se abren siempre en la raíz del workspace (ver
`AGENTS.md`).

### Herramientas del repo (Claude Code)

- `/tutor explicá <tema>` · `/tutor pista` · `/tutor revisá <archivo>` ·
  `/tutor quiz <mN>`: aprender sin que te escriban la entrega.
- `/test [archivo|comportamiento]`: escribe y corre tests sin llamar APIs
  reales (LLMs, Pinecone, Redis simulados), priorizando lo que evalúa la
  rúbrica.
- `/rubric [mN]`: corrección estricta contra la rúbrica del módulo, con
  puntaje estimado sobre 100 y qué arreglar primero.
- Recomendado: autorizar el MCP `context7` (`/mcp`) para tener la
  documentación al día de LangChain, LangGraph, Pinecone, etc.

## Estructura

```
ai-engineering/          # este repo: práctica + orquestación
  specs/                 # consigna oficial + rúbrica de cada entrega
  practice/m1 … m8/      # ejercicios de clase (un proyecto uv)
  scripts/               # bootstrap.sh, new-delivery.sh
  .claude/               # /tutor, /test, /rubric
  deliveries/            # ignorado: un repo git propio por entrega
```

| Módulo | Consigna | Entrega |
|---|---|---|
| 1 · Conexión y abstracción de LLMs | [`specs/m1.md`](specs/m1.md) | `deliveries/m1-llm-client/` |
| 2 · Orquestación con LangChain | [`specs/m2.md`](specs/m2.md) | `deliveries/m2-validated-pipeline/` |
| 3 · Persistencia y vector DBs | [`specs/m3.md`](specs/m3.md) | `deliveries/m3-local-rag/` |
| 4 · RAG avanzado y Pinecone | [`specs/m4.md`](specs/m4.md) | `deliveries/m4-cloud-rag-pinecone/` |
| 5 · Agentes con LangGraph | [`specs/m5.md`](specs/m5.md) | `deliveries/m5-react-agent/` |
| 6 · Sistemas multi-agente | [`specs/m6.md`](specs/m6.md) | `deliveries/m6-multi-agent-supervisor/` |
| 7 · Observabilidad y despliegue | [`specs/m7.md`](specs/m7.md) | `deliveries/m7-production-api/` |
| 8 · Capstone | [`specs/m8.md`](specs/m8.md) | `deliveries/m8-capstone/` |

Las URLs de los repos de entrega se anotan en [`PROGRESS.md`](PROGRESS.md).

## Sobre el curso

Forma desarrolladores para diseñar y operar sistemas de IA de nivel
producción en Python 3.12. Avanza por capas:

1. clientes de LLM asíncronos;
2. cadenas con LangChain/LCEL;
3. RAG local (ChromaDB) y en la nube (Pinecone);
4. agentes cíclicos con LangGraph y sistemas multi-agente con Supervisor;
5. observabilidad, API con FastAPI + Redis y Human-in-the-loop;
6. un capstone que integra todo.

Tres ejes: **orquestación lógica**, **memoria persistente** (vectorial y
checkpoints) y **despliegue escalable** (async, colas, trazas).

### Requisitos previos

- Python intermedio: POO (clases, herencia), decoradores, tipado básico.
- Saber estructurar un proyecto en módulos; idea de *future*/promesa.
- Disposición para el estilo declarativo de LangChain y la programación
  asíncrona.

### Evaluación

- M1–M7 cierran con una **pre-entrega**; M8 es la **entrega final**.
- Todo se entrega como **código en un repo de GitHub**. Sin PDFs ni informes:
  la documentación va en el `README.md` de la entrega.
- Rúbrica ponderada sobre 100 puntos. **Se aprueba con 70.**

### Principios que atraviesan todo el curso

- Todo I/O (LLMs, bases) es `async`. Nunca clientes sync dentro de
  `async def`; si no hay alternativa, `asyncio.to_thread()`.
- Timeouts y límites de concurrencia desde el día uno (`asyncio.timeout`,
  `asyncio.Semaphore`).
- Pydantic como contrato en entradas, salidas, configuración y tools.
- Mismo modelo de embeddings para indexar y consultar.
- Secretos en `.env`, nunca en el repo; se commitea `.env.example`.
- Medir en vez de ajustar por intuición: métricas de recuperación y trazas.
- Observabilidad activa desde el desarrollo, no recién al desplegar.

---

## Módulo 1 · La interfaz base: conexión y abstracción de LLMs

Construir la capa base para hablar con LLMs con asyncio y los SDKs oficiales.

**Clases**
1. Arquitectura asíncrona con Python 3.12
2. Abstracción de clientes y configuración robusta

**Temas**
- Por qué asyncio en IA: el tiempo se va esperando I/O. Concurrencia
  cooperativa, no paralelismo.
- Corrutinas, event loop, Tasks. `asyncio.run()` como entrada única;
  `get_running_loop()` en vez de `get_event_loop()`.
- `gather(..., return_exceptions=True)`, `TaskGroup`, `asyncio.timeout()`,
  `Semaphore` contra el 429.
- Anti-patrones: async para CPU-bound (usar `multiprocessing`), bloquear el
  loop con `time.sleep`.
- Streaming con generadores async, Time to First Token, entrega por SSE o
  WebSockets.
- Por qué abstraer clientes: acoplamiento, testing/mocking, SDKs
  inconsistentes (`choices[0].message` vs `content[0].text`).
- Factory Pattern para elegir proveedor en runtime. Pydantic con `SecretStr`.

**Entrega:** cliente LLM async unificado (OpenAI + Anthropic) con streaming,
manager y resiliencia. → [`SPEC`](specs/m1.md)

## Módulo 2 · Encadenamiento lógico: orquestación con LangChain

Cadenas predecibles con LangChain y LCEL.

**Clases**
1. Arquitectura de cadenas con LCEL y runnables
2. Validación estructurada y resiliencia en cadenas

**Temas**
- LCEL: composición con `|`, con async, streaming, paralelismo y tracing.
- Protocolo Runnable: `invoke`/`ainvoke`, `batch`/`abatch`,
  `stream`/`astream`.
- `PromptTemplate | ChatModel | OutputParser`;
  `ChatPromptTemplate.from_messages`.
- `RunnablePassthrough`, lambdas como Runnables, `RunnableParallel` (tarda
  lo que la rama más lenta), `abatch`.
- Errores comunes: string donde va dict, olvidar `StrOutputParser`.
- Salidas estructuradas: validación sintáctica, estructural y semántica;
  `with_structured_output()` (tool calling o JSON mode).
- Resiliencia: errores transitorios vs de formato, retries con backoff,
  fallbacks a otro modelo, no reintentar errores permanentes, no confiar en
  `json.loads`.

**Entrega:** pipeline que extrae entidades técnicas de texto libre con
salida validada. → [`SPEC`](specs/m2.md)

## Módulo 3 · Persistencia de datos y vector DBs

Memoria de largo plazo con RAG básico y una base vectorial local.

**Clases**
1. Embeddings y similitud
2. Estrategias de chunking y preprocesamiento
3. Persistencia local con ChromaDB: CRUD

**Temas**
- Búsqueda por keywords vs semántica.
- Embeddings densos (1536–3072 dims); estáticos (Word2Vec, GloVe) vs
  contextuales (BERT, Ada, Voyage). `text-embedding-3-small` = 1536 dims.
- Similitud coseno (estándar en RAG), L2, producto punto.
- Usos: búsqueda semántica, deduplicación, clasificación zero-shot.
- Trampas: negación, límite de tokens, nunca mezclar modelos, domain shift.
- Preprocesamiento: limpiar headers/footers, saltos y basura.
- Chunking: tamaño fijo, Recursive Character Splitting, overlap; medir en
  tokens con `tiktoken`.
- ChromaDB persistente: `upsert`, `get()`, `query()`, update, delete.
  Metadatos para filtrar y citar. IDs deterministas por hash.

**Entrega:** RAG local con ingesta idempotente, grounding ("No lo sé") y
fuentes. → [`SPEC`](specs/m3.md)

## Módulo 4 · Escalabilidad documental: RAG avanzado y Pinecone

Escala y precisión de recuperación con Pinecone y técnicas avanzadas.

**Clases**
1. Pinecone Serverless: persistencia vectorial en la nube
2. Ingesta masiva y metadatos avanzados
3. Métricas y recuperación híbrida

**Temas**
- Pinecone Serverless: cómputo y almacenamiento separados, autoescala.
- Index (dimensión y métrica = modelo de embeddings), namespaces
  (multi-tenancy, entornos), metadatos JSON.
- Batch upsert de 100–200 vectores. Filtros `$eq`, `$in` por tenant,
  fecha, categoría. Riesgo de schema drift.
- Métricas: Precision, Recall, Recall@k, F1.
- Búsqueda híbrida: BM25 (nombres, códigos de error) + embeddings.
- Reciprocal Rank Fusion (no sumar scores crudos). Re-ranking con
  cross-encoders sobre el top-k.

**Entrega:** RAG en Pinecone con recuperador híbrido y evaluación
Recall@5/Precision@5. → [`SPEC`](specs/m4.md)

## Módulo 5 · Razonamiento autónomo: agentes con LangGraph

Agentes que razonan en ciclos y usan herramientas.

**Clases**
1. Arquitectura de grafos: nodos, aristas y estado
2. Tool calling con LangChain
3. Ciclos ReAct y checkpoints

**Temas**
- De DAGs a grafos con ciclos y estado.
- State (`TypedDict`/`MessagesState`), actualizaciones parciales, reducer
  `add_messages` con `Annotated`.
- Nodos chicos y de una responsabilidad; `add_edge`,
  `add_conditional_edges`, `START`/`END`, `compile()`.
- No meter clientes en el estado. Ejemplos: retry con escalado a humano,
  bucle escritor ↔ crítico con freno.
- Tool calling: el modelo pide, la app ejecuta. Contrato: nombre,
  descripción, esquemas. `@tool` + `args_schema` Pydantic. Mínimo
  privilegio, nada de SQL crudo del LLM. Errores vuelven al LLM como string.
- ReAct: Reason → Act → Observe. `ToolNode`, `tools_condition`,
  `bind_tools()`, `recursion_limit`.
- Checkpointers (SQLite, Redis, memoria): snapshot por nodo, `thread_id`,
  time travel, HITL. Resumir el estado cuando crece.

**Entrega:** agente ReAct con tool propia y memoria persistente en SQLite.
→ [`SPEC`](specs/m5.md)

## Módulo 6 · Sistemas multi-agente

Agentes que colaboran y se especializan.

**Clases**
1. Topologías: colaboración vs jerarquía
2. Patrón Supervisor para delegación dinámica
3. Estado compartido y comunicación asíncrona

**Temas**
- Topología = autoridad, distribución del estado, canales.
- Jerarquía (Supervisor): control y modularidad; cuello de botella.
  Para workflows deterministas y seguridad crítica.
- Peer-to-peer (Blackboard, coreografía): resiliencia y paralelismo;
  riesgo de caos y bucles. Para problemas exploratorios.
- Anti-patrones: supervisor todólogo, sin contratos de interfaz, bucle
  crítico ↔ refinador sin contador.
- Supervisor en LangGraph: analiza estado, rutea, valida. Modelo caro para
  supervisar, livianos para especialistas.
- Aislamiento de escritura por agente, validación Pydantic antes de
  escribir, consistencia eventual. Nada de estado global mutable.

**Entrega:** supervisor que coordina investigador y analista con parada y
validación. → [`SPEC`](specs/m6.md)

## Módulo 7 · Producción y robustez: observabilidad, costos y despliegue

Observabilidad, control de costos y despliegue asíncrono.

**Clases**
1. Observabilidad y trazado: Arize Phoenix y LangSmith
2. Escalabilidad asíncrona con FastAPI y Redis

**Temas**
- "Éxito silencioso": 200 OK con alucinaciones o tools ignoradas.
- Trace, Span, Run. Spans para aislar cuellos de botella.
- Phoenix: open source, local-first, OpenInference sobre OpenTelemetry,
  `localhost:6006`. LangSmith: plug-and-play con LCEL/LangGraph, datasets,
  Prompt Hub.
- Latencia por percentiles (p50/p95/p99). Costo por tokens.
- Evals / LLM-as-a-Judge: Faithfulness, Answer Relevance, Context
  Precision. Muchas veces el problema es el recall, no el prompt.
- Procesamiento desacoplado: FastAPI devuelve Job ID, Redis como broker,
  worker ejecuta el grafo, cliente hace polling. Los agentes tardan
  30–120 s.
- Errores: IA dentro del endpoint, no guardar PENDING antes de encolar,
  llamadas sync en endpoints, no marcar FAILED.
- Human-in-the-loop antes de acciones críticas.

**Entrega:** API FastAPI + Redis sobre el orquestador de M6, con trazas y
HITL. → [`SPEC`](specs/m7.md)

## Módulo 8 · Capstone

Integrar RAG (M3/M4), Supervisor (M6) y API/Redis/trazas (M7) en un sistema
que resuelva una tarea compleja con conocimiento específico, razonamiento
multi-paso, API documentada y trazabilidad completa. Se levanta con un solo
comando. No pide CI/CD ni nube. → [`SPEC`](specs/m8.md)

---

## Material complementario

- **Glosario:** Asyncio, RAG, LCEL, Vector Database, LangGraph, Tool
  Calling, Observabilidad, Agentic Workflow, Chunking, Re-ranking.
- **Profundización:** event loop vs threading y el GIL; re-rankers,
  Parent Document Retrieval, chunks small-to-big; grafos vs cadenas y
  checkpoints para procesos largos.
- **Regla práctica:** flujo lineal o árbol de decisión fijo → LCEL (M2).
  La IA razona en ciclo, usa tools y se corrige → LangGraph (M5).
- **ChromaDB antes que Pinecone:** prototipo y tests locales sin costo;
  Pinecone cuando hace falta escala y alta disponibilidad.

## Desarrollo

Desde la carpeta de cada módulo:

```bash
uv run ruff check . && uv run ruff format --check .
uv run pyright
uv run pytest
```
