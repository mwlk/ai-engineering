# AGENTS.md — orquestación de sesiones

Reglas para cualquier agente (Claude Code u otro) que trabaje en este
workspace. El contenido del curso está en `README.md`. La consigna de cada
entrega está en `specs/mN.md`. El estado vivo está en `PROGRESS.md`.

## Mapa

```
ai-engineering/                  # este repo: práctica + orquestación (público)
  README.md                      # el curso: temario, entregas, rúbricas, setup
  AGENTS.md                      # este archivo
  CLAUDE.md                      # importa AGENTS.md (Claude Code lo lee solo)
  PROGRESS.md                    # estado por módulo, URLs de entrega, handoff
  specs/m1.md … m8.md            # consigna oficial + rúbrica + checklist
  practice/                      # un proyecto uv: ejercicios de clase por módulo
    m1/ … m8/
  scripts/
    bootstrap.sh                 # setup único: herramientas + practice/
    new-delivery.sh              # crea deliveries/<carpeta> (uv + git local)
  .claude/
    agents/rubric-reviewer.md    # corrector por rúbrica (solo lectura)
    skills/rubric/               # /rubric [mN]
    skills/tutor/                # /tutor: explicar, pistas, revisar, quiz
    skills/test/                 # /test: tests sin APIs reales + recetas
  deliveries/                    # IGNORADO por este repo
    m1-llm-client/               # repo git propio → GitHub (la entrega)
    …
```

| Módulo | Consigna | Carpeta de entrega |
|---|---|---|
| M1 | `specs/m1.md` | `deliveries/m1-llm-client/` |
| M2 | `specs/m2.md` | `deliveries/m2-validated-pipeline/` |
| M3 | `specs/m3.md` | `deliveries/m3-local-rag/` |
| M4 | `specs/m4.md` | `deliveries/m4-cloud-rag-pinecone/` |
| M5 | `specs/m5.md` | `deliveries/m5-react-agent/` |
| M6 | `specs/m6.md` | `deliveries/m6-multi-agent-supervisor/` |
| M7 | `specs/m7.md` | `deliveries/m7-production-api/` |
| M8 | `specs/m8.md` | `deliveries/m8-capstone/` |

## Decisiones fijas

- Se trabaja en la notebook Linux.
- **Dos niveles de repo:**
  - el workspace (`ai-engineering`): specs, práctica, herramientas, progreso;
  - un repo por entrega en `deliveries/`, con su propio git y remoto. Es lo
    que ve el corrector: solo código, tests, `README.md`, `pyproject.toml`,
    `uv.lock`, `.env.example`, `.gitignore`. **Nunca** copiar ahí
    `AGENTS.md`, `CLAUDE.md`, `.claude/`, `specs/` ni `PROGRESS.md`.
- Python 3.12 (`requires-python = ">=3.12,<3.13"`). Solo `uv`, nunca pip.
- **No se importa código entre entregas.** Si M7 necesita M6, se copia de
  `deliveries/m6-…` y se refactoriza dentro de `deliveries/m7-…`.
- Secretos en `.env` de cada carpeta (ignorado). `.env.example` commiteado
  sin valores. Carga con `pydantic-settings` + `SecretStr`.
- Dependencias: solo las del stack de `specs/mN.md`. Cualquier otra,
  preguntar antes.
- Abrir `claude` en la **raíz del workspace** y trabajar sobre las rutas de
  `deliveries/` o `practice/`. Así se cargan este archivo, las skills y el
  agente. (Abrirlo dentro de un repo de entrega no está verificado: puede
  que no cargue las skills.)

## Tipos de sesión

### 0 · Setup (una sola vez)

> Hacé la sesión de setup del AGENTS.md.

1. Verificar `git`, `uv`, `docker` y `docker compose`. Si falta algo, decir
   el comando exacto; instalar paquetes de sistema requiere confirmación.
2. `bash scripts/bootstrap.sh`.
3. `cd practice && uv run python --version` → 3.12.x. Mostrar la salida.
4. Si `PROGRESS.md` lista URLs de entregas ya creadas, ofrecer clonarlas en
   `deliveries/`.
5. Actualizar `PROGRESS.md` (Setup). Proponer commit
   `chore: bootstrap practice project`; commitear solo con OK.

### 1 · Práctica (ejercicios de clase)

> Hagamos el ejercicio de la clase «<nombre>» de M1 en practice/m1.

- Código en `practice/mN/`. Sin rigor de entrega, pero con type hints y
  async donde corresponda.
- Lo implementa el usuario o el agente, según pida. Para aprender sin que
  lo resuelva el agente: `/tutor`.
- Commit en el workspace con scope `practice`:
  `feat(practice): add LLMFactory exercise for m1`.

### 2 · Arranque de entrega (una vez por módulo)

> Arrancá la entrega de M1.

1. Leer `specs/mN.md` y la sección del módulo en `PROGRESS.md`.
2. `bash scripts/new-delivery.sh mN` → crea `deliveries/<carpeta>` con uv,
   git local, pytest configurado y `.env.example`.
3. Proponer nombre del repo de GitHub (por defecto
   `ai-engineering-<carpeta>`, ej. `ai-engineering-m1-llm-client`) y
   visibilidad (público: el curso pide repo accesible).
4. Con OK explícito: `gh repo create <nombre> --public --source
   deliveries/<carpeta> --remote origin`. Sin push todavía.
