# Firstmate Claude live three-layer proof

## Scope

This record verifies the release responsibility chain with real native Claude Code tools:

```text
primary coordinator -> native-Claude second mate -> isolated native-Claude worker -> evidence returned through the second mate
```

The run was harmless and wrote only a disposable text artifact under the task worktree's scratch directory.
It did not push, merge, publish, access a project clone, or write credentials.
Machine-specific roots, generated session names, pane IDs, and terminal IDs are intentionally omitted from the committed record.

## Environment

Verification date: 2026-07-23.

Verified versions:

```text
herdr 0.7.4
Claude Code 2.1.218
```

The required named-lab helper was byte-identical to this checkout's `bin/fm-herdr-lab.sh`:

```text
sha256 3aadae228853e3f8a91199b116b816f18d91df844f1e7bf22b3b6105044ef6d6
```

The proof used a generated `fm-lab-firstmate-claude-*` session.
Every Herdr call went through the helper, which appended the trailing session selector.
A trap installed before provisioning called guarded teardown on every exit path.

## Exact command sequence

The following is the exact portable command sequence, with `$LAB` standing for a disposable scratch directory under the task worktree and generated identifiers retained as shell variables rather than publishing ephemeral values:

```sh
set -euo pipefail
HERDR_LAB_HELPER="<checkout>/bin/fm-herdr-lab.sh"
HERDR_LAB_SESSION=$("$HERDR_LAB_HELPER" name firstmate-claude-v1)
trap '"$HERDR_LAB_HELPER" teardown "$HERDR_LAB_SESSION"' EXIT
"$HERDR_LAB_HELPER" provision "$HERDR_LAB_SESSION"

ws=$("$HERDR_LAB_HELPER" run "$HERDR_LAB_SESSION" \
  workspace create --cwd "$LAB/secondmate" --label claude-secondmate --no-focus)
sm_pane=$(printf '%s' "$ws" | jq -r '.result.root_pane.pane_id')
sm_command="HERDR_LAB_HELPER='$HERDR_LAB_HELPER' HERDR_LAB_SESSION='$HERDR_LAB_SESSION' LAB='$LAB' FM_DELEGATED_WORKER=1 CLAUDE_CODE_ENABLE_PROMPT_SUGGESTION=false claude --print --no-session-persistence --dangerously-skip-permissions --model sonnet --effort high \"\$(cat '$LAB/secondmate/secondmate-prompt.txt')\""
"$HERDR_LAB_HELPER" run "$HERDR_LAB_SESSION" pane send-text "$sm_pane" "$sm_command"
"$HERDR_LAB_HELPER" run "$HERDR_LAB_SESSION" pane send-keys "$sm_pane" Enter
```

The native-Claude second mate received instructions to run exactly one local `launch-worker.sh` and to verify the resulting artifact before returning one correlated status line.
That launcher contained:

```sh
#!/usr/bin/env bash
set -euo pipefail
worker_json=$("$HERDR_LAB_HELPER" run "$HERDR_LAB_SESSION" \
  workspace create --cwd "$LAB/worker" --label claude-worker --no-focus)
worker_pane=$(printf '%s' "$worker_json" | jq -r '.result.root_pane.pane_id')
worker_command="FM_DELEGATED_WORKER=1 CLAUDE_CODE_ENABLE_PROMPT_SUGGESTION=false claude --print --no-session-persistence --dangerously-skip-permissions --model haiku --effort low \"\$(cat '$LAB/worker/worker-prompt.txt')\""
"$HERDR_LAB_HELPER" run "$HERDR_LAB_SESSION" pane send-text "$worker_pane" "$worker_command"
"$HERDR_LAB_HELPER" run "$HERDR_LAB_SESSION" pane send-keys "$worker_pane" Enter
```

The native-Claude worker prompt required exactly one artifact containing five lines and prohibited invoking another agent.
The second mate polled for the artifact, compared its exact bytes, and returned only after verification.
The second mate ran on Claude Sonnet at high effort (the public `config/secondmate-harness` default), and the isolated worker ran on Claude Haiku at low effort (the public dispatch rule for narrow mechanical work), demonstrating native-Claude model routing across the chain.

## Bounded evidence

The worker launch command captured from its isolated pane was:

```text
FM_DELEGATED_WORKER=1 CLAUDE_CODE_ENABLE_PROMPT_SUGGESTION=false claude --print --no-session-persistence --dangerously-skip-permissions --model haiku --effort low "$(cat <worker prompt>)"
```

The isolated worker wrote:

```text
layer=isolated-worker
tool=claude
model=haiku
provider=anthropic
result=returned-through-second-mate
```

The native-Claude second mate returned this correlated result:

```text
done: corr=claude-live-proof native-Claude second mate verified native-Claude worker evidence
```

The bounded workspace inventory contained exactly two proof workspaces:

```text
claude-secondmate  workspace=1  agent=idle
claude-worker      workspace=2
```

The final exact-byte comparison succeeded.
The worker directory was distinct from the second-mate directory, and only the worker directory contained the delegated artifact.
The second mate returned the result through its designated status path rather than only in its own output.

## Isolation and cleanup result

Guarded teardown completed successfully.
The generated non-default lab session was absent afterward.
The helper's fleet-state tripwire confirmed that the original `default` session remained the unique running default with unchanged identity.
The post-teardown bounded result was:

```json
{"default":{"name":"default","default":true,"running":true},"lab_present":false}
```

This proves the supported native-Claude-only provider mapping through the full responsibility chain without relying on Pi, the native Codex CLI, Grok, or any quota tool.
