# モデル方針と障害時の手順(CLAUDE.md から移設・2026-12-09 時点の原文)

Workflow を書く時・Codex を使う時・モデル障害時にだけ読む参照文書。価格や公開日などの事実は古くなるので、使う前に確認する。

### 別系統モデルによるレビュー（Codex）

- 検証可能なロジックを変えたら、締めの報告の前に Codex のレビューを 1 回通す（同系統の Claude reviewer は同じ見落としをしやすいため。`code-reviewer` の代わりではなく追加）。opt-out は TDD と同じ場面（spike / 視覚調整 / 使い捨て）+ 1〜2 行の修正。
- 実行: `node ~/.claude/plugins/cache/openai-codex/codex/<version>/scripts/codex-companion.mjs adversarial-review "--wait --scope working-tree <見てほしい範囲>"` をバックグラウンドで。stop-time review gate（自動）は使わない。指摘は鵜呑みにせずコードで確かめてから直し、採否を報告する。

### Subagent のモデル選択（Fable メイン時のコスト対策）

- メインが Fable の時、モデル未指定の subagent（general-purpose / Explore / Plan / claude / fork）と Workflow の agent() はメインの Fable を**継承**する。
- 調査・収集・機械的作業の subagent には `model: "sonnet"`（軽量なら `"haiku"`）を明示する。Workflow script では `opts.model` で同様に指定。
- Fable 継承を許すのは「仕様を事前に固められず設計判断が連続発生する場合」（創作・視覚表現 / 実験・戦略設計 / 原因不明の複雑デバッグ — 詳細は下の ultracode 節の例外基準と同一）のみ。カスタム agent（architect=opus, reviewer 系=sonnet 等）は定義側で固定済みなので指定不要。
- `opus` alias は Opus 5.5（2026-09-22 公開、CC 2.1.280+ で既定。$4/$20、agentic coding 系ベンチで Fable 5.1 超・公式値）。設計判断・最終 judge の既定は opus で足り、Fable 昇格は上記 3 領域に限定する。API コード生成時はバンドル claude-api skill の表が旧いので `claude-opus-5-5` を明示。

### ultracode / Workflow のモデル既定

- Workflow script の agent() は**必ず opts.model を明示**する。既定ポリシー（判定軸は**タスクの性質**であってプロジェクトの分野ではない）:
  - 探索・収集・機械的変換（ログ/コーパスのスキャン、データ整形、一括リネーム、定型移植）: `model: 'haiku'` または `'sonnet'` + `effort: 'low'`
  - 仕様が固まった実装・レビュー・検証(finder/verifier)・テスト作成: `model: 'sonnet'`
  - 最終 judge / 統合 / 最難関の検証: `model: 'opus'`（= Opus 5.5。既定 effort は medium なので judge には `effort: 'high'` を明示）。Fable 昇格は下の例外 3 領域（創作 / 戦略設計 / 複雑デバッグ）に該当する場合のみ。opus judge 同士が割れただけでは昇格せず、n を増やすか rubric を直す
  - **例外（Fable 継承 = `model` 未指定 + `effort: 'high'` 以上を明示、セッション effort に依存させない）**: 「仕様を事前に固められず、実装・作業中に設計判断が連続発生する」agent。分野横断で該当する例:
    - 創作・視覚表現（生成アート / デモ / ゲーム・映像の見た目・演出）— 盲検 A/B で確証済（2026-07-10 HOTARU: Fable 95k tok が Sonnet 115k tok に明確勝利、消費も同等以下）
    - 実験設計・戦略立案・統計解釈（コンペの仮説設計、トレード戦略の検証設計など「何をどう測るか」自体を決める仕事）— 未盲検だが同構造と推測
    - 原因不明の複雑デバッグ（仮説を作りながら再現経路を潰す類）
  - 同一プロジェクト内でも上記基準で降格する: 創作プロジェクトの機械的アセット変換は haiku、コンペプロジェクトの定型スイープ実行は sonnet で十分。
  - タスク種別が混在するバッチでは、script 内で種別判定 → opts を条件式で出し分ける（例: `effort: t.openEnded ? 'xhigh' : 'low'`）。
- 全 agent が未指定のまま Fable を継承する script は書かない。orchestration（script 設計と結果統合）はメインの Fable が担うので fleet 側は下位モデルで十分。


## 障害時フォールバック

- settings.json の `model` は書き換えず、**セッション内 `/model` で切替**。
- **(a) Fable のみ不可**: タスク性質で切替（設計判断が連続 → opus / 仕様が固まった実装・レビュー・検証 → sonnet / 探索・収集・機械的作業 → haiku。Fable 継承ルールの横滑り）。固定 model の agent が 404（引退）なら独断で tier を下げず claude-api skill の model-migration 表で差し替える。
- **(b) Opus・Sonnet・Haiku 全滅**: Codex CLI へ切替（`codex:rescue` skill 経由か `codex` 直起動。認証・プラグイン設定済・疎通確認 2026-07-10）。Opus 生存中は (a) 優先。
- ネットワーク不可時のローカルモデルは未整備（ollama モデル未 pull）。必要時に承認の上 pull。

