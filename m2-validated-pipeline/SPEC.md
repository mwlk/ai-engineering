# M2 · Pipeline de procesamiento validado — consigna

Módulo 2: LangChain y LCEL.

## Qué hay que entregar

Extracción de entidades técnicas desde texto libre (log de error o
descripción de arquitectura).

- `schemas.py`: `tecnologias: list[str]` (no vacía), `nivel_de_criticidad`
  (enum baja/media/alta), `resumen_tecnico: str`.
- `chain.py`: `ChatPromptTemplate` (sin f-strings) →
  `prompt | model.with_structured_output(Schema)` con `.with_retry()`.
  Reutilizar la config del cliente de M1 (copiada, no importada).
- `async def process_text(text: str)` con `.ainvoke()` y logs.
- Detectar respuestas cortadas (`finish_reason`).
- Mini-script de prueba (incluir un texto ambiguo).
- README con ejemplo de salida JSON.

## Rúbrica

| Criterio | Peso |
|---|---|
| Esquema y structured output | 30 |
| LCEL y prompt | 30 |
| Async y resiliencia | 25 |
| Estructura y script | 15 |

## Stack

M1 + `langchain-core`, `langchain-openai`, `langchain-anthropic`.

## Checklist de cierre

- [ ] Salida siempre valida contra el esquema
- [ ] Texto ambiguo manejado sin crash
- [ ] Respuesta cortada detectada y logueada
- [ ] ruff, pyright y pytest en verde
- [ ] README con ejemplo JSON
