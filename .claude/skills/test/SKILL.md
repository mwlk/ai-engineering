---
name: test
description: Escribe y corre tests de un módulo del curso sin llamar APIs reales, con recetas por capa (clientes LLM, LCEL, RAG, LangGraph, FastAPI, Redis). Usar cuando el usuario pide tests, cobertura de un comportamiento de la rúbrica, o mockear LLMs/vector DBs/Redis.
argument-hint: "[archivo | función | comportamiento] (opcional; por defecto, lo que pide la rúbrica del módulo en curso)"
---

# /test

Escribe tests para la entrega en curso (`deliveries/<carpeta>/`, ver tabla en
`AGENTS.md`) o para `practice/`, los corre y muestra el
resultado real. Las recetas por capa están en `recipes.md`, en esta misma
carpeta: leé **solo la sección** de la capa que vas a testear.

## Reglas

- **Ningún test llama APIs reales** (OpenAI, Anthropic, Pinecone, Tavily).
  Lo que sí las llama va marcado `@pytest.mark.integration` y no corre por
  defecto (`addopts = "-m 'not integration'"` en `pyproject.toml`).
- Tests en `tests/`, espejando el código: `app/worker.py` →
  `tests/test_worker.py`. Fixtures compartidas en `tests/conftest.py`.
- Tests async como `async def test_…` sin decorador (`asyncio_mode = "auto"`).
  Si el `pyproject.toml` del módulo no tiene esa config, agregala primero
  (ver `recipes.md` → Config).
- Sin `time.sleep` ni sleeps largos: timeouts de test en milisegundos.
- Dependencias de test: solo `pytest`, `pytest-asyncio` y lo que ya trae el
  stack del módulo. Cualquier otra (`fakeredis`, `respx`…) se pregunta
  antes de `uv add --dev`.
- Las firmas de librerías cambian entre versiones. Si `context7` está
  disponible, verificá contra la versión de `uv.lock` antes de usar una API
  de `recipes.md` que falle.
- Priorizá lo que evalúa la rúbrica de `specs/mN.md`, no cobertura por cobertura.

## Flujo

1. **Objetivo.** Si `$ARGUMENTS` nombra archivo/función/comportamiento, eso.
   Si no, leé `specs/mN.md` y elegí los comportamientos que la rúbrica premia y
   todavía no tienen test (`Grep` en `tests/`).
2. **Testeabilidad.** Si el código crea el cliente/modelo/checkpointer
   adentro y no se puede inyectar, no lo parchees con trucos: proponé el
   cambio mínimo (parámetro o factory con default) y **pedí OK** antes de
   tocar código de producción. Si el usuario está en modo `/tutor`,
   describí el cambio en vez de hacerlo.
3. **Casos.** Listá los casos en una línea cada uno (feliz, error, borde)
   y seguí; no hace falta esperar OK para tests.
4. **Escribir** siguiendo la receta de la capa.
5. **Correr** desde `deliveries/<carpeta>/` (o `practice/`):
   ```bash
   uv run pytest -q
   uv run pyright tests
   uv run ruff check tests && uv run ruff format --check tests
   ```
   Si un test falla, mostrá la línea decisiva del error tal cual. Distinguí
   si el bug está en el test o en el código; no "arregles" el código para
   que pase sin decirlo.
6. **Comprobar que el test muerde:** para el caso principal, explicá en una
   línea qué cambio del código lo haría fallar. Si no se te ocurre ninguno,
   el test no sirve: reescribilo.
7. **Resumen:** tests nuevos (nombre → qué comportamiento cubre → criterio
   de la rúbrica), resultado de los comandos, y qué quedó sin cubrir.
