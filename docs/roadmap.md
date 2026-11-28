# Roadmap

Written 2026-11-28. A phase's body is point-in-time; a dated status line added under its heading beats the body.

Rheo is a physics-led game engine in C# on .NET 10, built so we can make our own games on it. The order of work
is fixed: **harness, then design, then engine**. No engine code is written before Phase 1's decisions are
written down.

## Decided

| Decision | Choice | Why |
|---|---|---|
| Name | Rheo, after rheology | Tyler's, 2026-11-28 |
| Language | C# on .NET 10 (SDK pinned by `global.json`) | Tyler's working language; the earlier harness carries over; fast iteration |
| Source control | git and GitHub, `gauss8/Rheo` | A personal project on a personal account, where hosted CI runners work |
| Backlog | GitHub Issues; a phase is a milestone | Nothing to parse or move by hand; an issue, its pull request and its commit link themselves |
| Visibility | Public | `main` can require the verify check for free and CI minutes are unmetered; the cost is the public-repo rule in `CLAUDE.md` |
| Licence | MIT, in `LICENSE` | Tyler's, 2026-11-28 |
| Merging | Squash merge only, one pull request per issue | `main` reads as one commit per change |
| Who merges | Claude, only when Tyler's message asks and the verify check is green | The same rule as a commit or a push: nothing reaches `main` that Tyler did not ask for |
| Test policy | The physics and math core is written test-first, with scenario tests from Phase 3. Everything else gets a test with a bug's fix or on Tyler's ask | A solver regression is invisible until something explodes; a renderer's real check is Tyler's eyes |
| Line endings | LF, by `.gitattributes` | No normalizing hook to maintain |
| Agent models | Each brief names `haiku`, `sonnet` or `opus`; never `inherit` | `inherit` follows the session's model, which can be a tier too high |
| Harness model | Tyler's earlier harness, improved where that is easy | One check, rules as gates, purpose-built agents |
| Order | Harness → design → engine | Design questions are settled once the harness can hold their answers |

## Leaning, settled in Phase 1

- **3D first.** Tyler's lean on 2026-11-28; the design phase confirms it or picks 2D.
- **Both kinds of physics**: rigid bodies, and particles / soft matter. Which comes first is a Phase 1 question;
  this roadmap assumes rigid first, because a soft-matter layer needs the collision and solver core under it.

## What we build and what we wrap

The engine's own code is the physics, the math it needs, the renderer, the scene and the game loop. It wraps,
and does not rewrite, the operating-system layer: window, input devices, the GPU API, audio output, image and
mesh decoding. Phase 1 confirms the line and picks the libraries.

## Phases

Sizes are estimates for evenings-and-weekends work with Claude doing most of the typing. They are guesses until
Phase 2 gives a real pace; each phase's exit is what counts.

### Phase 0 — Harness (1 to 2 weeks)

Everything a change passes through, working on an empty solution before any engine code exists.

#### What changes from the earlier harness

The earlier harness grew its tools one incident at a time, on a host where CI could not run. Rheo starts from
what those tools were for.

| Earlier harness | Rheo | What it removes |
|---|---|---|
| CI's runners were off, so the pre-push hook was the only gate and guards kept pushes honest | **CI is the gate.** `tools/verify.ps1` runs on every pull request, and `main` takes a merge only when it passed. The pre-push hook still runs verify, as early feedback nothing depends on | The push, tree, no-verify and turn's-end guards |
| One markdown file per to-do, a script to list them, a commit-subject format the script parsed | **GitHub Issues.** An issue template holds the same sections (the work, its evidence, not in scope, playtest checks); a milestone is a phase; a pull request says `Closes #NN` | The to-do script, the `finished/` folder, the subject parser and its hook |
| Merge commits only, because the script found a to-do's sha by its subject | **Squash merge.** The pull request's title is the commit on `main`; a branch's own commits are free-form and vanish | The never-squash rule; the commit-msg hook only strips the session trailer |
| A hook rewrote every edited file to CRLF, and a guard kept shells from running it | **LF by `.gitattributes`** and `.editorconfig` | The normalizer and its guard |
| Each hook was a shell one-liner inside `settings.json`, juggling exit codes | **One entry point**, `python tools/hook.py <event>`: `settings.json` holds one short line per event and the logic lives in a file that can be read and run | The shell inside JSON |
| A guard script parsed every shell command against a dozen rules | **Permissions first.** `settings.json` asks before a commit or push and denies a forced push, a hard reset, an amend. A parsed guard is written after a real incident, not before | Most of the guard script on day one |
| Seventeen agents, several on `inherit` | **Four to start**: scout and verifier on `haiku`, reviewer and design-reviewer on `sonnet`. A builder is added the third time a kind of work repeats | Agents nobody has needed yet |
| The checkout doctor asked NuGet for vulnerable and outdated packages | **Dependabot** for NuGet and for the workflow's actions, grouped weekly | That half of the doctor |
| A rule was prose first and a check later; prose budgets were added to keep it small | **Gate, then pattern, then principle, from the first rule.** `CLAUDE.md` holds what no check can | The backlog of prose to convert |

