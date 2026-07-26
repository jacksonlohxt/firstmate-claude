<h1 align="center">Firstmate Claude</h1>

<h3 align="center">One captain, one primary Firstmate, one persistent Claude second mate, and the smallest effective isolated Claude worker crew.</h3>

> [!IMPORTANT]
> Firstmate Claude is an independent MIT-licensed community distribution of [kunchenguid/firstmate](https://github.com/kunchenguid/firstmate).
> It is not an official upstream Firstmate release and is not endorsed or supported by the upstream maintainers.

## What it is

Firstmate Claude is an agent distribution for developers who have native Claude Code access and nothing else.
You talk only to the primary Firstmate.
Normal remote-backed work follows one responsibility chain:

```text
captain -> native-Claude primary Firstmate -> persistent native-Claude second mate -> one isolated native-Claude worker
```

The primary owns intake, routing, captain decisions, and final reporting.
The second mate owns one durable project or domain scope and supervises the work.
An isolated worker performs each implementation, investigation, plan, reproduction, or audit.
One worker is the normal crew size, with additional workers used only for genuinely independent subtasks.

Every layer runs on native Claude Code.
Workers use Opus, Sonnet, or Haiku according to task complexity while keeping the smallest effective crew.

Direct PR is the standard delivery path.
The worker runs the project's relevant checks, pushes its feature branch, and opens a PR.
Every PR merge still requires the captain's explicit approval.
The no-mistakes pipeline remains available only when a project or task explicitly opts in.

Firstmate Claude keeps unrelated upstream adapters (`codex`, `opencode`, `pi`, `grok`) in the code where doing so lowers synchronization risk, but they sit outside the supported product surface:

- Every supported worker, second mate, and primary runs on native Claude Code.
- The `config/claude-profile=v1` marker makes the launcher refuse any non-Claude harness or provider-qualified model.
- The standard setup does not require Pi, an OpenAI/Codex subscription, the native Codex CLI, Grok, or quota balancing.

## Prerequisites

Firstmate Claude currently targets macOS and Linux.
Before setup, install and authenticate:

- [Claude Code](https://docs.anthropic.com/en/docs/claude-code) with native Claude access to Opus, Sonnet, and Haiku.
- Git.
- [GitHub CLI](https://cli.github.com/) authenticated with `gh auth login`.
- tmux for the reference session backend.

The first session checks the remaining toolchain and asks before installing supported missing tools.
No-mistakes is not required unless an explicit no-mistakes project or task exists.
`quota-axi` is not required unless you deliberately configure a `quota-balanced` dispatch selector.

## Authenticate Claude

Authenticate Claude Code using its normal native login flow, then confirm the CLI opens successfully:

```sh
claude
```

Claude Code stores and refreshes its own credential outside this repository.
Firstmate Claude never copies or writes it.

## Install and configure

```sh
gh auth login
git clone https://github.com/jacksonlohxt/firstmate-claude.git
cd firstmate-claude
bin/fm-claude-setup.sh
bin/fm-claude-setup.sh --check
```

The setup command is safe and idempotent.
It writes only these documented gitignored local configuration files:

- `config/claude-profile`
- `config/crew-harness`
- `config/secondmate-harness`
- `config/crew-dispatch.json`

It never writes credentials, `data/`, `state/`, project clones, captain preferences, or operational history.
Matching files remain byte-identical on repeated runs.
A divergent existing file is reported and never overwritten.
The public source defaults are under [`docs/examples/`](docs/examples/).

The installed defaults select native Claude Sonnet at high effort for the persistent second mate and route only native Claude workers across Opus, Sonnet, and Haiku.

## First launch

Launch the primary from the repository root with native Claude Code:

```sh
claude
```

Approve the repository's tracked Claude hooks if Claude asks.
The session-start hook tells the primary to run the one startup command before doing fleet work.
The primary checks tools and GitHub authentication, asks before any supported installation, and then waits for your request.

A useful first request is:

```text
Set up a persistent second mate for my remote-backed projects, then add <repository URL> and fix <specific issue>.
```

The primary proposes any outward-facing or destructive choice before acting.
Once the scope exists, later matching requests route through that second mate automatically.

## Model routing

The tracked dispatch profile in [`docs/examples/crew-dispatch.json`](docs/examples/crew-dispatch.json) is natural-language policy, not a keyword router.
The active Firstmate reads the rules with judgment and passes one concrete native-Claude model and effort to each worker launch.
The public defaults are:

| Work | Model | Effort |
| ---- | ----- | ------ |
| Narrow mechanical change (rename, formatting, typo, file gathering) | Haiku | low |
| Focused, well-scoped bug fix in a known area | Sonnet | high |
| Substantial feature or multi-file implementation | Opus | high |
| Deep architecture, security-sensitive, or ambiguous investigation/design | Opus | xhigh |
| Anything else (default) | Sonnet | medium |

Edit `config/crew-dispatch.json` to change the policy.
The `config/claude-profile=v1` marker refuses any non-Claude harness or provider-qualified model in both the primary and inherited second-mate home, so the routing stays native-Claude-only.

Generated worker instructions also defend the identity boundary.
A worker inside this repository treats `AGENTS.md` as repository guidance, not as permission to become a primary Firstmate, and primary startup refuses to run in a delegated worker process.

## Projects and second mates

Normal remote-backed work preserves all three responsibility layers.
Ask the primary to create a persistent second mate with a natural-language scope, then add projects to it:

```text
Create a second mate for my backend services, then add https://github.com/me/api and investigate the flaky checkout test.
```

The primary does not skip directly to a worker when a fitting second-mate scope exists.
If no scope fits, it asks to create one instead of silently flattening the chain.
Local-only work and an explicit captain redirect may remain in the primary home.

## Direct PR flow

Direct PR is the default for unannotated projects and tasks.
The standard flow is:

1. The second mate creates task instructions and launches one isolated worker.
2. The worker implements the task and runs relevant project test, lint, and build commands.
3. The worker pushes only its feature branch and opens a PR with `gh-axi`.
4. The primary reports the full PR URL and outcome to the captain.
5. The captain explicitly approves that specific PR before Firstmate can merge it.

A red PR is never merged.
The optional `+yolo` posture does not remove Firstmate Claude's explicit captain approval requirement for PR merges.

## Optional no-mistakes

No-mistakes remains available as an explicit opt-in for a project or one task.
Mark a project `[no-mistakes]` in the local project registry or scaffold a task with `bin/fm-brief.sh ... --mode no-mistakes`.
Only then does bootstrap require a compatible no-mistakes installation and the worker follow that pipeline.
Direct-PR work never invokes no-mistakes automatically.

## Architecture and configuration

The complete operating contract is [`AGENTS.md`](AGENTS.md).
Human-facing references are:

- [`docs/architecture.md`](docs/architecture.md) for the responsibility chain, task lifecycle, supervision, and delivery modes.
- [`docs/configuration.md`](docs/configuration.md) for operational homes, dispatch profiles, the native-Claude profile marker, and local files.
- [`docs/claude-live-proof.md`](docs/claude-live-proof.md) for the bounded live three-layer verification record.
- [`docs/tmux-backend.md`](docs/tmux-backend.md) for the reference visible session backend.
- [`docs/herdr-backend.md`](docs/herdr-backend.md), [`docs/zellij-backend.md`](docs/zellij-backend.md), [`docs/orca-backend.md`](docs/orca-backend.md), and [`docs/cmux-backend.md`](docs/cmux-backend.md) for experimental backends retained from upstream.
- [`CONTRIBUTING.md`](CONTRIBUTING.md) for repository checks and contribution workflow.

## Synchronizing upstream

Firstmate Claude and [Firstmate Duo](https://github.com/jacksonlohxt/firstmate-duo) are two editions of the same distribution family: both start from the upstream `kunchenguid/firstmate` history and keep a small, well-owned product patch on top of it.
They are not automatically synchronized with each other or with upstream; a maintainer pulls upstream work into each edition deliberately through a review branch:

```sh
git remote add upstream https://github.com/kunchenguid/firstmate.git
git fetch upstream
git checkout -b sync/upstream-YYYY-MM-DD
git merge --no-ff upstream/main
bin/fm-lint.sh
bin/fm-test-run.sh --all
```

Resolve conflicts by preserving upstream safety fixes and reapplying only the narrow native-Claude product contract (the `config/claude-profile` marker, the Claude-only dispatch defaults, the setup command, and this distribution's docs).
Push the synchronization branch to the Firstmate Claude fork and review it through a PR.
Never push to the upstream remote.

## Troubleshooting

### A worker launch reports an unsupported pairing

Run `bin/fm-claude-setup.sh --check`.
Every worker profile must use the `claude` harness with a native Claude model such as `opus`, `sonnet`, or `haiku`.
Do not substitute Pi, the native Codex CLI, or Grok.

### Setup refuses an existing config file

The refusal protects local choices.
Compare the file with its counterpart in `docs/examples/`, decide which values you want, and edit it deliberately.
The setup command never overwrites divergent local configuration.

### No second mate matches a project

Ask the primary to create a persistent second mate with a natural-language scope covering that project or domain.
Normal remote-backed work intentionally does not bypass this layer.

### Claude or GitHub authentication fails

Complete the native Claude login or `gh auth login` in your own terminal, then restart the primary session.
Firstmate Claude never writes credentials for you.

### Bootstrap reports a missing quota-axi

That only happens when your `config/crew-dispatch.json` configures a `quota-balanced` selector.
Remove that selector to stay native-Claude-only, or install `quota-axi` if you deliberately balance multiple vendors.

## Limitations

- Firstmate Claude assumes native Claude Code access to Opus, Sonnet, and Haiku.
- tmux is the reference backend; other retained upstream backends are experimental.
- The native Codex CLI, Pi, Grok, OpenCode, and other retained upstream adapters are outside the supported Firstmate Claude setup.
- The distribution does not create GitHub releases or publish packages as part of normal development delivery.

## Contributing

Contributions are welcome through feature-branch PRs.
Direct PR is the standard repository contribution path, and every merge requires explicit approval of that PR.
See [`CONTRIBUTING.md`](CONTRIBUTING.md).

## License and attribution

Firstmate Claude is distributed under the MIT License in [`LICENSE`](LICENSE).
The original upstream copyright and license notice are preserved.
Upstream Firstmate is maintained at [kunchenguid/firstmate](https://github.com/kunchenguid/firstmate).
