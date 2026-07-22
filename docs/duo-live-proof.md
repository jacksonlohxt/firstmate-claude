# Firstmate Duo live three-layer proof

## Scope

This record verifies the release responsibility chain with real subscribed tools:

```text
primary coordinator -> native Claude second mate -> isolated Pi/OpenAI-Codex worker -> evidence returned through the second mate
```

The run was harmless and wrote only a disposable text artifact under the task worktree.
It did not push, merge, publish, access a project clone, or write credentials.
Machine-specific roots, generated session names, pane IDs, and terminal IDs are intentionally omitted from the committed record.

## Environment

Verification date: 2026-07-22.

Verified versions:

```text
herdr 0.7.4
Claude Code 2.1.217
Pi 0.80.10
```

The required named-lab helper was byte-identical to this checkout's `bin/fm-herdr-lab.sh`:

```text
sha256 3aadae228853e3f8a91199b116b816f18d91df844f1e7bf22b3b6105044ef6d6
```

The proof used a generated `fm-lab-firstmate-duo-v1-*` session.
Every Herdr call went through the helper, which appended the trailing session selector.
A trap installed before provisioning called guarded teardown on every exit path.

## Exact command sequence

The following is the exact portable command sequence, with `$ROOT` standing for the disposable task worktree and generated identifiers retained as shell variables rather than publishing ephemeral values:

```sh
set -euo pipefail
ROOT=$(pwd -P)
HERDR_LAB_HELPER="$ROOT/bin/fm-herdr-lab.sh"
HERDR_LAB_SESSION=$("$HERDR_LAB_HELPER" name firstmate-duo-v1)
trap '"$HERDR_LAB_HELPER" teardown "$HERDR_LAB_SESSION"' EXIT
"$HERDR_LAB_HELPER" provision "$HERDR_LAB_SESSION"

LAB_DIR="$ROOT/.scratch-duo-proof"
SECOND_DIR="$LAB_DIR/secondmate"
WORKER_DIR="$LAB_DIR/worker"
STATUS_FILE="$LAB_DIR/secondmate-return.status"
mkdir -p "$SECOND_DIR" "$WORKER_DIR"

second_json=$("$HERDR_LAB_HELPER" run "$HERDR_LAB_SESSION" \
  workspace create --cwd "$SECOND_DIR" --label duo-claude-secondmate --no-focus)
second_pane=$(printf '%s' "$second_json" | jq -r '.result.root_pane.pane_id')
second_command="FM_HOME='$SECOND_DIR' CLAUDE_CODE_ENABLE_PROMPT_SUGGESTION=false claude --print --no-session-persistence --dangerously-skip-permissions --model sonnet --effort high --system-prompt 'You are a persistent native-Claude second mate in a bounded Firstmate Duo proof. You supervise and delegate; you do not perform the worker task.' \"\$(cat '$SECOND_DIR/secondmate-prompt.txt')\""
"$HERDR_LAB_HELPER" run "$HERDR_LAB_SESSION" pane send-text "$second_pane" "$second_command"
"$HERDR_LAB_HELPER" run "$HERDR_LAB_SESSION" pane send-keys "$second_pane" Enter
```

The second mate received instructions to run exactly one local `launch-worker.sh` and to verify the resulting artifact before returning one correlated status line.
That launcher contained:

```sh
#!/usr/bin/env bash
set -euo pipefail
worker_json=$("$HERDR_LAB_HELPER" run "$HERDR_LAB_SESSION" \
  workspace create --cwd "$WORKER_DIR" --label duo-gpt-worker --no-focus)
worker_pane=$(printf '%s' "$worker_json" | jq -r '.result.root_pane.pane_id')
worker_command="FM_DELEGATED_WORKER=1 pi --model openai-codex/gpt-5.4 --thinking high --no-session -p \"\$(cat '$WORKER_DIR/worker-prompt.txt')\""
"$HERDR_LAB_HELPER" run "$HERDR_LAB_SESSION" pane send-text "$worker_pane" "$worker_command"
"$HERDR_LAB_HELPER" run "$HERDR_LAB_SESSION" pane send-keys "$worker_pane" Enter
```

The Pi worker prompt required exactly one artifact containing five lines and prohibited invoking another agent.
The second mate polled for the artifact, compared its exact bytes, and returned only after verification.

## Bounded evidence

The worker launch command captured from its isolated pane was:

```text
FM_DELEGATED_WORKER=1 pi --model openai-codex/gpt-5.4 --thinking high --no-session -p <worker prompt>
```

The isolated worker wrote:

```text
layer=isolated-worker
tool=pi
provider=openai-codex
model=gpt-5.4
result=returned-through-second-mate
```

The native-Claude second mate returned this correlated result:

```text
done: corr=duo-live-proof native-Claude second mate verified Pi/openai-codex/gpt-5.4 worker evidence
```

The bounded pane inventory contained exactly two proof workspaces:

```text
duo-claude-secondmate cwd=<task-worktree>/.scratch-duo-proof/secondmate agent=claude
duo-gpt-worker cwd=<task-worktree>/.scratch-duo-proof/worker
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

This proves the supported Duo provider mapping in the full responsibility chain without relying on the native Codex CLI.