Two things the Issues move costs, and where they go instead:

- An agent reads the backlog with `gh`, so it needs the network and a signed-in `gh`. The harness's doctor
  checks both.
- An issue closes and scrolls away, so a decision that must outlive it is written in `docs/decisions/`, one
  short file each: only a decision that is hard to reverse, surprising without its context, and a real
  trade-off. Phase 1 will write the first batch.

#### What Phase 0 builds

| Piece | What it does |
|---|---|
| `global.json`, `Directory.Build.props`, `Directory.Packages.props`, lock files | SDK pin, warnings as errors, central package versions, locked restores |
| `.editorconfig` | LF, width, and each analyzer rule's severity with its reason |
| Analyzers: .NET's own and SonarAnalyzer.CSharp | A noisy rule is turned off in `.editorconfig` with its reason |
| The empty solution: one library project, one xUnit test project | Something for the check to build and run |
| `tools/verify.ps1` | The one check: locked restore, non-incremental build at 0 warnings, tests, house-check. Runs the same locally and in CI |
| `.github/workflows/ci.yml` | verify on every pull request, on a Linux runner; a Windows job joins when the window layer lands |
| `.github/ISSUE_TEMPLATE/`, a pull request template, labels, milestones | The backlog's shape: kinds (`feature`, `defect`, `hygiene`), `playtest-owed`, one milestone per phase |
| Repository settings, `.github/rulesets/main.json` | Squash merge only, title and body from the pull request, branch deleted on merge, `main` requires the verify check |
| `.github/dependabot.yml` | NuGet, actions, the ast-grep pin and the SDK pin |
| `tools/hook.py`, `.claude/settings.json` | Permissions, and the session-start and after-edit hooks |
| `tools/doctor.py` | Before branching: the checkout's state, `gh` signed in as the right account, branches whose pull request merged |
| `tools/house-check.py`, `tools/house-rules/` (ast-grep) | Starts with the rules already decided (agent models, public-repo words); a rule joins when it is learned |
| `tools/hooks/pre-push`, `commit-msg` | verify before a push; strip the session trailer |
| `.claude/agents/`, `.claude/skills/` | The four agents; skills for filing an issue, landing it, opening its pull request, and merging it |
| `docs/` | `README.md`, `roadmap.md`, `decisions/`, `reference/glossary.md`, `design/` |

#### How the pieces work: on this PC

Checked against Claude Code's documentation on 2026-11-28; a line marked *confirm* is settled by the issue that
builds it.

**Hooks.** `settings.json` holds one exec-form line per event, with no shell and so no quoting:
`"command": "python", "args": ["${CLAUDE_PROJECT_DIR}/tools/hook.py", "<event>"]` (*confirm*: the documented
example is `node`). Two events to start:

| Event | What `hook.py` does | How it reports |
|---|---|---|
| `session-start` (startup, resume, clear, compact) | Runs the doctor's offline checks | Plain stdout, which Claude Code adds to the context; always exit 0 |
| `post-edit` (after Edit or Write) | Runs house-check on the one file named by `tool_input.file_path` | A hit is exit 2 with the hit on stderr, which Claude sees |

A crash inside `hook.py` exits 1 and says the hook itself failed, so a broken hook is never read as a rule hit.

**Permissions.** Deny is read before ask, and ask before allow. Each rule is written twice, as `Bash(...)` and
as `PowerShell(...)`.

| List | Commands |
|---|---|
| Deny | A forced push, `git reset --hard`, `git commit --amend` |
| Ask | `git commit`, `git push`, `git rebase`, `gh pr create`, `gh pr merge`, `gh issue create` |
| Allow | `pwsh tools/verify.ps1`, `python tools/doctor.py`, `python tools/house-check.py`, and `gh`'s read-only `issue` and `pr` commands |

