## Code Agent Loop

When your context is getting large or you need to continue a long-running task in a fresh session:

1. Run: `bash code-agent-loop.sh -p "Continue implementing [task description]. Reference plan.md for next steps."`
2. The script will close this session and start a new one with the given prompt.
3. Always include enough context in the prompt for the next session to pick up where you left off.

### Chain Mode

For executing a plan file task by task:

```bash
bash code-agent-loop.sh --chain plan.md --max-iterations 5
```

### Context Passing

To preserve context between sessions:

```bash
bash code-agent-loop.sh -p "Continue..." --context-file .opencode/loop-state/context.json --summary-file .opencode/loop-state/summary.md
```
