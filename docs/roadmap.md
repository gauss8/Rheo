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
| Review before a pull request | A procedure: `/land-issue` runs the reviewer, and no check enforces it | Tyler's, 2026-11-28: the simplest of the four options weighed. A gate is written if a review is ever skipped |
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

Status, 2026-11-28, from #1 (the empty solution), on SDK 10.0.204:

- SonarAnalyzer.CSharp 10.37 builds cleanly on .NET 10 and its rules fire. So do the readonly-struct rules
  (IDE0250, IDE0251), the unused-using rule and the banned-API list: each was checked with a throwaway file
  that had to fail the build.
- `dotnet test --solution Rheo.slnx --no-build` accepts the `.slnx` and runs the xUnit v3 project. `xunit.v3`
  4.0.3 brings Microsoft.Testing.Platform 2.5.2 by itself; no VSTest package is referenced.
- The projects set warnings-as-errors themselves, so a plain `dotnet build` fails on a warning. The audit
  carve-out (NU1901 to NU1904) holds in a restore, in a plain build, and in `dotnet build --no-restore
  -warnaserror`. It is lost in `dotnet build -warnaserror` with the restore left implicit: the switch then turns
  an advisory into an error. So verify (#2) restores as its own step and builds with `--no-restore`.
- The SDK pin is 10.0.204, the newest SDK installed on the PC the solution was written on. 10.0.404 was the
  newest published; moving the pin means installing that SDK first, since `rollForward` is `disable`.
- The trailer on the first squash commit, read after #1's merge: `main`'s commit carries exactly one, the
  co-author line.

Status, 2026-11-28, from #2 (verify and CI):

- `pwsh tools/verify.ps1` passes on the empty solution. A throwaway file, a throwaway version bump and a
  hand-edited lock each had to fail it, and did: an unused using fails the build step, a failing test and a
  `Debug.Assert` fail the test step (xUnit v3 reports a failed assert as a failed test), and a package version
  the lock does not name fails the restore.
- The restore takes `--force`. Without it, a restore that already succeeded on a PC answers "up to date" from
  `obj\` and never reads a lock file edited since; CI's fresh clone would refuse the same tree.
- The workflow pins `actions/checkout` v7.0.1 and `actions/setup-dotnet` v6.1.0 by commit.
- The ruleset names the `verify` check together with GitHub Actions' app id (15368), so a status of the same
  name posted by anything else does not satisfy it.
- The ruleset was applied on 2026-11-28, once #2's first pull request had merged, as ruleset 28311858:
  `gh api --method POST repos/gauss8/Rheo/rulesets --input .github/rulesets/main.json`. A later change to the
  wall is a `PUT` to `repos/gauss8/Rheo/rulesets/28311858` with the same file.
- GitHub fills in two parameters the file does not set. The pull request rule allows every merge method; the
  repository's own setting still permits squash only. `require_extra_approval_for_unattributed_changes` is
  true, which acts only when an approval count above zero is required.

The wall, read on 2026-11-28 with the ruleset applied, as the owner:

- A direct push to `main` is refused with GH013: "Changes must be made through a pull request" and "Required
  status check "verify" is expected". `main` did not move.
- A pull request whose `verify` check failed reads `BLOCKED`, and `gh pr merge --squash` is refused: "the base
  branch policy prohibits the merge". The probe was #10, a test that failed on purpose, closed unmerged.
- The same pull request with the check green and no approval reads `CLEAN`. The zero-approval rule asks a solo
  owner for nothing more than the check.
- The empty bypass list holds for the owner as far as it was read: GitHub reports
  `current_user_can_bypass: never`, and the refused push above was the owner's. A merge with
  `gh pr merge --admin` was not tried.

Status, 2026-11-28, from #3 (the backlog's shape). Read from GitHub's documentation and Dependabot's tracker
before the merge, because Dependabot and the templates act only from `main`; what ran is in the block after:

- Two issue templates, `work.md` and `defect.md`. The work template sets no label, since it serves both
  `feature` and `hygiene`; the defect template sets `defect` on the web page, and `gh` ignores it.
- The templates' guidance is in HTML comments, deleted before filing. The pull request template's matter most:
  its description becomes the commit's body on `main`.
- Dependabot's pull requests carry `hygiene`, named in `dependabot.yml`. With no `labels` key Dependabot
  creates a `dependencies` label and one per ecosystem.
- NuGet and the actions are each one grouped pull request a week; the SDK pin is one dependency and has no
  group. A group covers version updates only, so a security update arrives as its own pull request.
- Dependabot waits three days after a release before it proposes it: its default cooldown, left as it is.
- The `tools/requirements.txt` entry lands with #4, which adds that file.
- The NuGet updater installs the exact SDK `global.json` pins and does not read `rollForward` (a maintainer's
  answer on Dependabot's tracker). A blank line before the file's opening brace has broken that step;
  Rheo's has none.
- Dependabot's tracker has open reports, read by title only, of a lock left stale in a project that gets a
  package through a project reference under central package versions (dependabot-core 10863, 12318, 13950).
  `tests/Rheo.Tests` references `src/Rheo`, so the first NuGet pull request is the test.

Dependabot and the templates, read on 2026-11-28 once #3 had merged:

- GitHub lists both issue templates and the pull request template, read through its GraphQL API
  (`issueTemplates`, `pullRequestTemplates`). The new-issue page and `gh issue create --template` were not
  opened.
- Dependabot's first run was six update jobs, two per ecosystem. Each completed with success and no
  configuration error.
- A `dotnet-sdk` update moves an exact pin with `rollForward: disable`, and it crosses a major version: #13
  proposed 10.0.204 to 11.0.100, skipping prereleases. It carried `hygiene`, and its verify check passed, so
  the empty solution builds at 0 warnings on that SDK. It was closed unmerged: .NET 10 is a decision.
- `dependabot.yml` now ignores a major SDK version. Whether Dependabot then proposes the newest 10.0 SDK is
  read from its next run.
- The NuGet job analysed the three packages `Directory.Packages.props` names and proposed nothing; the actions
  job proposed nothing. So whether a NuGet pull request rewrites `packages.lock.json` is still open, read
  from the first one.
- Dependabot alerts and security updates were switched on, and both read back enabled:
  `gh api --method PUT repos/gauss8/Rheo/vulnerability-alerts`, then the same with
  `automated-security-fixes`.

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
| `global.json`, `Directory.Build.props`, `Directory.Build.targets`, `Directory.Packages.props`, lock files | SDK pin, warnings as errors, central package versions, locked restores |
| `.editorconfig` | LF, width, and each analyzer rule's severity with its reason |
| Analyzers: .NET's own, SonarAnalyzer.CSharp and BannedApiAnalyzers | A noisy rule is turned off in `.editorconfig` with its reason; the banned list starts empty |
| The empty solution: one library project, one xUnit test project | Something for the check to build and run |
| `tools/verify.ps1` | The one check: locked restore, non-incremental build at 0 warnings, tests, house-check. Runs the same locally and in CI. It builds and tests in Debug, so `Debug.Assert` guards fire |
| `.github/workflows/ci.yml` | verify on every pull request, on a Windows runner: the same OS as the PC the code is written on |
| `.github/ISSUE_TEMPLATE/`, a pull request template, labels, milestones | The backlog's shape: kinds (`feature`, `defect`, `hygiene`), `playtest-owed`, one milestone per phase |
| Repository settings, `.github/rulesets/main.json` | Squash merge only, title and body from the pull request, branch deleted on merge, `main` requires the verify check |
| `.github/dependabot.yml` | NuGet, actions, the ast-grep pin and the SDK pin |
| `tools/hook.py`, `.claude/settings.json` | Permissions, and the session-start and after-edit hooks |
| `tools/doctor.py` | Before branching: the checkout's state, `gh` signed in as the right account, branches whose pull request merged |
| `tools/house-check.py`, `tools/house-rules/` (ast-grep) | Starts with the rules already decided (agent models, public-repo words); a rule joins when it is learned |
| `tools/hooks/pre-push`, `commit-msg` | verify before a push; strip the session trailer |
| `.claude/agents/`, `.claude/skills/` | The four agents; skills for filing an issue, landing it, opening its pull request, and merging it |
| `docs/` | `README.md`, `roadmap.md`, `decisions/`, `reference/glossary.md`, `design/` |

#### Where a rule lives

Tyler's, 2026-11-28.

- **A rule a check can decide is a gate**: the build, an analyzer, an ast-grep rule, a house-check function or
  a test. The gate's own message states the rule.
- **Prose is for principles only**: a judgment no check decides. Principles live in `CLAUDE.md` files.
- **The root `CLAUDE.md` holds the principles that apply to the whole repo.** Each directory that is a layer or
  a function of the engine has its own `CLAUDE.md`, with the principles specific to that part. Phase 1's
  layout decision names those directories.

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

**House-check.** One script runs two kinds of rule: a text rule is a function in `house-check.py`, and a C#
syntax rule is an ast-grep YAML file in `tools/house-rules/`, loaded through `sgconfig.yml`. A hit prints the
rule's own statement, so a gate is never repeated in prose. The first rules (the four ast-grep ones are ported
from the earlier harness, Tyler's yes on 2026-11-28):

| Id | Kind | What it refuses | Runs |
|---|---|---|---|
| `agent-model` | Text | An agent file with no `model:` line, or one outside `haiku`, `sonnet`, `opus`. An omitted model falls back to the session's | Everywhere |
| `user-path` | Text | A path under a user folder in a tracked file | Everywhere |
| `private-words` | Text | A word from this PC's list of names that stay out of a public repo | This PC only |
| `nowarn` | Text | `NoWarn`, or a severity changed, in a project file: a rule is turned off in `.editorconfig`, with its reason | Everywhere |
| `pragma-disable` | ast-grep | `#pragma warning disable` or `#nullable disable` with no reason in a comment beside it | Everywhere |
| `suppress-justified` | ast-grep | A `SuppressMessage` whose `Justification` holds no real reason | Everywhere |
| `parse-error` | ast-grep | A file the C# grammar cannot read, which would make every syntax rule go quiet in it | Everywhere |
| `test-skip` | ast-grep | A skipped or commented-out test | Everywhere |
| `baseline-change` | Text | A pull request that deletes a test file, or changes a tolerance or a golden value, with no `Baseline:` line in its description saying why. Which files hold tolerances and golden values is named when the first exists | CI; a reminder on this PC |

The earlier harness's size limits (parameter count, lambda length) wait until there is code to judge them
against.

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
| `reviewer` | `sonnet` | Reads a branch's diff for what breaks; it gets the code and the issue, not the author's view. It reads the tests as closely as the code: a weakened assertion, a widened tolerance, a case shaped to the test's input |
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
the same setting wherever lock files are used. Dependabot's `dotnet-sdk` updates move the pin, within .NET 10:
`dependabot.yml` ignores a major version, which Dependabot proposed on its first run (#3, 2026-11-28).

**Tests.** xUnit v3 (4.x) on Microsoft.Testing.Platform: `global.json` sets
`"test": { "runner": "Microsoft.Testing.Platform" }`, and verify runs
`dotnet test --solution Rheo.slnx --no-build` (a `.slnx` works there: confirmed by #1 on 2026-11-28).

**CI.** One job named `verify`, on `windows-latest` (Tyler's, 2026-11-28: Rheo is a Windows-first .NET
project, and the check runs on the OS the code is written on).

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
once it has run. That a zero-approval rule and an empty bypass list behave this way for the owner was
confirmed by #2 on 2026-11-28; the readings are in the status at the top of Phase 0.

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

**Dependabot.** Weekly and grouped, for NuGet, the workflow's actions, `tools/requirements.txt` (with #4) and
the SDK pin. A Dependabot pull request needs no issue: the one exception to one pull request per issue.
*Confirm*, at its first NuGet pull request (#3's first run proposed none): whether it rewrites
`packages.lock.json`. If it does not, its pull request fails the locked restore, and the fix is one unlocked
restore pushed to its branch.

**Vulnerable packages.** `dependabot.yml` only brings version updates, so Dependabot alerts and security
updates are switched on in the repo's settings with #3. NuGet's own audit warnings (NU1901 to NU1904) print
during a restore and fail nothing, as in the earlier harness: a new advisory never blocks an unrelated pull
request (#1).

#### Build order

The bootstrap is the only push straight to `main`: what the tree holds today (`README.md`, `LICENSE`,
`CLAUDE.md`, `.gitattributes`, `.gitignore`, this roadmap). Then the merge settings, labels and milestones are
set with `gh`, and the issues below are filed. Every later change is an issue, a branch and a pull request.

| Issue | What lands | What it settles |
|---|---|---|
| #1 The empty solution | `global.json`, the three `Directory.*` files, `.editorconfig`, the analyzers, `Rheo.slnx`, `src/Rheo`, `tests/Rheo.Tests`, lock files | SonarAnalyzer on .NET 10; `dotnet test` on a `.slnx`; the trailer on the first squash commit |
| #2 verify and CI | `tools/verify.ps1`, `ci.yml`, the ruleset file; the ruleset is applied once this has merged | From here `main` refuses an unverified merge |
| #3 The backlog's shape | Issue templates, the pull request template, `dependabot.yml` | Dependabot against lock files and the SDK pin |
| #4 House-check | `tools/house-check.py`, `tools/house-rules/`, `sgconfig.yml`, `tools/requirements.txt`, the first nine rules, verify's house-check step | |
| #5 Hooks and the doctor | `tools/hook.py`, `.claude/settings.json`, `tools/hooks/`, `tools/doctor.py` | The exec-form hook line with `python` |
| #6 Agents and skills | The four agents and the four skills | |
| #7 The docs skeleton | `docs/README.md`, `decisions/`, `reference/glossary.md`, `design/`, `tools/CLAUDE.md` | |

The skills come sixth on purpose: issues #1 to #5 are filed, opened and merged by hand, and the skills then
write down the steps that worked. `src/Rheo` and `tests/Rheo.Tests` are placeholders; Phase 1 decides the real
project layout.

#### What AI-written physics code gets wrong

Researched on 2026-11-28, so the harness's checks aim at what actually goes wrong. The evidence is uneven. The
tendencies below have study support, though their figures came from summaries, not the papers. Most of the
engine pitfalls and .NET claims in Phases 1 and 3 are unsourced; each is settled by the test that guards it.

| Tendency | The guard | Where |
|---|---|---|
| Making a test pass by changing the test: deleting it, special-casing its input, widening a tolerance | `baseline-change` and `test-skip`; the reviewer reads the tests as closely as the code | Phase 0 |
| Silent numerical errors: the run completes, looks plausible, and a conservation law is broken | Tests run in Debug so asserts fire; analytic and invariant tests | Phase 0, Phase 3 |
| Convention mismatches, each side consistent with itself | A pinning test per convention | Phase 1 |
| Tests that restate the implementation | A test asserts an invariant, an analytic result or a trusted reference | Phase 3 |
| Instructions treated as soft guidance | A rule is a gate wherever a check can decide it | Phase 0 |

Phase 0's share is the `baseline-change` rule, the Debug test run, the "make struct readonly" rules raised to
fail the build, and BannedApiAnalyzers wired in with an empty list.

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

Inputs from the 2026-11-28 research; they inform the items above and decide none of them:

- Item 7: the simulation core should be its own project, because a banned-API list scopes to a project, not
  to a folder.
- Item 4: the default rules refuse a public field on any type (CA1051, S1104), which is how most math
  libraries write a vector's components. Seen in #1's probe; the math decision keeps the rules or turns them
  off in `.editorconfig` with its reason.
- Item 4: each convention chosen (handedness, quaternion component order, the direction of a contact normal,
  units) gets a pinning test when it is written down.
- Items 4 and 5: `System.Numerics` types and `Math`'s transcendental functions are not promised bit-identical
  across CPUs or operating systems. This was not confirmed from a primary source, and it matters only if
  cross-machine determinism is ever wanted.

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

Guards that land with the first body, from the 2026-11-28 research:

- Analytic tests: free fall, bounded energy drift for a pendulum or spring, angular momentum in torque-free
  spin, rebound height.
- A golden scene, as Box2D runs on every pull request: the step count until every body sleeps, and a hash of
  the final transforms. It runs twice, and again with JIT tiering and AVX2/FMA switched off; every run must
  match.
- Zero bytes allocated across warm steps, measured in a test. Microsoft's allocation analyzer was archived in
  November 2026, so the test is the gate.
- The core's banned list: LINQ, unseeded `Random`, wall-clock time, `Parallel` and `Task`, raw `Math`
  transcendentals.
- Oracles: the broadphase against brute force; A–B against B–A; the scene suite at 0.01x and 100x scale.
- Debug asserts that state is finite and quaternions are normalised after each stage.

Principles for the physics directory's `CLAUDE.md`, written there when the directory exists:

- A failing physics test is never fixed by a wider tolerance, a clamp, an epsilon or a special case; the cause
  is found.
- A test asserts an invariant, an analytic result or a trusted reference, never the code's current output. A
  golden hash is for regression only and changes only on Tyler's yes.
- "It works" means the scenario's numbers, quoted.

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