Claude Code's documentation says these patterns cover the usual spelling of a command and are not a security
boundary. The wall around `main` is GitHub's ruleset, which no local spelling gets past.

**Git hooks.** `pre-push` runs verify as early feedback; CI is the gate, so skipping it loses nothing.
`commit-msg` deletes any `Claude-Session:` line and runs the private-words check on the message. Both are
switched on once per clone by `git config core.hooksPath tools/hooks`, and the doctor says when that is unset.

**The doctor.** Each `!!` line names its fix:

- the branch against `origin/main`, and uncommitted work sitting on `main`;
- `gh`'s signed-in login equals the owner in `origin`'s URL. `gh` keeps one active account per PC, not per
  repo, so this is the check that stops an issue or pull request opened as the wrong account. The tool reads
  the owner from the remote, so no account name is written in it;
- the commit identity is a noreply address, and the credential user is pinned to the same owner;
- `core.hooksPath`, an SDK that satisfies `global.json`, ast-grep at its pin;
- local branches whose pull request merged; `--clean` removes them.

**House-check.** A rule is one function with an id, tagged `(checked: id)` where the prose states it. The first
rules:

| Id | What it refuses | Runs |
|---|---|---|
| `agent-model` | An agent file with no `model:` line, or one outside `haiku`, `sonnet`, `opus`. An omitted model falls back to the session's | Everywhere |
| `user-path` | A path under a user folder in a tracked file | Everywhere |
| `private-words` | A word from this PC's list of names that stay out of a public repo | This PC only |
| `silence` | `#pragma warning disable`, `NoWarn` or `SuppressMessage`: a rule is turned off in `.editorconfig`, with its reason | Everywhere |

The private-words list cannot be tracked, because tracking it would publish the words. It lives in an ignored
file beside `CLAUDE.local.md`, so CI never sees it. It runs where a leak starts: after an edit, on a commit
message, before a push, and on an issue's or pull request's text before it is filed
(`house-check.py --text <file>`).

**Agents.** Four files, each naming its model. All four are read-only
(`disallowedTools: Edit, Write, NotebookEdit, Agent`).

| Agent | Model | Job |
|---|---|---|
| `scout` | `haiku` | Locates code; reports paths, never verdicts |
| `verifier` | `haiku` | Runs verify and quotes every failure verbatim |
| `reviewer` | `sonnet` | Reads a branch's diff for what breaks; it gets the code and the issue, not the author's view |
| `design-reviewer` | `sonnet` | Reads a plan against today's source before anything is built |

**Skills.**

| Skill | What it does | Who starts it |
|---|---|---|
| `/file-issue` | Fills the issue template, checks the text, files it with its labels and milestone | Claude or Tyler |
| `/land-issue` | The gate before a pull request: verify, the reviewer, docs and decisions updated in the same pass | Claude or Tyler |
| `/open-pr` | Commits, pushes, opens the pull request: title as the commit subject, body ending `Closes #NN` | Tyler's typed line only |
| `/merge-pr` | Squash-merges once the verify check is green, then pulls `main` and removes the branch | Tyler's typed line only |

The two that reach GitHub's history set `disable-model-invocation: true`, so nothing but a line Tyler types
starts them.

#### How the pieces work: on GitHub

Checked against GitHub's, Microsoft's and xUnit's documentation on 2026-11-28. Several answers were not in any
primary source; each is marked *confirm* and names the issue that settles it.

**The SDK pin.** `global.json` names one exact SDK with `rollForward: disable`, so this PC and CI compile with
the same compiler and the same analyzers, and "0 warnings" means the same thing in both. Microsoft recommends
the same setting wherever lock files are used. Dependabot's `dotnet-sdk` updates move the pin (*confirm*, #3).

