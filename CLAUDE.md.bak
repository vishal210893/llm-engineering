# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository Purpose

This is Ed Donner's **"LLM Engineering - Master AI and LLMs"** course repo (Udemy). It is an 8-week curriculum delivered as Jupyter notebooks plus supporting Python modules. Each `weekN/` directory is a self-contained module that builds on prior weeks, culminating in an autonomous multi-agent system in Week 8.

This is **course material**, not a production codebase — most code lives in notebooks (`dayN.ipynb`) and is intended to be run cell-by-cell. The `community-contributions/` (and `community_contributions/`) subdirectories under each week are student-submitted variations and should generally be left untouched.

## Environment & Dependencies

- **Python 3.12** (`.python-version`), declared `>=3.11` in `pyproject.toml`.
- **Two parallel dependency definitions exist** (intentionally — different setup paths for students):
  - `pyproject.toml` + `uv.lock` — the modern `uv`-managed environment (default per `setup/SETUP-new.md`, Oct 2025).
  - `environment.yml` + `requirements.txt` — the legacy Anaconda environment (`llms` conda env).
  - When adding a dependency, update **both** `pyproject.toml` and `requirements.txt`/`environment.yml` to keep paths in sync.
- A pre-built `.venv/` already exists at the repo root. Use it directly (`.venv/bin/python`, `.venv/bin/jupyter`) rather than recreating the environment.
- Secrets live in `.env` at the repo root and are loaded by every script via `python-dotenv`'s `load_dotenv(override=True)`. Expected keys include `OPENAI_API_KEY`, `ANTHROPIC_API_KEY`, `GOOGLE_API_KEY`, `HF_TOKEN`, and (week 8) `PUSHOVER_TOKEN`/`PUSHOVER_USER`.

## Common Commands

```bash
# Run a notebook headlessly (uses .venv jupyter)
.venv/bin/jupyter nbconvert --to notebook --execute week1/day1.ipynb --inplace

# Launch Jupyter Lab to work interactively
.venv/bin/jupyter lab

# Run a standalone script (most week5/week8 modules)
.venv/bin/python week5/app.py
.venv/bin/python week8/price_is_right.py

# Ollama (used from Week 1 onwards as a free local-model alternative)
ollama run llama3.2          # NOT llama3.3 — too large for laptops per README
ollama serve                 # if the API isn't reachable

# Modal (week 8 — serverless GPU inference for the fine-tuned pricer)
modal deploy week8/pricer_service2.py
modal run week8/pricer_ephemeral.py

# Diagnostics if a student environment is broken
.venv/bin/python setup/diagnostics.py
```

There is **no test suite, linter, or build step** — this is a teaching repo. The only "tests" are `week5/evaluation/tests.jsonl` (a RAG evaluation dataset) and `week6/jsonl/` (fine-tuning data). Don't add CI infrastructure unless explicitly asked.

## Architecture by Week

The weeks progress from API calls → agents → RAG → fine-tuning → autonomous multi-agent systems. Code patterns evolve accordingly.

| Week | Focus | Key artifacts |
|------|-------|---------------|
| 1 | Frontier API basics, web scraping, summarization | `dayN.ipynb`, `scraper.py`, `solution.py` |
| 2 | Multi-provider chat (OpenAI/Anthropic/Gemini), Gradio UIs, function calling, multimodal | `dayN.ipynb`, `revealer.py` |
| 3 | HuggingFace transformers, tokenizers, open-source models on Colab | `dayN.ipynb`, `visualizer.py` |
| 4 | Code generation, Python→C++ converters, model selection | `dayN.ipynb`, `styles.py`, `system_info.py` |
| 5 | **RAG**: LangChain + Chroma vector store over an "Insurellm" knowledge base | `app.py`, `implementation/`, `pro_implementation/`, `knowledge-base/`, `evaluation/` |
| 6 | Traditional ML + frontier-model baselines for product price prediction | `pricer/` package, `redemption_train.ipynb`, `jsonl/` |
| 7 | **Fine-tuning** Llama-3.1-8B with QLoRA on Modal/Colab GPUs | `pricer/`, `day3 and 4.ipynb` |
| 8 | **Autonomous multi-agent system** — the capstone | `deal_agent_framework.py`, `agents/`, `price_is_right.py`, `pricer_service*.py` |

