# M6 · Orquestador multi-agente especializado — consigna

Módulo 6: sistemas multi-agente.

## Qué hay que entregar

- `state.py`: estado compartido (hereda de `MessagesState`, campos como
  `next_agent`, `task_completed`, registro de qué agente aportó qué). Cada
  agente escribe solo su parte del estado.
- `agents/research_agent.py` (búsqueda: Tavily o búsqueda sobre la vector DB
  de M3/M4) y `agents/analyst_agent.py` (sentimiento, cálculos o validación).
  Cada uno con tools acotadas (`create_react_agent` o prompts propios).
- `graph.py`/`main.py`: nodo Supervisor que rutea con retorno `Literal` en
  aristas condicionales; valida outputs con una rúbrica antes de `END`.
- Condición de parada (contador de pasos) para evitar loops.
- README con diagrama Mermaid (`graph.get_graph().draw_mermaid()`), por qué
  esa topología y cómo maneja conflictos.
- Notebook o video corto demostrando investigador → analista → cierre.

## Rúbrica

| Criterio | Peso |
|---|---|
| Documentación | 20 |
| Grafo y supervisor | 35 |
| Agentes y tools | 25 |
| Estado y validación | 20 |

## Stack

`langgraph`, `tavily-python` (o búsqueda simulada sobre la vector DB).

## Checklist de cierre

- [ ] Supervisor rutea con `Literal`
- [ ] Contador de pasos corta loops
- [ ] Validación antes de `END`
- [ ] Diagrama Mermaid en README
- [ ] Demo investigador → analista → cierre
- [ ] ruff, pyright y pytest en verde
