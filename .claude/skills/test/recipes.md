# Recetas de testing por capa

Ejemplos de referencia, no código a copiar ciego: adaptá nombres al módulo.
Escritas contra las APIs vigentes a fines de 2026; si algo no existe en la
versión instalada, verificá con `context7` o el código del paquete en
`.venv/`.

Principio común: **inyectar dependencias**. Clientes SDK, modelos,
retrievers, checkpointers y Redis entran por parámetro o factory, así el
test pasa una versión falsa sin `patch` frágiles.

## Config

`pyproject.toml` del módulo (el bootstrap ya la agrega):

```toml
[tool.pytest.ini_options]
testpaths = ["tests"]
asyncio_mode = "auto"
asyncio_default_fixture_loop_scope = "function"
markers = ["integration: calls real external APIs (costs credits)"]
addopts = "-m 'not integration'"
```

Correr los de integración a mano: `uv run pytest -m integration`.

Settings con claves falsas (nunca leer el `.env` real en tests):

```python
@pytest.fixture
def settings(monkeypatch: pytest.MonkeyPatch) -> Settings:
    monkeypatch.setenv("OPENAI_API_KEY", "sk-test")
    monkeypatch.setenv("LLM_PROVIDER", "openai")
    return Settings(_env_file=None)
```

## M1 · Clientes LLM (OpenAI / Anthropic)

Inyectar el cliente SDK y reemplazar el método con `AsyncMock`:

```python
from types import SimpleNamespace
from unittest.mock import AsyncMock, MagicMock

import httpx
import openai

def openai_completion(text: str) -> SimpleNamespace:
    msg = SimpleNamespace(content=text, role="assistant")
    return SimpleNamespace(
        choices=[SimpleNamespace(message=msg, finish_reason="stop")],
        usage=SimpleNamespace(prompt_tokens=5, completion_tokens=3),
        model="gpt-test",
    )

async def test_generate_ok() -> None:
    sdk = MagicMock()
    sdk.chat.completions.create = AsyncMock(return_value=openai_completion("hola"))
    client = OpenAIClient(sdk=sdk, config=cfg)
    resp = await client.generate([ChatMessage(role="user", content="hi")])
    assert resp.content == "hola"
```

Errores del SDK (los constructores piden `request`/`response` de httpx):

```python
REQ = httpx.Request("POST", "https://api.openai.com/v1/chat/completions")
RATE_LIMIT = openai.RateLimitError(
    "rate limited", response=httpx.Response(429, request=REQ), body=None
)
CONN_ERROR = openai.APIConnectionError(request=REQ)

async def test_rate_limit_is_controlled() -> None:
    sdk = MagicMock()
    sdk.chat.completions.create = AsyncMock(side_effect=RATE_LIMIT)
    resp = await OpenAIClient(sdk=sdk, config=cfg).generate(msgs)
    assert resp.error is not None          # error estructurado, sin excepción
```

Anthropic: mismo patrón con `anthropic.RateLimitError`,
`anthropic.APIConnectionError` y `sdk.messages.create`; la respuesta tiene
`content=[SimpleNamespace(type="text", text="hola")]` y `stop_reason`.

Reintentos: `AsyncMock(side_effect=[RATE_LIMIT, openai_completion("ok")])` y
assert `sdk.chat.completions.create.await_count == 2`. Parchear el backoff a
0 (parámetro o `monkeypatch`) para no dormir.

Streaming: el SDK devuelve un iterable async de chunks.

```python
async def fake_stream(*_: object, **__: object):
    async def gen():
        for tok in ["Ho", "la"]:
            delta = SimpleNamespace(content=tok)
            yield SimpleNamespace(choices=[SimpleNamespace(delta=delta)])
    return gen()

sdk.chat.completions.create = AsyncMock(side_effect=fake_stream)
tokens = [t async for t in client.stream(msgs)]
assert "".join(tokens) == "Hola"
```

Timeout (milisegundos, nunca segundos):

```python
async def slow(*_: object, **__: object) -> None:
    await asyncio.sleep(1)

sdk.chat.completions.create = AsyncMock(side_effect=slow)
client = OpenAIClient(sdk=sdk, config=cfg.model_copy(update={"timeout_s": 0.01}))
```

Semáforo: un fake que cuenta concurrencia máxima.

```python
active = peak = 0
async def tracked(*_: object, **__: object):
    nonlocal active, peak
    active += 1; peak = max(peak, active)
    await asyncio.sleep(0.01)
    active -= 1
    return openai_completion("ok")
# lanzar 10 con gather y assert peak <= límite del semáforo
```

