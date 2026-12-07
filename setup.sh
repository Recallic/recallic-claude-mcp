#!/bin/sh
# Recallic memory for Claude Code, Claude Desktop and Cursor: no server, no API key, no LLM.
# Installs into ~/.recallic, downloads the models once (shared by every app), then prints the config for each app.
# Each app gets its own memory folder: one running process per folder. For one memory shared by several apps at
# once, run the Recallic server instead (see README).
#   sh setup.sh
set -e

HOME_DIR="${RECALLIC_HOME:-$HOME/.recallic}"
VENV="$HOME_DIR/venv"
DATA="$HOME_DIR/memory"
MODELS="$HOME_DIR/models"
SPEC="${RECALLIC_PIP_SPEC:-recallic[local]>=0.3.7}"

# Python 3.10 or newer (macOS's /usr/bin/python3 is 3.9)
PY=""
for p in python3.13 python3.12 python3.11 python3.10 python3; do
  if command -v "$p" >/dev/null 2>&1 && "$p" -c 'import sys; sys.exit(sys.version_info < (3, 10))' 2>/dev/null; then
    PY="$p"; break
  fi
done
if [ -z "$PY" ]; then
  echo "Recallic needs Python 3.10 or newer. On macOS: brew install python" >&2
  exit 1
fi

echo "1/3  Installing Recallic into $VENV ..."
"$PY" -m venv "$VENV"
"$VENV/bin/pip" install -q --upgrade pip
# shellcheck disable=SC2086
"$VENV/bin/pip" install -q $SPEC

echo "2/3  Downloading the models (first time only, about 630 MB) ..."
RECALLIC_LOCAL_DIR="$DATA/.setup" RECALLIC_ONNX_DIR="$MODELS" "$VENV/bin/recallic-mcp" --warmup
rm -rf "$DATA/.setup"

MCP="$VENV/bin/recallic-mcp"
cfg() {  # the JSON entry for one app
  printf '"recallic": {"command": "%s", "env": {"RECALLIC_LOCAL_DIR": "%s/%s", "RECALLIC_ONNX_DIR": "%s", "RECALLIC_AGENT_ID": "%s"}}' \
    "$MCP" "$DATA" "$1" "$MODELS" "$1"
}

echo "3/3  Done. Models in $MODELS; each app keeps its memories in $DATA/<app>."
echo
echo "Claude Code (all projects):"
echo "  claude mcp add recallic --scope user -e RECALLIC_LOCAL_DIR=$DATA/claude-code -e RECALLIC_ONNX_DIR=$MODELS -e RECALLIC_AGENT_ID=claude-code -- $MCP"
echo
echo "Claude Desktop: Settings -> Developer -> Edit Config, and add inside \"mcpServers\":"
echo "  $(cfg claude-desktop)"
echo
echo "Cursor: ~/.cursor/mcp.json (all projects) or .cursor/mcp.json (one project), inside \"mcpServers\":"
echo "  $(cfg cursor)"
echo
echo "Restart the app, then tell it something worth remembering."
