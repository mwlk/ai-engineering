# M1 · Cliente de LLM robusto y asíncrono — consigna

Módulo 1: conexión y abstracción de LLMs.

## Qué hay que entregar

Repo con:

- `schemas.py`: `ChatMessage` (role, content), `ModelResponse`, config del
  modelo validada (temperature 0–2, max_tokens, etc.).
- `BaseLLMClient` abstracta con `async def generate()`; `OpenAIClient` y
  `AnthropicClient` usando `AsyncOpenAI` / `AsyncAnthropic`.
- Streaming: método que devuelve un generador async de tokens (`async for` +
  `yield`).
- `AsyncLLMManager` que elige proveedor según una variable de configuración.
- Captura de errores de red y rate limit → error controlado, sin crash.
- `main.py`: carga `.env`, pregunta "¿Qué es la entropía?" en modo normal y
  streaming.
- `.env.example`, `README.md`.

## Rúbrica

| Criterio | Peso |
|---|---|
| Abstracción y manager | 35 |
| Streaming | 25 |
| Validación con Pydantic | 20 |
| Resiliencia (errores, rate limit) | 20 |

Aprueba con 70.

## Stack

`openai`, `anthropic`, `pydantic`, `pydantic-settings`, `python-dotenv`.

## Checklist de cierre

- [ ] `uv run main.py` responde en modo normal y streaming
- [ ] Cambiar proveedor solo con variable de entorno
- [ ] Error de red / 429 simulado en test no rompe el programa
- [ ] ruff, pyright y pytest en verde
- [ ] README con instalación, variables, cómo correr y salida de ejemplo
