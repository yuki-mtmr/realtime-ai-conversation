# Claude Code の設定と使い方(2026-12-09 の調査から)

このフォルダは2つのものを別のPCへ渡す。

1. **設定**: 短いグローバル CLAUDE.md(39行)と参照文書。`APPLY_PROMPT.md` を Claude Code に渡せば入る。
2. **知見**: 調査で分かったこと。TDD・指示の書き方・行き詰まりへの対策・他ツールとの併用・subagent・速度を、根拠と出典つきで。

| ファイル | 中身 | 別PCでの置き場所 |
|---|---|---|
| [workflow-findings.md](workflow-findings.md) | 調査の結論と根拠(設定・TDD・指示・平均化・併用・subagent・速度・検証結果・証言) | `~/.claude/docs/` |
| [prompts.md](prompts.md) | 場面別の指示の例(アプリ作成・修正・Kaggle/研究・疑問・行き詰まり) | `~/.claude/docs/` |
| [antipatterns.md](antipatterns.md) | やってはいけないこと19個と、代わりにやること | `~/.claude/docs/` |
| [CLAUDE.md](CLAUDE.md) | グローバル指示。迷った時は workflow-findings.md を読むよう1行で指す | `~/.claude/CLAUDE.md` |
| [model-policy.md](model-policy.md) | モデル・Codex・Workflow の使い分け | `~/.claude/docs/` |
| [APPLY_PROMPT.md](APPLY_PROMPT.md) | 別PCの Claude Code にそのまま渡す適用手順 | — |
| [measure_tokens.sh](measure_tokens.sh) | 1回あたりの読み込みトークン数を測る | — |

## 使い方

このフォルダを別のPCに置き(git clone か、AirDrop など)、そのフォルダで Claude Code を開いて「APPLY_PROMPT.md の手順で適用して」と頼む。共有の設定を書き換える前に、一度確認を求めてくる。

## 何を変えたか(元のPCでの変更)

- グローバル CLAUDE.md を199行から39行に。一般論・手順の強制・重複・強調語を消し、コードから読めない事実と好みだけを残した。
- TDD の手順の指示を消し、「合否の基準を先に決める」「バグは再現テストを先に」「人が用意したテストは書き換えない」の3行に置き換えた(理由は workflow-findings.md の2)。
- 常に読み込まれていた rules/common(7ファイル)と、毎回 skill を勧める hook を外した。

## 検証結果

- 読み込み: 1回あたり 48,049 → 36,568 トークン(−24%)。
- 品質(自分のリポジトリから作った10課題×2回、旧設定と新設定を同時に実行): 合格 20/20 と 20/20 で差なし。読み込み −17.6%(20組中15組で減少、p=0.04)、時間 −11%(p=0.50)、費用 −7%(p=0.12)。事前に決めた基準(合格数が減らず、時間か費用が下がる)を満たした。

このPCは費用より速度を優先する前提。承認ルールの置き換えなど速度のための手順は APPLY_PROMPT.md の手順6(fast mode は使わない)。
