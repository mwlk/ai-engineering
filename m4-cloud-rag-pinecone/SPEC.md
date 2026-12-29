# M4 · RAG escalable con Pinecone — consigna

Módulo 4: Pinecone, búsqueda híbrida y métricas.

## Qué hay que entregar

`.env`: `PINECONE_API_KEY`, `OPENAI_API_KEY` (o Anthropic), `INDEX_NAME`.

- Script de setup: crea el índice Serverless si no existe (dim 1536 para
  `text-embedding-3-small`, métrica coseno). Usar namespaces.
- Ingesta: dataset técnico (ej. docs de una librería Python),
  `RecursiveCharacterTextSplitter` (~500–800 tokens), batches de 100–200,
  texto original + fuente + página + categoría en metadata.
- `RAGSystem` con `EnsembleRetriever` (`BM25Retriever` + Pinecone) que
  devuelve top-5.
- `evaluate.py`: golden set JSON de 5 preguntas
  (`{"pregunta", "documento_id_esperado"}`), calcula Recall@5 y Precision@5,
  imprime resumen.
- README con pasos para replicar el índice y las métricas obtenidas.

## Rúbrica

| Criterio | Peso |
|---|---|
| Infra Pinecone | 15 |
| Ingesta y metadatos | 25 |
| Recuperador híbrido | 35 |
| Evaluación | 25 |

## Stack

`pinecone`, `langchain-pinecone`, `rank-bm25`, `langchain-community`.

## Checklist de cierre

- [ ] Setup idempotente (no falla si el índice existe)
- [ ] Ingesta en batches con metadata completa
- [ ] Recall@5 y Precision@5 impresos
- [ ] ruff, pyright y pytest en verde (Pinecone mockeado en tests)
