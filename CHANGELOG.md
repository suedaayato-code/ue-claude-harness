# Changelog

All notable changes to this project are documented here.
The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project uses [Semantic Versioning](https://semver.org/).

## [Unreleased]

## [0.1.0] - 2026-12-14

### Added
- `ue-verifier` subagent: runs rule checks, build, automation tests, smoke test and load check, and returns a PASS/FAIL table instead of logs.
- `/ue-verify` skill (`quick`, `stage <Name>`, `full`).
- `/ue-feature` skill: research, plan approval, implementation, smoke stage, verification, record.
- `.claude/settings.json` example: deny edits to the engine folder; ask before destructive git commands.
- `Tools/Checks/check_rules.ps1`: configurable rule checks (`json`, `assetrefs`, `builders`, `notices`, `forbidden`), with SKIP for unconfigured checks and an optional `.psd1` config.
- `CLAUDE.md.template`.
- `docs/smoke-test.md`: how to add a self-playing smoke test that prints `SMOKE RESULT PASS/FAIL`.
- English and Japanese READMEs, issue templates.
