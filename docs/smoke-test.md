# Adding a smoke test to your game

The harness assumes your game can **play itself** from a command-line switch and write a verdict to the log.
This page explains the idea. It does not ship game code: the stages depend on your game, and you write them.

> 日本語の要約は末尾にあります。

## What it looks like from outside

```powershell
& $ED $UP -game -windowed -ResX=1280 -ResY=720 -unattended -Smoke=240 -SmokeNoSave
```

The game starts normally, a small "smoke runner" takes over the player for up to 240 seconds, runs a list of
stages, and quits. `Saved/Logs/<Project>.log` then contains lines like:

```
LogGame: SMOKE stage Movement: walked=1 jumped=1 fell=0
LogGame: SMOKE stage Inventory: picked=3 crafted=1 dropped=1
LogGame: Warning: SMOKE Build: wall not placed (blocked=1)
LogGame: SMOKE build: placed=0 snapped=0 removed=0
LogGame: SMOKE stats frames=14210 avgfps=59.2 minfps=41.0 time=212s
LogGame: SMOKE RESULT FAIL (Build)
```

That is all the verifier needs: one **result line** to judge by, one **summary line per stage** (`key=value`
pairs, where a broken thing shows up as `=0`), and **warnings** for anything that surprised the runner.

## The pieces

1. **A switch that turns the runner on.** Read it once at startup, for example in your GameMode or a
   `UGameInstanceSubsystem`:

   ```cpp
   int32 Seconds = 0;
   if (FParse::Value(FCommandLine::Get(), TEXT("-Smoke="), Seconds) && Seconds > 0) { /* spawn the runner */ }
   ```

   Without the switch the game must behave exactly as before.

2. **Stages.** An ordered list of small scripted checks, each with a name (`Movement`, `Inventory`, `Build`,
   `SaveLoad`, ...). A stage drives the game through the same code paths a player uses (input actions,
   interaction, UI commands), waits for the result with a timeout, and records numbers. Prefer real input
   over calling internals: the point is to catch what a player would hit.

3. **Choosing stages.** `-SmokeOnly=Build,Combat` runs only those stages (plus their prerequisites, e.g.
   `Build` needs `Inventory` to have materials). This is what makes the test cheap enough to run after
   every change. Print `SMOKE RESULT PASS (only Build,Combat)` so a partial run is never mistaken for a full one.

4. **A verdict.** At the end, combine the stage results into one boolean and print exactly one line:
   `SMOKE RESULT PASS` or `SMOKE RESULT FAIL (<failed stages>)`. Then quit with
   `FGenericPlatformMisc::RequestExit(false)`. If the time limit runs out, print FAIL with `timeout`.

5. **Don't touch the real save.** `-SmokeNoSave` (or always, when `-Smoke=` is given) must write to a
   separate slot such as `<Project>_Smoke`. A rule check can guard this (see `check_rules.ps1`).

6. **A load check (optional).** A second short run with `-SmokeLoadCheck` that loads what the first run saved
   and prints `SMOKE loadcheck: ...` lines comparing the two.

7. **A screenshot (optional).** Save `Saved/Screenshots/Smoke.png` near the end. The verifier opens it and
   reports obvious problems (all black, all grey, no player).

## Rules that keep it useful

- **One stage per feature.** When you add a feature, add or extend a stage, and make the run FAIL if the
  feature does not work. `/ue-feature` asks for this in step 5.
- **Make it deterministic where you can.** Fixed seeds, fixed spawn points, fixed graphics quality during the
  run, and console variables to slow down or speed up timers. Flaky items waste more time than missing ones.
- **Retry once, not forever.** The verifier retries a FAIL once and reports `flaky (1/2)` if only one run
  failed. Write known flaky items, with dates, in your CLAUDE.md.
- **Log in English-only ASCII with a fixed prefix** (`SMOKE`), so `Select-String` and grep find it.
- **Keep it under a few minutes for a full run** and under a minute for one stage.

## Wiring it to the harness

Replace the placeholders in `.claude/agents/ue-verifier.md` and `CLAUDE.md`:
the switch names (`-Smoke=`, `-SmokeOnly=`, `-SmokeNoSave`, `-SmokeLoadCheck`), the prefix (`SMOKE`), your
stage names, and the path of your runner's source file (so the verifier can point at the pass condition).

---

## 日本語の要約

- ゲームをコマンドライン引数（例 `-Smoke=240`）で起動すると、小さな「通し確認係」がプレイヤーを自動で動かし、段階（移動・持ち物・建築・セーブなど）を順に試して終了する仕組みを、自分のゲームに足す
- ログには、段階ごとの集計行（`key=value`、壊れた所は `=0` で見える）と、最後に1行だけ `SMOKE RESULT PASS` か `SMOKE RESULT FAIL (落ちた段階)` を出す
- `-SmokeOnly=Build,Combat` で段階を選べるようにする（前提の段階は自動で足す）。作業中は関係する段階だけ回すので速い
- 確認では本番のセーブを書き換えない（`-SmokeNoSave` で別の枠に保存）
- 機能を足したら段階も足し、動かなければ FAIL になるようにする。種・出現位置・画質を固定して、たまに落ちる項目を減らす
- このページは考え方だけで、ゲームのコードは含まない
