<h1 align="center">Firstmate Duo</h1>

<h3 align="center">One captain, one primary Firstmate, one persistent Claude second mate, and the smallest effective isolated worker crew.</h3>

> [!IMPORTANT]
> Firstmate Duo is an independent MIT-licensed community distribution of [kunchenguid/firstmate](https://github.com/kunchenguid/firstmate).
> It is not an official upstream Firstmate release and is not endorsed or supported by the upstream maintainers.

## What it is

Firstmate Duo is an agent distribution for developers who have native Claude Code access and OpenAI Codex subscription access through Pi.
You talk only to the primary Firstmate.
Normal remote-backed work follows one responsibility chain:

```text
captain -> native-Claude primary Firstmate -> persistent native-Claude second mate -> one isolated Claude or Pi/OpenAI-Codex worker
```

The primary owns intake, routing, captain decisions, and final reporting.
The second mate owns one durable project or domain scope and supervises the work.
An isolated worker performs each implementation, investigation, plan, reproduction, or audit.
One worker is the normal crew size, with additional workers used only for genuinely independent subtasks.

Direct PR is the standard delivery path.
The worker runs the project's relevant checks, pushes its feature branch, and opens a PR.
Every PR merge still requires the captain's explicit approval.
The no-mistakes pipeline remains available only when a project or task explicitly opts in.

Firstmate Duo keeps unrelated upstream adapters where doing so lowers synchronization risk, but its supported product surface is deliberately narrower:

- Claude models run only through native Claude Code.
- OpenAI GPT and Codex models run only through Pi with an explicit `openai-codex/...` model path.
- The standard setup does not require Grok, a Grok account, or the native Codex CLI.

## Prerequisites

Firstmate Duo currently targets macOS and Linux.
Before setup, install and authenticate:

- [Claude Code](https://docs.anthropic.com/en/docs/claude-code) with native Claude access.
- [Pi](https://pi.dev) with a ChatGPT Plus or Pro subscription available for OpenAI Codex OAuth.
- Git.
- [GitHub CLI](https://cli.github.com/) authenticated with `gh auth login`.
- tmux for the reference session backend.

The first session checks the remaining toolchain and asks before installing supported missing tools.
No-mistakes is not required unless an explicit no-mistakes project or task exists.

## Authenticate Claude and Pi

Authenticate Claude Code using its normal native login flow, then confirm the CLI opens successfully:

```sh
claude
```

Install Pi if needed:

```sh
npm install -g --ignore-scripts @earendil-works/pi-coding-agent
```

Open Pi, run `/login`, and select **ChatGPT Plus/Pro (Codex)**.
Pi stores and refreshes that OAuth credential in its own user configuration outside this repository.
Firstmate Duo never copies or writes it.

Confirm that Pi can see the subscription model catalog:

```sh
pi --list-models openai-codex
```

At least one `openai-codex/...` model must be listed before routing a GPT worker.

## Install and configure

```sh
gh auth login
git clone https://github.com/jacksonlohxt/firstmate-duo.git
cd firstmate-duo
bin/fm-duo-setup.sh
bin/fm-duo-setup.sh --check
```

The setup command is safe and idempotent.
It writes only these documented gitignored local configuration files:

- `config/duo-profile`
- `config/crew-harness`
- `config/secondmate-harness`
- `config/crew-dispatch.json`

It never writes credentials, `data/`, `state/`, project clones, captain preferences, or operational history.
Matching files remain byte-identical on repeated runs.
A divergent existing file is reported and never overwritten.
The public source defaults are under [`docs/examples/`](docs/examples/).

The installed defaults select native Claude Sonnet at high effort for the persistent second mate.
Worker profiles use native Claude for Claude models and Pi with `openai-codex/gpt-5.4` for GPT work, with optional quota-balanced selection for broad tasks.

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

## Routing behavior

Normal remote-backed work preserves all three responsibility layers.
The primary does not skip directly to a worker when a fitting second-mate scope exists.
If no scope fits, it asks to create one instead of silently flattening the chain.
Local-only work and an explicit captain redirect may remain in the primary home.

The tracked dispatch profile is natural-language policy, not a keyword router.
The active Firstmate chooses the best matching rule with judgment and passes a concrete harness, model, and effort to the worker launch.
The `config/duo-profile=v1` marker makes the launcher reject unsupported provider-to-tool pairings in both the primary and inherited second-mate home.

Generated worker instructions also defend the identity boundary.
A worker inside this repository treats `AGENTS.md` as repository guidance, not as permission to become a primary Firstmate, and primary startup refuses to run in a delegated worker process.

## Direct PR flow

Direct PR is the default for unannotated projects and tasks.
The standard flow is:

1. The second mate creates task instructions and launches one isolated worker.
2. The worker implements the task and runs relevant project test, lint, and build commands.
3. The worker pushes only its feature branch and opens a PR with `gh-axi`.
4. The primary reports the full PR URL and outcome to the captain.
5. The captain explicitly approves that specific PR before Firstmate can merge it.

A red PR is never merged.
The optional `+yolo` posture does not remove Firstmate Duo's explicit captain approval requirement for PR merges.

## Optional no-mistakes

No-mistakes remains available as an explicit opt-in for a project or one task.
Mark a project `[no-mistakes]` in the local project registry or scaffold a task with `bin/fm-brief.sh ... --mode no-mistakes`.
Only then does bootstrap require a compatible no-mistakes installation and the worker follow that pipeline.
Direct-PR work never invokes no-mistakes automatically.

## Architecture and configuration

The complete operating contract is [`AGENTS.md`](AGENTS.md).
Human-facing references are:

- [`docs/architecture.md`](docs/architecture.md) for the responsibility chain, task lifecycle, supervision, and delivery modes.
- [`docs/configuration.md`](docs/configuration.md) for operational homes, dispatch profiles, provider mapping, and local files.
- [`docs/duo-live-proof.md`](docs/duo-live-proof.md) for the bounded live three-layer verification record.
- [`docs/tmux-backend.md`](docs/tmux-backend.md) for the reference visible session backend.
- [`docs/herdr-backend.md`](docs/herdr-backend.md), [`docs/zellij-backend.md`](docs/zellij-backend.md), [`docs/orca-backend.md`](docs/orca-backend.md), and [`docs/cmux-backend.md`](docs/cmux-backend.md) for experimental backends retained from upstream.
- [`CONTRIBUTING.md`](CONTRIBUTING.md) for repository checks and contribution workflow.

## Synchronizing upstream

The distribution starts from the upstream `kunchenguid/firstmate` history and keeps the Duo patch intentionally focused.
Maintainers should add a read-only upstream remote and synchronize through a review branch:

```sh
git remote add upstream https://github.com/kunchenguid/firstmate.git
git fetch upstream
git checkout -b sync/upstream-YYYY-MM-DD
git merge --no-ff upstream/main
bin/fm-lint.sh
bin/fm-test-run.sh --all
```

Resolve conflicts by preserving upstream safety fixes and reapplying only the narrow Duo product contract.
Push the synchronization branch to the Duo fork and review it through a PR.
Never push to the upstream remote.

## Troubleshooting

### Pi shows no OpenAI Codex models

Run Pi interactively, use `/login`, and select **ChatGPT Plus/Pro (Codex)**.
Then run `pi update --models` and retry `pi --list-models openai-codex`.
A ChatGPT Plus or Pro subscription is required.

### A worker launch reports an unsupported Duo pairing

Run `bin/fm-duo-setup.sh --check`.
Claude profiles must use the `claude` harness.
Pi profiles must name an explicit `openai-codex/...` model.
Do not substitute the native Codex CLI.

### Setup refuses an existing config file

The refusal protects local choices.
Compare the file with its counterpart in `docs/examples/`, decide which values you want, and edit it deliberately.
The setup command never overwrites divergent local configuration.

### No second mate matches a project

Ask the primary to create a persistent second mate with a natural-language scope covering that project or domain.
Normal remote-backed work intentionally does not bypass this layer.

### Claude or GitHub authentication fails

Complete the native Claude login or `gh auth login` in your own terminal, then restart the primary session.
Firstmate Duo never writes credentials for you.

## Limitations

- Firstmate Duo assumes access to both native Claude Code and Pi's OpenAI Codex subscription provider.
- tmux is the reference backend; other retained upstream backends are experimental.
- Pi model catalogs evolve, so operators may update the public `openai-codex/...` model choice when a configured model is retired.
- The native Codex CLI, Grok, OpenCode, and other retained upstream adapters are outside the supported Duo setup.
- The distribution does not create GitHub releases or publish packages as part of normal development delivery.

## Contributing

Contributions are welcome through feature-branch PRs.
Direct PR is the standard repository contribution path, and every merge requires explicit approval of that PR.
See [`CONTRIBUTING.md`](CONTRIBUTING.md).

## License and attribution

Firstmate Duo is distributed under the MIT License in [`LICENSE`](LICENSE).
The original upstream copyright and license notice are preserved.
Upstream Firstmate is maintained at [kunchenguid/firstmate](https://github.com/kunchenguid/firstmate).