5. Anotar el nombre/URL en `PROGRESS.md` y seguir con la sesión 3.

### 3 · Desarrollo de entrega (una o más por módulo)

> Seguí con M1 según AGENTS.md.

1. **Leer:** `specs/mN.md`, la sección del módulo en `PROGRESS.md` y, si el
   módulo parte de otro, el código de esa entrega.
2. **Planear:** plan corto (archivos, orden, tests) y esperar OK antes de
   escribir código la primera vez.
3. **Dependencias:** `uv add` solo lo del stack. Listarlas antes.
4. **Implementar en pasos chicos.** Cada paso: código, test (`/test`),
   verificación.
5. **Verificar** (ver abajo), desde `deliveries/<carpeta>`.
6. **Handoff:** actualizar la sección del módulo en `PROGRESS.md` (repo del
   workspace).
7. **Commit en el repo de entrega** con mensaje conventional
   (`feat: add streaming to OpenAIClient`); solo con OK. Push al remoto de
   la entrega, solo con OK.

Si la sesión se corta, el paso 6 es obligatorio: la próxima arranca leyendo
`PROGRESS.md`, no el chat viejo.

### 4 · Estudio (tutor)

> /tutor explicá TaskGroup · /tutor pista · /tutor revisá deliveries/m1-llm-client/clients.py · /tutor quiz m5

- El tutor no escribe código de la entrega. Ejemplos en el chat o en
  `practice/mN/`, con un caso distinto al de la consigna.
- Usa `context7` (si está autorizado) para la documentación de la versión
  instalada.

### 5 · Revisión (en cualquier momento, sí o sí antes de entregar)

> /rubric m1

- Delega en el subagente `rubric-reviewer`: corre ruff/pyright/pytest en el
  repo de entrega, recorre la rúbrica y el checklist de `specs/mN.md` con
  evidencia `archivo:línea` y estima puntaje sobre 100 (aprueba con 70).
  No llama APIs reales ni edita.
- Se anota el puntaje en `PROGRESS.md`.
- Bugs y seguridad más allá de la rúbrica: subagente `reviewer` global.

### 6 · Entrega

> Prepará la entrega de M1.

1. `/rubric mN` sin faltantes y verificación en verde.
2. Confirmar que el repo de entrega no tiene archivos del workspace ni
   secretos: `git -C deliveries/<carpeta> ls-files`.
3. Con OK explícito: push de `main` al remoto de la entrega.
4. Anotar URL y fecha en `PROGRESS.md` y marcar `delivered`.

## Orden y dependencias

```
M1 → M2 → M3 → M4 ─┐
                    ├→ M8 (integra M3/M4 + M6 + M7)
M5 → M6 → M7 ──────┘
```

- Secuencial: una sesión escribiendo a la vez es lo normal.
- En paralelo solo sobre entregas distintas sin dependencia pendiente (ej.
  `/rubric m3` mientras se avanza M5). Nunca dos sesiones en la misma
  carpeta.

## Convenciones de código (todas las entregas)

- Todo I/O con LLMs y bases es async: `AsyncOpenAI`, `AsyncAnthropic`,
  `ainvoke`/`abatch`/`astream`. Nada sync dentro de `async def`; si no hay
  alternativa, `asyncio.to_thread()`. Nada de `requests`: `httpx`.
- Punto de entrada único: `asyncio.run(main())`.
- Timeouts (`asyncio.timeout`) y límite de concurrencia (`asyncio.Semaphore`)
  en llamadas a APIs. `gather(..., return_exceptions=True)` o `TaskGroup`.
- Errores transitorios (red, 429, timeout): reintento con backoff.
  Permanentes (auth, cuota, request inválido): error estructurado sin
  reintento. Nunca rompen el loop.
- Pydantic para contratos de entrada/salida, configs y tools.
- Modelos e índices por variable de entorno, nunca hard-codeados.
- Mismo modelo de embeddings para indexar y consultar.
- Type hints en todo. `logging`, no `print`, para validación y reintentos.
- README de cada entrega: instalación, variables de entorno, cómo correr,
  salida de ejemplo. No se entregan PDFs ni informes.

## Verificación

Desde `deliveries/<carpeta>` (o `practice/`):

```bash
uv run ruff check . && uv run ruff format --check .
uv run pyright
uv run pytest
```

- Los tests no llaman APIs reales: `/test` (recetas en
  `.claude/skills/test/recipes.md`).
- Tests que sí las llaman: `@pytest.mark.integration`. No corren por
  defecto; a mano con `uv run pytest -m integration` (gasta créditos).
- Correr `uv run main.py` contra la API real gasta créditos: lo dispara el
  usuario o se hace con su OK.

## Git

- Siempre decir en qué repo se commitea: workspace o
  `deliveries/<carpeta>`. Son repos distintos.
- Workspace: conventional commits con scope (`docs(specs):`,
  `feat(practice):`, `chore:`).
- Entregas: conventional commits sin scope de módulo (el repo ya es el
  módulo): `feat: add AnthropicClient`.
- Commits y PRs sin firma de Claude: nada de `Co-Authored-By: Claude` ni
  "Generated with Claude Code", aunque el harness lo sugiera.
- No commitear ni pushear sin pedido del usuario. Nunca `--force`.
- Nunca commitear `.env`, `vectorstore/`, `*.db`, `*.sqlite`.
