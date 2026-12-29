# M5 · Agente de razonamiento cíclico con memoria persistente — consigna

Módulo 5: LangGraph, tools y ReAct.

## Qué hay que entregar

- `StateGraph` sobre `MessagesState` (mensajes con reducer `add_messages`).
- Al menos una tool propia con `@tool` y docstring muy descriptivo (simula
  consulta a base de datos o búsqueda técnica), args validados con Pydantic.
- `llm.bind_tools()`, nodo modelo + `ToolNode`, arista `tools_condition`.
  El agente decide solo cuándo usar tools (sin if/else manuales).
- Si la tool falla o devuelve info incompleta, el error vuelve al LLM como
  string y reintenta o pide aclaración.
- Persistencia con `SqliteSaver` (o `AsyncSqliteSaver`) + `thread_id`: debe
  recordar contexto en un segundo mensaje.
- `recursion_limit` definido (ej. 10). Prueba donde la tool se invoca ≥2 veces.
- Traza ReAct guardada como log o `.json` en el repo.
- Repo público, README.

## Rúbrica

| Criterio | Peso |
|---|---|
| Grafo y estado | 30 |
| Tools y multi-paso | 35 |
| SqliteSaver | 20 |
| Calidad del repo | 15 |

## Stack

`langgraph`, `langgraph-checkpoint-sqlite`.

## Checklist de cierre

- [ ] Segundo mensaje con mismo `thread_id` recuerda contexto
- [ ] Caso con ≥2 llamadas a la tool
- [ ] Error de tool vuelve al LLM, no rompe el grafo
- [ ] Traza guardada en el repo
- [ ] ruff, pyright y pytest en verde
