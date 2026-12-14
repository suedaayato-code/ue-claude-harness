# ue-claude-harness

A small, copy-in harness that makes [Claude Code](https://claude.com/claude-code) practical on an
**Unreal Engine 5.8** C++ project on Windows.

[日本語版 README はこちら](README.ja.md)

## What it solves

| Problem | What the harness does |
|---|---|
| Build, automation-test and play-test logs are tens of thousands of lines and flood the conversation | A `ue-verifier` subagent runs them, reads the logs itself, and returns **only a PASS/FAIL table** with the few evidence lines that matter |
| Claude "fixes" a problem by editing engine source | `.claude/settings.json` **denies edits** to the engine folder, and asks before destructive git commands (`reset --hard`, `clean`, `checkout --`, `restore`) |
| Checking everything after every change is too slow; checking nothing lets breakage through | Checks are **staged**: rule checks (seconds) → build → automation tests → smoke test, and the smoke test can run **only the stages you touched** |
| Rules written in CLAUDE.md are forgotten | `Tools/Checks/check_rules.ps1` turns rules into commands that PASS or FAIL in seconds: JSON validity, `/Game/...` references in JSON exist, asset-builder scripts exist, third-party credits are listed, forbidden names are absent |
| Features get built from scratch when the engine already has them | The `/ue-feature` skill forces research (engine features, OSS) and a plan you approve before any code |

## Requirements

- Windows 10/11 and PowerShell (Windows PowerShell 5.1 is enough)
- Unreal Engine 5.8, launcher build (the source build works too; adjust paths)
- A C++ UE project
- Claude Code (CLI, desktop app or IDE extension)

## Install

1. Copy these into your project root (the folder with `<Project>.uproject`):
   - `.claude/` (agents, skills, settings)
   - `Tools/Checks/`
   - `CLAUDE.md.template` → rename to `CLAUDE.md` (or merge into yours)
2. Replace the placeholders. Search for `<` in the copied files:

   | Placeholder | Example |
   |---|---|
   | `<Project>` | `MyGame` (the `.uproject` name; the editor target is `<Project>Editor`) |
   | `<ProjectDir>` | `D:\Dev\MyGame` |
   | `<EngineDir>` | `C:\Program Files\Epic Games\UE_5.8` |
   | `<TestFilter>` | `MyGame` (prefix of your automation test names) |
   | `<Prefix>` | `MG` (your class prefix) |
   | `<seconds>` | `240` |

3. In `.claude/settings.json`, change the denied path to your engine folder. The `//c/...` form is an absolute
   path; keep the `/**` at the end.
4. Configure the rule checks: copy `Tools/Checks/check_rules.config.example.psd1` to
   `check_rules.config.psd1` and edit it (or edit the `$Settings` block at the top of `check_rules.ps1`).
   Any check you have not configured prints `SKIP`, so you can start with zero configuration.
5. Run it once:

   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File Tools\Checks\check_rules.ps1
   ```

   The last line should be `CHECKS RESULT PASS`.
6. Add a smoke test to your game: see [docs/smoke-test.md](docs/smoke-test.md). Until you do, use
   `/ue-verify quick` (rules, build and automation tests only).

## Use

- `/ue-verify [quick|stage <Name>|full]` — run checks through the verifier and show the table
- `/ue-feature <what to build>` — research → plan (waits for your OK) → implement → add a smoke stage → verify → record
- Or just say "check it" / "add X"; the skills' descriptions let Claude pick them up.

Example table returned by the verifier:

| Step | Result | Time | Evidence |
|---|---|---|---|
| Rules | PASS | 3s | `CHECKS RESULT PASS` |
| Build | PASS | 74s | `Result: Succeeded` |
| Tests | 6/6 PASS | 41s | |
| Smoke | PASS | 205s | `SMOKE RESULT PASS (only Build)` |
| Load | not run | | stage run |

## Customize

- **Verifier modes**: add modes such as `showcase` (screenshots) or `stress` in `.claude/agents/ue-verifier.md`.
- **Verifier model**: it uses `model: sonnet` to keep the main conversation's model free; change it in the front matter.
- **Rule checks**: add your own block at the end of `check_rules.ps1`. Keep each check fast and print the file and line to fix.
- **Rules and pitfalls**: the "Things we do not do" table in `CLAUDE.md` is where hard-won lessons go.
- **Long tasks**: `CLAUDE.md` shows how to hand a finish line to `/goal`.

## Layout

```
.claude/
  agents/ue-verifier.md        subagent: runs checks, returns a table
  skills/ue-verify/SKILL.md    /ue-verify
  skills/ue-feature/SKILL.md   /ue-feature
  settings.json                deny engine edits, ask before destructive git
Tools/Checks/
  check_rules.ps1              rule checks (configurable)
  check_rules.config.example.psd1
CLAUDE.md.template
docs/smoke-test.md             how to add a self-playing smoke test to your game
```

## Status

Extracted from a working solo UE 5.8 project, where it has been used daily. Feedback and issues are welcome.
See [CHANGELOG.md](CHANGELOG.md).

## License

[MIT](LICENSE)
