# Week 5 Day 1 Local Ollama Qwen Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Configure the Week 5 Day 1 notebook to run its existing RAG chat against the local Ollama model `qwen3.6:latest`.

**Architecture:** Preserve the notebook's existing `OpenAI` client interface and chat code, but construct the client with Ollama's OpenAI-compatible localhost endpoint. Only the setup cell changes; knowledge loading, context retrieval, prompting, and Gradio remain intact.

**Tech Stack:** Jupyter Notebook JSON, Python, OpenAI Python client, Ollama OpenAI-compatible API, Qwen 3.6.

## Global Constraints

- Modify only `week5/day1.ipynb` during implementation.
- Use the exact installed model tag `qwen3.6:latest`.
- Use the local endpoint `http://localhost:11434/v1`.
- Preserve existing unrelated working-tree changes and notebook outputs.
- Do not add or change dependencies.

---

### Task 1: Point the existing chat client at local Ollama

**Files:**
- Modify: `week5/day1.ipynb:68`
- Test: inline read-only notebook validation commands; this course repository intentionally has no test suite.

**Interfaces:**
- Consumes: the existing `OpenAI` import and `chat(message, history)` function.
- Produces: global `MODEL: str` set to `qwen3.6:latest` and global `openai: OpenAI` connected to local Ollama.

- [ ] **Step 1: Run the configuration assertion and verify it fails before implementation**

```bash
.venv/bin/python - <<'PY'
import json

with open("week5/day1.ipynb", encoding="utf-8") as f:
    notebook = json.load(f)

setup = "".join(notebook["cells"][3]["source"])
assert 'MODEL = "qwen3.6:latest"' in setup
assert 'base_url="http://localhost:11434/v1"' in setup
assert 'api_key="ollama"' in setup
assert "OPENAI_API_KEY" not in setup
PY
```

Expected: FAIL with `AssertionError` because the setup cell still uses `gpt-4.1-nano` and `OpenAI()`.

- [ ] **Step 2: Replace the setup cell with the local Ollama configuration**

Set code cell 3's source to exactly:

```python
# Setting up local Ollama

load_dotenv(override=True)

MODEL = "qwen3.6:latest"
openai = OpenAI(
    base_url="http://localhost:11434/v1",
    api_key="ollama"
)

print(f"Using local Ollama model: {MODEL}")
```

Do not modify any other cell or clear notebook metadata or outputs.

- [ ] **Step 3: Run static notebook verification**

```bash
.venv/bin/python - <<'PY'
import json

with open("week5/day1.ipynb", encoding="utf-8") as f:
    notebook = json.load(f)

setup = "".join(notebook["cells"][3]["source"])
assert 'MODEL = "qwen3.6:latest"' in setup
assert 'base_url="http://localhost:11434/v1"' in setup
assert 'api_key="ollama"' in setup
assert "OPENAI_API_KEY" not in setup

for index, cell in enumerate(notebook["cells"]):
    if cell["cell_type"] == "code":
        compile("".join(cell["source"]), f"cell-{index}", "exec")

print("Notebook JSON, Ollama configuration, and Python syntax verified")
PY
```

Expected: exit code 0 and `Notebook JSON, Ollama configuration, and Python syntax verified`.

- [ ] **Step 4: Verify the configured model responds through Ollama**

```bash
.venv/bin/python - <<'PY'
from openai import OpenAI

client = OpenAI(base_url="http://localhost:11434/v1", api_key="ollama")
response = client.chat.completions.create(
    model="qwen3.6:latest",
    messages=[{"role": "user", "content": "Reply with exactly: LOCAL_OK"}],
)
content = response.choices[0].message.content or ""
assert "LOCAL_OK" in content, repr(content)
print(content)
PY
```

Expected: exit code 0 and a response containing `LOCAL_OK`. Do not impose a tiny
completion-token cap: Qwen may use it entirely for reasoning and return empty
content. If connection fails, start Ollama with `ollama serve` and rerun this
step.

- [ ] **Step 5: Review the scoped diff and commit the notebook**

```bash
git diff --check -- week5/day1.ipynb
git diff --stat -- week5/day1.ipynb
git add week5/day1.ipynb
git commit -m "feat: use local Qwen via Ollama in week 5 notebook" -- week5/day1.ipynb
```

Expected: only `week5/day1.ipynb` is staged and committed by this task.
