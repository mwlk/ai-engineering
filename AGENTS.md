# AGENTS.md — orquestación de sesiones

Reglas para cualquier agente (Claude Code u otro) que trabaje en este repo.
El contenido del curso está en `README.md`. La consigna de cada entrega está
en `<módulo>/SPEC.md`. El estado vivo del trabajo está en `PROGRESS.md`.

## Mapa del repo

```
ai-engineering/
  README.md          # el curso: temario, entregas, rúbricas, setup
  AGENTS.md          # este archivo: cómo se trabaja por sesiones
  CLAUDE.md          # importa AGENTS.md (Claude Code lo lee solo)
  PROGRESS.md        # estado por módulo, decisiones, pendientes, handoff
  scripts/bootstrap.sh
  .claude/
    agents/rubric-reviewer.md  # corrector por rúbrica (solo lectura)
    skills/rubric/SKILL.md     # /rubric [mN]
    skills/tutor/SKILL.md      # /tutor: explicar, pistas, revisar, quiz
    skills/test/               # /test: tests sin APIs reales + recetas por capa
  m1-llm-client/ … m8-capstone/
    SPEC.md          # consigna + rúbrica + checklist (no tocar salvo error)
    README.md        # README de la entrega (lo escribe la sesión del módulo)
    pyproject.toml, uv.lock, código, tests/
```

## Decisiones fijas

- Se trabaja en la notebook Linux. Windows solo armó el esqueleto.
- Un repo git para todo el curso. Cada `mN-*/` es un proyecto `uv`
  independiente (su propio `pyproject.toml`, `.venv`, `uv.lock`).
- Python 3.12 (`requires-python = ">=3.12,<3.13"`). Solo `uv`, nunca pip.
- **No se importa código entre módulos.** Si M7 necesita M6, se copia y se
  refactoriza dentro de M7.
- Secretos en `<módulo>/.env` (ignorado). `.env.example` commiteado sin
  valores. Carga con `pydantic-settings` + `SecretStr`.
- Dependencias: solo las del stack del `SPEC.md` del módulo. Cualquier otra,
  preguntar antes.

## Tipos de sesión

### 0 · Setup (una sola vez, en la raíz)

Abrir `claude` en `~/ai-engineering/`. Prompt:

> Hacé la sesión de setup del AGENTS.md.

Pasos:
1. Verificar `git`, `uv`, `docker` y `docker compose`. Si falta algo, decir
   el comando exacto; instalar paquetes de sistema requiere confirmación.
2. Correr `bash scripts/bootstrap.sh`.
3. En cada módulo, `uv run python --version` debe dar 3.12.x. Mostrar la
   salida.
4. Actualizar `PROGRESS.md` (sección Setup).
5. Proponer commit `chore: bootstrap uv projects`; commitear solo si el
   usuario dice que sí.

### 1 · Sesión de módulo (una o más por módulo)

Abrir `claude` **dentro de la carpeta del módulo** (ej.
`~/ai-engineering/m1-llm-client/`). Claude Code sube por las carpetas padre y
carga el `CLAUDE.md` de la raíz, que importa este archivo. Prompt:

> Arrancá M1 según AGENTS.md.

Ciclo:
1. **Leer:** `SPEC.md` del módulo, su sección en `PROGRESS.md` y, si el
   módulo parte de otro, el código de ese módulo.
2. **Planear:** proponer un plan corto (archivos, orden, tests) y esperar OK
   antes de escribir código la primera vez.
3. **Dependencias:** `uv add` solo lo del stack del SPEC. Listarlas antes.
4. **Implementar en pasos chicos.** Cada paso: código, test, verificación.
5. **Verificar** (ver abajo). Mostrar errores reales.
6. **Handoff:** actualizar la sección del módulo en `PROGRESS.md`.
7. **Commit:** proponer mensaje conventional con scope del módulo
   (`feat(m1): add streaming to OpenAIClient`); commitear solo con OK.

Si la sesión se corta a la mitad, el paso 6 es obligatorio antes de cerrar:
la próxima sesión arranca leyendo `PROGRESS.md`, no el chat viejo.

### 1b · Sesión de estudio (tutor)

En la carpeta del módulo, cuando el usuario quiere aprender en vez de que
el agente implemente. Prompts:

> /tutor explicá TaskGroup
> /tutor pista
> /tutor revisá app/worker.py
> /tutor quiz m5

- El tutor no escribe ni edita código de la entrega. Ejemplos en el chat o
  en `mN-*/scratch/` (ignorado), con un caso distinto al de la consigna.
- Usa `context7` (si está autorizado) para la documentación de la versión
  instalada de cada librería.
