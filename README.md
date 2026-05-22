# Code Agent Loop

A lightweight Bash utility that helps you manage long‑running or context‑heavy interactions with OpenCode agents. It automates creating new agent sessions, passing context between runs, and chaining multiple tasks from a plan file.

## Features
- **Prompt Continuation** – Quickly start a fresh session with a new prompt while preserving the previous state.
- **Chain Mode** – Execute a series of tasks defined in a `plan.md` file, iterating automatically.
- **Context Passing** – Export and import session context and a summary file to keep continuity across sessions.
- **Server Mode** – Run in background and attach to an existing session.
- **Convenient CLI** – Supports custom working directory, model selection, title, and file attachments.

## Installation
```bash
# Make the script executable
chmod +x code-agent-loop.sh

# (Optional) Install globally for easy access
./code-agent-loop.sh --install
```
The `--install` flag copies the script to `~/.local/bin` and adds it to your `PATH`.

## Basic Usage
```bash
# Start a new session with a prompt
bash code-agent-loop.sh -p "Continue implementing feature X"

# Specify a working directory and model
bash code-agent-loop.sh -p "Fix the bug" -d /path/to/project -m nvidia/z-ai/glm-5.1
```
### Options
- `-p, --prompt TEXT` – Prompt sent to the new session (**required**).
- `-d, --dir PATH` – Working directory (default: current directory).
- `-m, --model MODEL` – Model to use (default: `nvidia/z-ai/glm-5.1`).
- `-a, --agent AGENT` – Select a specific OpenCode agent.
- `-c, --continue` – Continue the last session instead of creating a new one.
- `-f, --file FILE` – Attach additional files to the prompt (repeatable).
- `-t, --title TITLE` – Title for the new session.
- `-s, --session SESSION_ID` – ID of a session to continue.
- `--skip-permissions` – Bypass permission checks (use with caution).
- `--tui` – Launch interactive TUI mode.

## Chain Mode
Run a series of tasks defined in a plan file:
```bash
bash code-agent-loop.sh --chain plan.md --max-iterations 5
```
- `--chain PLAN_FILE` – Path to a Markdown plan where each step is a task.
- `--max-iterations N` – Maximum number of loop iterations (default: 10).
- `--stop-on-error` – Abort the chain if any task fails.

## Context Passing
Preserve state between separate runs:
```bash
bash code-agent-loop.sh -p "Continue..." \
  --context-file .opencode/loop-state/context.json \
  --summary-file .opencode/loop-state/summary.md
```
- `--context-file PATH` – Export session context to a JSON file before exiting.
- `--summary-file PATH` – Include the contents of a summary file in the next prompt.
- `--state-dir PATH` – Directory for persistent state (default: `.opencode/loop-state/`).

## Server Mode
Run the script as a background server and attach other sessions to it:
```bash
bash code-agent-loop.sh --serve --port 8080
```
Use `--port` to specify a custom port (default: random).

## Development & Testing
```bash
# Run built‑in tests
bash code-agent-loop.sh --test
```

## License
This project is provided under the MIT License.