Manager: con `LLM_PROVIDER=anthropic` devuelve `AnthropicClient`; con valor
inválido, error de validación de Pydantic.

## M2 · Cadenas LCEL

Modelos falsos de `langchain-core` (sin dependencias nuevas):

```python
from langchain_core.language_models.fake_chat_models import (
    FakeListChatModel, GenericFakeChatModel,
)
from langchain_core.messages import AIMessage

model = GenericFakeChatModel(messages=iter([AIMessage(content="texto")]))
```

Los modelos falsos **no soportan** `with_structured_output`. Construir la
cadena con una factory que recibe el runnable estructurado y en el test
pasar un `RunnableLambda`:

```python
from langchain_core.runnables import RunnableLambda

def build_chain(structured_model: Runnable) -> Runnable:
    return PROMPT | structured_model

fake = RunnableLambda(lambda _: Extraction(
    tecnologias=["redis"], nivel_de_criticidad="alta", resumen_tecnico="…"
))
out = await build_chain(fake).ainvoke({"text": "log…"})
```

Qué cubrir:
- el esquema rechaza `tecnologias=[]` y criticidad fuera del enum
  (`pytest.raises(ValidationError)`), sin LLM;
- el prompt renderiza las variables: `PROMPT.format_messages(text="x")`;
- `.with_retry()`: fake que falla una vez y después responde
  (`RunnableLambda` con contador);
- respuesta cortada: un `AIMessage` con
  `response_metadata={"finish_reason": "length"}` dispara el log/error
  (`caplog`).

## M3 · RAG local (ChromaDB)

Embeddings deterministas + Chroma en `tmp_path`:

```python
from langchain_core.embeddings import DeterministicFakeEmbedding
from langchain_chroma import Chroma

@pytest.fixture
def store(tmp_path: Path) -> Chroma:
    return Chroma(
        collection_name="test",
        embedding_function=DeterministicFakeEmbedding(size=64),
        persist_directory=str(tmp_path / "vectorstore"),
    )
```

Qué cubrir:
- chunking: tamaño ≥500 tokens y overlap medidos con `tiktoken`, sobre un
  texto sintético largo;
- IDs deterministas: ingestar dos veces y assert misma cantidad de
  documentos (`len(store.get()["ids"])`);
- "ya existe, no reindexa": segunda ingesta no llama a embeddings (fake
  embedding envuelto con contador);
- metadatos `source` presentes;
- pregunta trampa: retriever sin contexto relevante + modelo falso; assert
  que el prompt enviado contiene la instrucción de "No lo sé" y que la
  salida parseada tiene `referencias == []`;
- parser Pydantic: texto JSON válido e inválido contra el
  `PydanticOutputParser`.

La calidad real de recuperación con embeddings reales va como
`@pytest.mark.integration`.

## M4 · Pinecone + híbrida + métricas

- **Métricas** (lo más importante y lo más fácil): funciones puras.
  Casos a mano: todos aciertan, ninguno, uno en posición 5, duplicados.
  `recall_at_k(["a","b"], expected="b", k=5) == 1.0`.
- **Setup del índice:** cliente `Pinecone` inyectado como `MagicMock`; si el
  índice existe no llama `create_index`; si no existe lo llama con
  `dimension=1536` y `metric="cosine"` (`assert_called_once_with`).
- **Ingesta en batches:** 450 chunks con batch 200 → 3 llamadas a `upsert`
  (o `add_documents`), metadata completa en cada vector.
- **Híbrido:** usar Chroma en memoria + `DeterministicFakeEmbedding` como
  reemplazo del vectorstore de Pinecone (ambos son `VectorStore`) y
  `BM25Retriever.from_documents(docs)`. Caso clave: una query con un código
  de error exacto (`ERR_4021`) que BM25 encuentra; assert que aparece en el
  top-5 del `EnsembleRetriever`.

## M5 · Grafo ReAct (LangGraph)

Modelo falso con tool calls. `GenericFakeChatModel` no implementa
`bind_tools`, así que se lo agrega:

```python
from langchain_core.messages import AIMessage

class FakeToolModel(GenericFakeChatModel):
    def bind_tools(self, tools, **kwargs):  # type: ignore[override]
        return self

def tool_call(name: str, args: dict, call_id: str) -> AIMessage:
    return AIMessage(content="", tool_calls=[{"name": name, "args": args, "id": call_id}])

model = FakeToolModel(messages=iter([
    tool_call("search_docs", {"query": "redis"}, "c1"),
    tool_call("search_docs", {"query": "redis ttl"}, "c2"),
    AIMessage(content="respuesta final"),
]))
```

