---
name: ue-feature
description: Steps for adding a feature to <Project> or moving a ROADMAP item forward. Research (engine features and OSS first) -> show a plan and wait for OK -> implement -> add the feature to the smoke test -> verify with ue-verifier -> update ROADMAP and THIRD_PARTY_NOTICES. Use when asked to add, implement or continue a feature.
argument-hint: "[feature to build, or a ROADMAP item]"
---

# Adding a feature

Target: $ARGUMENTS

1. **Confirm the item.** If you keep a `ROADMAP.md`, read this item's phase, content and size there. If the feature is not in it, suggest where it belongs.
2. **Research before writing code.** Look for a way to not build it, in this order:
   - Features and plugins that ship with the engine (headers under `<EngineDir>\Engine\Source` and `Engine\Plugins`; a launcher install has headers but no engine .cpp files)
   - Permissively licensed OSS (CC0, MIT, ...) and sample projects you already know of. <List the ones your project uses.>
   - If assets are needed (models, animations, sounds, icons), check the sources listed in <your asset-sources doc, if any>
   - Put the result in a short table: "use / build ourselves / reason"
3. **Show the plan and stop.** List these and wait for the user's OK. This is the only place you stop.
   - Files to change, and entries to add to the data files (e.g. `Content/Data/*.json`)
   - The smoke-test stage to add (in <path to your smoke runner>) and the `SMOKE` lines it will print
   - Any downloads: file name, source, size, license
   - If maps or binary assets (.uasset/.umap) will change a lot, ask whether to commit first (`/rewind` cannot undo them)
4. **Implement.** Keep numbers and types in data files where you can. <Add project-wide coding rules here, e.g. "game logic runs on the server".>
5. **Add the feature to the smoke test.** Print a `SMOKE` line that shows the feature worked, and make the run end in `SMOKE RESULT FAIL` when it did not (see `docs/smoke-test.md`).
6. **Verify.** Ask `ue-verifier` for only the stages related to what you changed (e.g. `stage Build`). Run `full` only when you changed shared parts that many stages use, or when the user asks. On FAIL, fix from the evidence lines and ask again. If the same cause FAILs 3 times in a row, stop and ask the user.
7. **Record.** Mark the item done (with the date) in `ROADMAP.md`. If you copied or adapted outside code or assets, add them to `THIRD_PARTY_NOTICES.md`.
8. **Report.** The changed files, the ue-verifier table, and this feature's `SMOKE` lines. Ask the user whether to commit.

For long unattended work, after the plan in step 3 is approved, use `/goal` as described in CLAUDE.md under "Long-running tasks".
