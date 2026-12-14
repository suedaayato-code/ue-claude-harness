# ue-claude-harness

**Unreal Engine 5.8** の C++ プロジェクト（Windows）で [Claude Code](https://claude.com/claude-code) を
実用的に使うための、コピーして入れる小さなハーネス（決まりと道具のセット）です。

[English README](README.md)

## 何が解決できるか

| 困ること | このハーネスがすること |
|---|---|
| ビルド・自動テスト・通し確認のログが数万行あり、会話があふれる | 確認係のサブエージェント `ue-verifier` が実行してログを自分で読み、**PASS/FAIL の表だけ**と、要る根拠の行だけを返す |
| Claude がエンジンのソースを書き換えて「直して」しまう | `.claude/settings.json` でエンジンのフォルダの**編集を禁止**。危ない git（`reset --hard`・`clean`・`checkout --`・`restore`）は実行前に確認 |
| 毎回全部確かめると遅い。何も確かめないと壊れる | 確認を**段階分け**：決まりの確認（数秒）→ ビルド → 自動テスト → 通し確認。通し確認は**触った段階だけ**回せる |
| CLAUDE.md に書いた決まりが忘れられる | `Tools/Checks/check_rules.ps1` が決まりを数秒で PASS/FAIL にする：JSON の妥当性、JSON 内の `/Game/...` 参照の実在、素材の作り直しスクリプトの存在、外部素材の出どころの記載、使ってはいけない名前が無いこと |
| エンジンに既にある機能を一から作ってしまう | スキル `/ue-feature` が、コードの前に下調べ（エンジンの機能・OSS）と計画の承認を必ず挟む |

## 前提

- Windows 10/11 と PowerShell（Windows PowerShell 5.1 で足りる）
- Unreal Engine 5.8 ランチャー版（ソース版でも、パスを変えれば使える）
- C++ の UE プロジェクト
- Claude Code（CLI・デスクトップアプリ・IDE 拡張のどれでも）

## 入れ方

1. プロジェクトの一番上（`<Project>.uproject` がある所）に次をコピーする
   - `.claude/`（サブエージェント・スキル・設定）
   - `Tools/Checks/`
   - `CLAUDE.md.template` → 名前を `CLAUDE.md` に変える（すでにあれば中身を足す）
2. 置き換え用の名前を書き換える。コピーしたファイルの中を `<` で探す

   | 置き換える名前 | 例 |
   |---|---|
   | `<Project>` | `MyGame`（`.uproject` の名前。エディタのターゲットは `<Project>Editor`） |
   | `<ProjectDir>` | `D:\Dev\MyGame` |
   | `<EngineDir>` | `C:\Program Files\Epic Games\UE_5.8` |
   | `<TestFilter>` | `MyGame`（自動テスト名の先頭） |
   | `<Prefix>` | `MG`（クラスの接頭辞） |
   | `<seconds>` | `240` |

3. `.claude/settings.json` の禁止するパスを、自分のエンジンのフォルダに変える。`//c/...` は絶対パスの書き方。最後の `/**` は残す
4. 決まりの確認を設定する：`Tools/Checks/check_rules.config.example.psd1` を `check_rules.config.psd1` にコピーして書き換える（または `check_rules.ps1` 先頭の `$Settings` を直す）。設定していない確認は `SKIP` と出るだけなので、設定ゼロから始められる
5. 1回流す

   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File Tools\Checks\check_rules.ps1
   ```

   最後の行が `CHECKS RESULT PASS` になればよい
6. 自分のゲームに通し確認（スモークテスト）を足す：[docs/smoke-test.md](docs/smoke-test.md)。足すまでは `/ue-verify quick`（決まり・ビルド・自動テストだけ）を使う

## 使い方

- `/ue-verify [quick|stage <段階名>|full]` — 確認係に確認させて表を出す
- `/ue-feature <作りたい物>` — 下調べ → 計画（OK を待つ）→ 実装 → 通し確認に段階を足す → 確認 → 記録
- 「確認して」「X を足して」と言うだけでも、スキルの説明から Claude が選んで使う

※ `.claude/` の中の説明文は、多くの人が使えるよう英語で書いてあります。日本語に書き換えても動きます。

## カスタマイズする所

- **確認の種類**：`.claude/agents/ue-verifier.md` に `showcase`（撮影）や `stress`（負荷）などを足す
- **確認係のモデル**：`model: sonnet` にしてある（会話の本体のモデルを空けるため）。先頭の設定で変える
- **決まりの確認**：`check_rules.ps1` の最後に自分の確認を足す。数秒で終わるようにし、直す所（ファイルと行）を出す
- **決まりと落とし穴**：`CLAUDE.md` の「やらないこと」の表に、踏んだ落とし穴を書きためる
- **長い作業**：`CLAUDE.md` に `/goal` で終わりの条件を渡す書き方がある

## ライセンス

[MIT](LICENSE)