Checkpointer en memoria y config:

```python
from langgraph.checkpoint.memory import InMemorySaver

graph = build_graph(model=model, checkpointer=InMemorySaver())
config = {"configurable": {"thread_id": "t1"}, "recursion_limit": 10}
result = await graph.ainvoke({"messages": [("user", "…")]}, config)
tool_msgs = [m for m in result["messages"] if m.type == "tool"]
assert len(tool_msgs) == 2
```

Qué cubrir:
- ≥2 invocaciones de la tool (arriba);
- la tool que falla devuelve el error como `ToolMessage` y el grafo sigue
  (tool fake que levanta excepción; assert contenido del `ToolMessage`);
- memoria: segundo `ainvoke` con el mismo `thread_id` ve los mensajes
  previos; con otro `thread_id`, no;
- persistencia real en SQLite:
  ```python
  from langgraph.checkpoint.sqlite.aio import AsyncSqliteSaver

  async with AsyncSqliteSaver.from_conn_string(str(tmp_path / "cp.sqlite")) as saver:
      ...
  ```
  reabrir el archivo con un saver nuevo y verificar que el estado sigue;
- `recursion_limit`: modelo que pide tools infinitamente →
  `pytest.raises(GraphRecursionError)` (`from langgraph.errors import
  GraphRecursionError`);
- args de la tool validados: `tool.ainvoke({"query": ""})` con args
  inválidos falla con error de validación.

## M6 · Supervisor multi-agente

- **Función de ruteo pura:** testear directo con dicts de estado; cada
  rama del `Literal` cubierta, incluido `END`.
- **Contador de pasos:** estado con `steps == max_steps` rutea a `END`.
- **Validación antes de END:** salida que no cumple la rúbrica vuelve al
  agente o marca `task_completed=False`.
- **Aislamiento de escritura:** cada nodo devuelve solo sus claves
  (`set(update) <= {"messages", "research_notes"}`).
- **Flujo completo:** agentes con `FakeToolModel` y supervisor con
  `RunnableLambda` que devuelve la decisión; assert del orden
  investigador → analista → fin en el registro de aportes.

## M7 / M8 · FastAPI, worker, Redis, HITL

Cliente HTTP async contra la app, sin levantar servidor:

```python
from httpx import ASGITransport, AsyncClient

@pytest.fixture
async def client(fake_redis) -> AsyncIterator[AsyncClient]:
    app.dependency_overrides[get_redis] = lambda: fake_redis
    async with AsyncClient(transport=ASGITransport(app=app), base_url="http://test") as c:
        yield c
    app.dependency_overrides.clear()
```

`httpx` suele venir con otras dependencias; si no está, preguntar antes de
agregarlo como dev.

Redis — dos opciones, **preguntar cuál** antes de agregar nada:
1. `fakeredis` (dev, rápido): `fakeredis.FakeAsyncRedis()`.
2. Redis real en Docker (`docker compose up -d redis`) con tests marcados
   `@pytest.mark.integration`.

Qué cubrir:
- `POST /tasks` guarda `PENDING` **antes** de encolar: encolador fake que
  lee Redis en el momento de encolar y assert que el estado ya existe;
- `GET /tasks/{id}` inexistente → 404; existente → estado;
- worker: llamar la función del job directo
  (`await run_task({"redis": fake_redis}, job_id, payload)`) con un grafo
  fake que levanta excepción → estado `FAILED` con el error guardado;
- worker feliz: `RUNNING` → `DONE` con resultado;
- HITL con `InMemorySaver`:
  ```python
  from langgraph.types import Command

  await graph.ainvoke(inputs, config)                 # se detiene en interrupt()
  snapshot = await graph.aget_state(config)
  assert snapshot.next                                # quedó pausado
  await graph.ainvoke(Command(resume="approved"), config)
  ```
  y el endpoint `POST /tasks/{id}/approve` dispara la reanudación;
- 5 requests concurrentes: `asyncio.gather` de 5 `client.post` → 5
  `job_id` distintos, todos `PENDING`.

Observabilidad: no testear Phoenix/LangSmith; solo que `init_tracing()` no
rompe sin las variables de entorno (o que se saltea con un log).