**Tests.** xUnit v3 (4.x) on Microsoft.Testing.Platform: `global.json` sets
`"test": { "runner": "Microsoft.Testing.Platform" }`, and verify runs
`dotnet test --solution Rheo.slnx --no-build` (*confirm* that a `.slnx` works there, #1).

**CI.** One job named `verify`, on `ubuntu-latest`, which already carries PowerShell 7 and Python 3.

- It runs on every pull request, with no path filter: a required check that never runs would block a
  docs-only pull request for good.
- `actions/checkout` and `actions/setup-dotnet` (reading `global.json`) are pinned by commit, and Dependabot
  moves the pins.
- ast-grep is pinned in `tools/requirements.txt`. CI installs from that file and house-check compares the
  installed version against it, so the pin has one owner.
- Permissions are `contents: read`; there are no secrets.

**The wall around `main`.** A ruleset kept in the repo as `.github/rulesets/main.json` and applied with
`gh api`:

- a pull request is required, with no approvals, since a solo owner cannot approve their own;
- the `verify` check is required, on a branch that is up to date with `main`;
- forced pushes and deletion are blocked;
- nobody is on the bypass list, so changing the wall means editing the ruleset on purpose.

It is applied after the pull request that adds CI has merged, because GitHub offers a check as required only
once it has run. *Confirm*, #2: that a zero-approval rule and an empty bypass list behave this way for the
owner.

**Merge settings.** Squash only, the branch deleted on merge, and the default message taken from the pull
request's title and description.

**The commit on `main`.** `/merge-pr` passes the subject and body to `gh pr merge --squash` itself: the pull
request's title, then its description, then the one co-author trailer. GitHub's own defaults are not relied on,
because how it carries trailers under this setting is undocumented. *Confirm*, #1: the first merge reads
`main`'s commit and checks it has exactly one trailer.

**Issues.** Markdown templates, not YAML forms, because `gh` reads only markdown ones. `gh` also refuses
`--template` together with `--body-file` and ignores a template's labels, so `/file-issue` reads the template
file itself, fills it, checks the text, and files it with `--body-file`, `--label` and `--milestone`. One
template holds the four sections (the work, its evidence, not in scope, playtest checks); a defect's adds what
happens and what should.

**Labels and milestones.** `feature`, `defect`, `hygiene`, `playtest-owed`, and one milestone per phase,
created once with `gh` during the bootstrap. They are one-off commands, not a tool.

**Dependabot.** Weekly and grouped, for NuGet, the workflow's actions, `tools/requirements.txt` and the SDK
pin. A Dependabot pull request needs no issue: the one exception to one pull request per issue. *Confirm*, #3:
whether it rewrites `packages.lock.json`. If it does not, its pull request fails the locked restore, and the
fix is one unlocked restore pushed to its branch.

#### Build order

The bootstrap is the only push straight to `main`: what the tree holds today (`README.md`, `LICENSE`,
`CLAUDE.md`, `.gitattributes`, `.gitignore`, this roadmap). Then the merge settings, labels and milestones are
set with `gh`, and the issues below are filed. Every later change is an issue, a branch and a pull request.

| Issue | What lands | What it settles |
|---|---|---|
| #1 The empty solution | `global.json`, the three `Directory.*` files, `.editorconfig`, the analyzers, `Rheo.slnx`, `src/Rheo`, `tests/Rheo.Tests`, lock files | SonarAnalyzer on .NET 10; `dotnet test` on a `.slnx`; the trailer on the first squash commit |
| #2 verify and CI | `tools/verify.ps1`, `ci.yml`, the ruleset file; the ruleset is applied once this has merged | From here `main` refuses an unverified merge |
| #3 The backlog's shape | Issue templates, the pull request template, `dependabot.yml` | Dependabot against lock files and the SDK pin |
| #4 House-check | `tools/house-check.py`, `tools/house-rules/`, `tools/requirements.txt`, the first four rules, verify's house-check step | |
| #5 Hooks and the doctor | `tools/hook.py`, `.claude/settings.json`, `tools/hooks/`, `tools/doctor.py` | The exec-form hook line with `python` |
| #6 Agents and skills | The four agents and the four skills | |
| #7 The docs skeleton | `docs/README.md`, `decisions/`, `reference/glossary.md`, `design/`, `tools/CLAUDE.md` | |

The skills come sixth on purpose: issues #1 to #5 are filed, opened and merged by hand, and the skills then
write down the steps that worked. `src/Rheo` and `tests/Rheo.Tests` are placeholders; Phase 1 decides the real
project layout.

Arrives later, because it needs an engine to act on:

| Piece | What it does | When |
|---|---|---|
| Headless runner | Runs a named scene for N steps without a window and prints its state: how an agent checks physics | Phase 2 |
| Shot harness | Renders a named scene off-screen to a PNG: how an agent sees the look | Phase 2 |
| Playtest round | The by-hand checks only Tyler can make (feel, look, frame pacing): task-list boxes on an issue, labelled `playtest-owed` until ticked | Phase 2 |
| Scenario tests | A fixed-step simulation run headless, its end state hashed and compared | Phase 3 |
| BenchmarkDotNet project | Step time and allocations per step against a recorded baseline; zero allocations in the step is a gate | Phase 3 |

Exit: `pwsh tools/verify.ps1` passes on the empty solution, locally and in CI; `main` refuses an unverified
merge; one issue has gone through file, branch, pull request, squash merge.

### Phase 1 — Design (about 1 week)

Decisions, each written down where the code will find it (`docs/decisions/`, `docs/design/`, the glossary),
with a small spike where a choice cannot be made on paper:

1. 3D or 2D; rigid or soft matter first.
2. The first game, in a paragraph. It anchors every scope question below: the engine builds what that game
   needs, in the order it needs it.
3. Window, input and GPU library. Candidates to evaluate against their current state: SDL3 through C# bindings
   (window, input, audio and its GPU API), Silk.NET, direct Direct3D 12 or Vulkan bindings.
4. Math: `System.Numerics` or our own vector types; `float` or `double`; units and handedness.
5. Determinism: same inputs, same machine, bit-identical results is the recommended floor (it is what makes the
   scenario tests possible). Cross-machine determinism is a much larger promise; decide whether any game needs it.
6. World model: plain objects and arrays, or an entity-component system.
7. Project layout and layer rules: which project may reference which.
8. Target platforms: Windows first is assumed; decide whether Linux and macOS are goals or accidents.

Exit: every item above has a written answer; the Phase 2 issues are filed.

### Phase 2 — Walking skeleton (2 to 4 weeks)

The thinnest slice through every layer: a window opens, a fixed-timestep loop runs, input moves a camera, a lit
cube draws, debug lines draw, a scene loads by name. The headless runner and the shot harness exist and
`verify.ps1` runs a scene headless.

Exit: a spinning cube on screen; the same scene run headless inside verify; a shot of it an agent can read.

### Phase 3 — Rigid-body core (2 to 3 months)

Bodies and integration; shapes (sphere, box, capsule, convex hull); broadphase (a bounding-volume tree);
narrowphase (GJK/EPA or SAT, contact manifolds); a sequential-impulse solver with friction, restitution and warm
starting; stacking; sleeping. Scenario tests and the allocation gate land with the first body.

Exit: a pile of 1,000 boxes settles and stays settled at 60 steps a second; a replay's state hash is stable
across runs; the step allocates nothing.

This is the hardest phase and the one most likely to overrun. Stable stacking alone has eaten months of other
people's projects.

### Phase 4 — Engine layer (1 to 2 months)

Only what the first game needs: scene and entities, meshes and materials with simple lighting, asset loading
(glTF, textures), audio, save and load.

Exit: the first game's opening scene runs from assets on disk.

### Phase 5 — The first game (2 to 3 months)

A small, finished, physics-led game: a vertical slice first, then the rest, then a build someone else can run.
What the game needs and the engine lacks becomes issues; what the engine has and the game never calls is a
candidate for deletion.

Exit: a packaged build played start to finish by someone who is not us.

### Later, in the order a game asks for them

- **Physics, second pass:** joints and constraints, continuous collision for fast bodies, ray and shape queries,
  triggers, a character controller.
- **Particles and soft matter:** particle systems, cloth and soft bodies (position-based dynamics), fluids, and
  their coupling to rigid bodies. Moves ahead of Phase 4 if Phase 1 puts soft matter first.
- **Tools:** an in-engine inspector, hot reload of assets, a profiler overlay.

## Realistic scope

Phases 0 to 5 are roughly nine to twelve months part-time. A solo 3D engine with its own physics is a
multi-year project if it is built for its own sake; it stays finishable only while a specific game pulls it
forward. If Phase 1 picks 2D instead, Phases 3 and 4 shrink by about half.

## Not in scope until a game needs it

Consoles and mobile; networking and multiplayer; a full visual editor; a scripting language; physically based
global illumination and other high-end rendering; skeletal animation; cross-machine determinism.

## Open decisions

| Decision | Whose | When |
|---|---|---|
| Everything in Phase 1's list | Tyler, with spikes | Phase 1 |
