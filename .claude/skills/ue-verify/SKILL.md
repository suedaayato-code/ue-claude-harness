---
name: ue-verify
description: Hands the <Project> checks (rules -> build -> automation tests -> smoke test -> load check) to the ue-verifier subagent and shows its result table. Use when asked to "check", "test", "run the smoke test" or "see if anything broke".
argument-hint: "[quick|stage <StageName>|full]"
---

# Verify <Project>

1. Ask the `ue-verifier` subagent to run the kind of check given in "$ARGUMENTS". If it is empty, use `full`.
   - quick: build and automation tests only (a few minutes)
   - stage <StageName>: build, then only those smoke-test stages (the usual check while working)
   - full: everything up to the smoke test and the load check (a game window appears for several minutes)
2. Show the returned table as it is.
3. If anything FAILed, give a short guess at the cause from the evidence lines. Before fixing, show the fix you propose and wait for an OK (when called from inside `/ue-feature`, follow that skill's steps and fix without asking).
4. Do not paste verification logs into this conversation. If you need more detail, ask `ue-verifier` again.