- Se puede alternar: estudiar con `/tutor`, implementar el usuario, pedir
  `/tutor revisá`, y al final `/rubric`.

### 2 · Sesión de revisión (antes de entregar)

En la carpeta del módulo. Prompt:

> /rubric

(o `/rubric m1` desde cualquier carpeta).

- La skill `/rubric` (`.claude/skills/rubric/`) delega en el subagente
  `rubric-reviewer` (`.claude/agents/rubric-reviewer.md`). No autorevisión.
- El subagente corre ruff/pyright/pytest, recorre la rúbrica y el checklist
  del SPEC con evidencia `archivo:línea`, y estima el puntaje sobre 100
  (aprueba con 70). Nunca llama APIs reales ni edita código.
- Salida: puntaje por criterio y faltantes ordenados por puntos
  recuperables. Se anota el puntaje en `PROGRESS.md`.
- Para bugs y seguridad más allá de la rúbrica: subagente `reviewer` global.
- Se puede correr en cualquier momento del módulo, no solo al final.

### 3 · Sesión de entrega

En la raíz. Prompt:

> Prepará la entrega de M1.

- Confirmar que la revisión quedó sin faltantes y la verificación en verde.
- Cada entrega va a un repo de GitHub propio. Se extrae la carpeta con su
  historia:
  ```bash
  git subtree split --prefix m1-llm-client -b deliver/m1
  gh repo create <nombre> --public           # solo con OK del usuario
  git push <remote-entrega> deliver/m1:main  # solo con OK del usuario
  ```
- Crear repos y pushear es acción externa: pedir confirmación explícita
  (nombre del repo, público o privado) antes de cada una.
- Anotar la URL de la entrega en `PROGRESS.md`.

## Orden y dependencias entre módulos

```
M1 → M2 → M3 → M4 ─┐
                    ├→ M8 (integra M3/M4 + M6 + M7)
M5 → M6 → M7 ──────┘
```

- Es secuencial: una sesión de módulo activa a la vez es lo normal.
- Se pueden correr sesiones en paralelo **solo en módulos distintos** y sin
  dependencia pendiente entre sí (ej. revisar M3 mientras se avanza M5).
  Nunca dos sesiones escribiendo el mismo módulo.
- Las sesiones en paralelo no commitean a la vez: una commitea, la otra
  espera.

## Convenciones de código (todos los módulos)

- Todo I/O con LLMs y bases es async: `AsyncOpenAI`, `AsyncAnthropic`,
  `ainvoke`/`abatch`/`astream`. Nada sync dentro de `async def`; si no hay
  alternativa, `asyncio.to_thread()`. Nada de `requests`: `httpx`.
- Punto de entrada único: `asyncio.run(main())`.
- Timeouts (`asyncio.timeout`) y límite de concurrencia (`asyncio.Semaphore`)
  en llamadas a APIs. `gather(..., return_exceptions=True)` o `TaskGroup`.
- Errores de red / 429: error estructurado o reintento con backoff; nunca
  rompen el loop. No reintentar errores permanentes.
- Pydantic para contratos de entrada/salida, configs y tools.
- Mismo modelo de embeddings para indexar y consultar.
- Type hints en todo. `logging`, no `print`, para validación y reintentos.
- README de cada entrega: instalación, variables de entorno, cómo correr,
  salida de ejemplo. No se entregan PDFs ni informes.

## Verificación

Desde la carpeta del módulo, antes de dar algo por terminado:

```bash
uv run ruff check . && uv run ruff format --check .
uv run pyright
uv run pytest
```

- Los tests no llaman APIs reales: mockear clientes o simular latencia.
  Para escribirlos, `/test` (recetas por capa en
  `.claude/skills/test/recipes.md`).
- Tests que sí llaman APIs reales: `@pytest.mark.integration`. No corren
  por defecto; a mano con `uv run pytest -m integration` (gasta créditos).
- Una corrida contra la API real (`uv run main.py`) gasta créditos: la
  dispara el usuario o se hace con su OK.

## Git

- Rama `main`. Para un módulo largo, rama `mN/<tema>` y merge a `main` al
  cerrar.
- Conventional commits con scope: `feat(m3):`, `fix(m5):`, `docs(m7):`,
  `chore:` para la raíz.
- Commits y PRs sin firma de Claude: nada de `Co-Authored-By: Claude` ni
  "Generated with Claude Code", aunque el harness lo sugiera.
- No commitear ni pushear sin pedido del usuario. Nunca `--force`.
- Nunca commitear `.env`, `vectorstore/`, `*.db`, `*.sqlite`.
