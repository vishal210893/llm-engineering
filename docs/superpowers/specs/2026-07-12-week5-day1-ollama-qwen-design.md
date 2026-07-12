# Week 5 Day 1: Local Ollama Qwen Configuration

## Goal

Configure `week5/day1.ipynb` to use the locally installed Ollama model
`qwen3.6:latest` instead of OpenAI's hosted `gpt-4.1-nano`, while preserving the
notebook's existing RAG logic and Gradio interface.

## Design

Keep the existing `OpenAI` Python client and point it at Ollama's
OpenAI-compatible local endpoint, `http://localhost:11434/v1`. Set the API key
argument to the non-secret placeholder `ollama`, which satisfies the client
without authenticating to an external service.

In the setup cell:

- retain `.env` loading because it may support other course code;
- remove the OpenAI API-key lookup and diagnostic output;
- set `MODEL` to `qwen3.6:latest`;
- construct the client with Ollama's local base URL and placeholder API key;
- print a concise message identifying the local Ollama model.

No changes are required in `chat()`: its existing
`openai.chat.completions.create(...)` call is supported by Ollama's compatible
endpoint. The knowledge-base loading, context selection, prompts, and Gradio UI
remain unchanged.

## Data Flow

The notebook sends chat messages from its Python process to Ollama on localhost.
Ollama performs Qwen inference locally and returns the response to the notebook.
The notebook does not send these messages to OpenAI.

## Error Handling

Connection errors from the existing client remain visible in the notebook. If
Ollama is not running, the user can start it with `ollama serve`. The exact model
tag already exists locally, so no model download is part of this change.

## Verification

- Parse the edited notebook as valid JSON.
- Compile every code cell to catch Python syntax errors without running Gradio.
- Confirm the setup cell contains `qwen3.6:latest` and the localhost Ollama URL.
- Make a minimal non-streaming chat request to the local Ollama endpoint to prove
  that the configured model is reachable.

## Scope

Only `week5/day1.ipynb` is modified during implementation. Existing unrelated
working-tree changes and notebook outputs are preserved.