### Week 5 — RAG Pattern

Two implementations of the same RAG pipeline are provided side-by-side: `implementation/` (basic, uses `gpt-4.1-nano` and `text-embedding-3-large`) and `pro_implementation/` (enhanced). Both load Markdown documents from `knowledge-base/{company,contracts,employees,products}/`, chunk via `RecursiveCharacterTextSplitter` (size=500, overlap=200), embed into a persisted Chroma DB at `week5/vector_db/`, and serve via `app.py` (Gradio chat). `week5/evaluation/` contains a separate eval harness.

### Weeks 6–8 — The "Pricer" Through-Line

A single problem (predicting Amazon product prices from descriptions) is solved repeatedly with increasing sophistication:
- **Week 6** (`week6/pricer/`): data loaders (multiprocessed via `ProcessPoolExecutor`), `Item` Pydantic model with the `"Price is $X.00"` prompt convention, traditional ML baselines + frontier-model evaluation.
- **Week 7** (`week7/pricer/`): same `Item`/`evaluator` interfaces, fine-tuned Llama model trained via QLoRA. Notebooks run on Colab/Modal GPUs.
- **Week 8** (`week8/`): the fine-tuned model is deployed as a Modal service (`pricer_service2.py`) and consumed by `agents/specialist_agent.py`. Multiple agents are coordinated through `DealAgentFramework`.

### Week 8 — Agent Framework

The capstone uses a **single abstract base + concrete agent subclasses** pattern (no LangChain agents, no LangGraph):

- `agents/agent.py` — minimal `Agent` base class providing colored logging only.
- `agents/planning_agent.py` — orchestrator; runs Scanner → Ensemble → Messaging.
- `agents/scanner_agent.py` — scrapes RSS deal feeds, uses GPT to structure them (`DealSelection` Pydantic model in `deals.py`).
- `agents/frontier_agent.py` / `specialist_agent.py` / `random_forest_agent.py` — three price estimators.
- `agents/ensemble_agent.py` — combines the three estimators (a trained `ensemble_model.pkl` lives alongside).
- `agents/messaging_agent.py` — Pushover/Twilio notifications when discount > `DEAL_THRESHOLD` ($50).
- `deal_agent_framework.py` — top-level coordinator; persists `Opportunity` history in `memory.json`; loads a Chroma vectorstore at `products_vectorstore/` for the FrontierAgent's RAG lookups.
- `price_is_right.py` — Gradio UI wrapping the framework with a live log feed and a t-SNE 3D plot of the embedded product space.

Key conventions in the agent code:
- All `__main__` scripts call `load_dotenv(override=True)` first.
- `Item` from `pricer/items.py` is the canonical data model — its prompt format (`"What does this cost to the nearest dollar?\n\n...\n\nPrice is $X.00"`) is what the fine-tuned model was trained on; do not change it.
- Logging uses ANSI color codes per-agent (see `Agent.RED/GREEN/...` constants); the framework adds a blue background for framework-level messages.

## Working in Notebooks

Most modifications happen in `.ipynb` files. When editing:
- Use the `NotebookEdit` tool, not `Edit`, for cell-level changes.
- The four files currently dirty in `git status` (`week1/day2,4,5.ipynb`, `week2/day1,2.ipynb`) likely contain the user's in-progress experiments — preserve their cell outputs unless asked to clean them.
- `community-contributions/` (and `community_contributions/` in weeks 7/8 — note the underscore) are independent student submissions. Don't refactor across them.

## Model Cost Conventions

Per the README: when adding new code, default to the cheap models unless the lesson explicitly requires otherwise.
- OpenAI: `gpt-4.1-nano`
- Anthropic: `claude-3-haiku-20240307`
- Local: Ollama `llama3.2` (or `llama3.2:1b` on small machines)

## What Not to Do

- Don't introduce a test framework, linter config, or CI pipeline — the repo intentionally has none.
- Don't refactor the parallel `implementation/`/`pro_implementation/` pairs into one — they're shown side-by-side pedagogically.
- Don't rename or restructure `weekN/dayN.ipynb` files — they're referenced by lecture videos.
- Don't unify `pyproject.toml` / `requirements.txt` / `environment.yml` — they serve three different setup paths.
