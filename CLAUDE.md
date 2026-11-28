# Rheo — working notes for Claude

A physics-led game engine in C# on .NET 10, built so Tyler and Claude can make their own games on it. Named for
rheology. No engine code exists yet: the repo holds decisions, a roadmap and the harness Phase 0 is building.

## Where things are

- `docs/roadmap.md` — the phases, what is decided, what is leaning, what is out of scope, and the open decisions.
  Read it before proposing work; a new decision is written there (or where it says) in the same pass.
- `Rheo.slnx` — the solution: `src/Rheo` and `tests/Rheo.Tests`, placeholders until Phase 1 decides the layout.
- `pwsh tools/verify.ps1` — the one check: the SDK, a locked restore, a non-incremental build at 0 warnings, the
  tests. CI runs the same script on every pull request (`.github/workflows/ci.yml`, the `verify` job).
- `.github/rulesets/main.json` — the wall around `main`, as GitHub is told it. A change to the wall is a change
  to this file, applied with `gh api` on Tyler's ask.
- The backlog is GitHub Issues on `gauss8/Rheo`, read with `gh issue list`. No to-do files in the repo. A
  roadmap phase is a milestone. An issue is written from a template in `.github/ISSUE_TEMPLATE/`, a pull
  request from `.github/pull_request_template.md`.
- `.github/dependabot.yml` — the weekly version updates: NuGet, the workflow's actions, the SDK pin.
- `CLAUDE.local.md` (untracked) — this PC's private pointers, the earlier harness's path among them.

## Decided, 2026-11-28

- **C# on .NET 10.** Not C++ or Rust.
- **git and GitHub: `github.com/gauss8/Rheo`.** Commits carry the repo's own identity (`Gauss8`, the GitHub
  noreply address) and pushes use the `gauss8` credential; never another account or identity on this PC.
- **Squash merge only.** One pull request per issue, on a branch named `NN-kebab-title` for issue NN. The pull
  request's title becomes the one commit on `main`, so it is written as that commit's subject, and its
  description says why and ends `Closes #NN`. A Dependabot pull request needs no issue.
- **Claude merges a pull request only when Tyler's message asks, and only once the verify check is green.**
  Opening the pull request is not a merge request.
- **Tests: the physics and math core is written test-first.** Everything else (renderer, window, game code) gets
  a test with a bug's fix or when Tyler's message asks for one.
- **MIT**, in `LICENSE`.
- **LF line endings**, by `.gitattributes`. No normalizing hook.
- **The harness is modeled on Tyler's earlier one, improved where that is easy** (`docs/roadmap.md`, Phase 0). A
  rule from the earlier harness applies here only once it is written in this repo.
- **Harness, then design, then engine.** No engine code before the roadmap's Phase 1 decisions are written down.
  3D-first and "both rigid and soft physics" are Tyler's leanings, not decisions, until then.

## Where a rule lives

- A rule a check can decide is a gate (the build, an analyzer, `tools/house-rules/`, house-check, a test), and
  the gate's own message states it. It is not repeated in prose.
- Prose is for principles: a judgment no check decides. This file holds the principles that apply to the whole
  repo. A directory that is a layer or a function of the engine has its own `CLAUDE.md` for the principles
  specific to it.

## Public repo

`gauss8/Rheo` is public. Nothing tracked names an employer, a work account, a work project or a path under a
user folder; that kind of pointer goes in `CLAUDE.local.md`.

## Agents

- Every subagent call and agent brief names its model: `haiku`, `sonnet` or `opus`, nothing higher, never
  `inherit`, and no forks. A call that names none inherits the session's model, which may be a higher tier.
- Subagents never drive a live window. Look, feel and frame pacing are Tyler's to check, in person.
