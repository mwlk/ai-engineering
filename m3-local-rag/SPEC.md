# M3 · RAG local con ChromaDB — consigna

Módulo 3: embeddings, chunking y ChromaDB.

## Qué hay que entregar

- Carpeta `data/` con 3–4 archivos `.txt`/`.md` de un tema.
- Ingesta: `RecursiveCharacterTextSplitter`, chunks ≥500 tokens con 50 de
  overlap (medidos con `tiktoken`), persistencia en `./vectorstore`.
  Verificar si ya existe antes de reindexar. IDs deterministas (hash del
  contenido) + metadatos (`source`).
- `async def get_rag_response(query: str)`: búsqueda de similitud (top_k 3–5),
  prompt con contexto que obliga a decir "no lo sé" si no está, LLM async,
  salida parseada a modelo Pydantic con texto + referencias
  (`PydanticOutputParser`).
- Dos pruebas: una pregunta con respuesta en los docs y una "trampa" sin
  respuesta (no debe alucinar).

## Rúbrica

| Criterio | Peso |
|---|---|
| Chunking e ingesta | 25 |
| Async y recuperación | 35 |
| Pydantic con fuentes | 20 |
| Pruebas y credenciales | 20 |

## Stack

`chromadb`, `langchain-chroma`, `langchain-text-splitters`, `tiktoken` +
proveedor LLM/embeddings de M2.

## Checklist de cierre

- [ ] Reingesta no duplica chunks (IDs deterministas)
- [ ] Mismo modelo de embeddings para indexar y consultar
- [ ] Pregunta trampa responde "no lo sé"
- [ ] Respuesta incluye fuentes
- [ ] ruff, pyright y pytest en verde
