# Recallic memory for Claude Code, Claude Desktop and Cursor

[![MCP Badge](https://lobehub.com/badge/mcp/recallic-recallic-claude-mcp)](https://lobehub.com/mcp/recallic-recallic-claude-mcp)

Give your AI assistant a long-term memory that lives on your machine. It remembers what you tell it across chats,
and says "I don't know" when it has no record, instead of guessing.

* **No server, no API key, no LLM.** [Recallic](https://github.com/Recallic/Recallic) runs inside the MCP server
  process with small local models.
* **Your data stays in a folder** on your computer (`~/.recallic/memory/<app>`).
* **Honest:** when nothing it remembers answers the question, the assistant is told so.

## Set up (one command)

Needs Python 3.10 or newer (on macOS: `brew install python`).

```bash
git clone https://github.com/Recallic/recallic-claude-mcp && cd recallic-claude-mcp
sh setup.sh
```

It installs Recallic into `~/.recallic/venv`, downloads the models once (about 630 MB, a few minutes), and prints the
exact config for each app with your paths filled in. Then:

* **Claude Code:** run the `claude mcp add ...` line it prints.
* **Claude Desktop:** Settings → Developer → Edit Config, paste the `"recallic": {...}` entry inside `"mcpServers"`,
  restart.
* **Cursor:** paste the entry inside `"mcpServers"` in `~/.cursor/mcp.json`, restart.

The shape of the entry (see [`examples/`](examples/)):

```json
{
  "mcpServers": {
    "recallic": {
      "command": "/Users/you/.recallic/venv/bin/recallic-mcp",
      "env": {
        "RECALLIC_LOCAL_DIR": "/Users/you/.recallic/memory/cursor",
        "RECALLIC_ONNX_DIR": "/Users/you/.recallic/models",
        "RECALLIC_AGENT_ID": "cursor"
      }
    }
  }
}
```

## Try it

> **You:** Remember that this project deploys to Fly.io, never Heroku.
>
> *(new chat, days later)*
>
> **You:** Where do we deploy?
> **Assistant:** *(calls `recall_memory`)* Fly.io.
>
> **You:** What's my dog called?
> **Assistant:** *(calls `recall_memory`, status ABSTAINED)* I don't have a record of that.

Tools: `recall_memory`, `store_memory`, `forget_memory`, `export_memories`.

## Good to know

* **One app per folder.** Each app keeps its own memory folder, because one running process should own a folder.
  The models are shared, so there is one download.
* **One memory for several apps at once** (or for a team): run the Recallic server and point each app at it with
  `RECALLIC_API_KEY` instead of `RECALLIC_LOCAL_DIR`. The server mode adds `record_decision` and `why` (decision
  memory), `update_memory` and `confirm_answer`. See the
  [MCP setup](https://github.com/Recallic/Recallic/tree/main/sdk/python#mcp-claude-desktop-cursor-any-mcp-client).
* **Facts change:** say the new one ("we moved to Render") and the newer memory wins. Ask it to forget something
  and it calls `forget_memory`.
* **Uninstall:** delete `~/.recallic` and remove the `recallic` entry from your app's config.

## Licence

This template: Apache-2.0. The `recallic` package (SDK and MCP server) is Apache-2.0; the embedded engine
`recallic-engine` is source-available under FSL-1.1-ALv2 (each version becomes Apache-2.0 two years after release).
