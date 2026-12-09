# システムプロンプト軽量化の配布キット(2026-12-09)

元のPCで行った変更(グローバル CLAUDE.md 199行→38行、rules/common の撤去、skill-reminder hook の削除)を別のPCに入れるためのキット。

- CLAUDE.md … 新しいグローバル CLAUDE.md(38行)
- model-policy.md … CLAUDE.md から移した参照文書(~/.claude/docs/ に置く)
- APPLY_PROMPT.md … 別PCの Claude Code にそのまま渡す適用指示
- measure_tokens.sh … 1回あたりの読み込みトークン数を測るスクリプト

使い方: このフォルダを別PCにコピーし(AirDrop・iCloud Drive・USB など)、そのフォルダで Claude Code を開いて「APPLY_PROMPT.md の手順で適用して」と頼む。
元のPCでの測定: 1回あたりの読み込み 48,049 → 36,568 トークン(−24%)。品質の検証(旧と新の比較実験)の結果を見てから適用するのがおすすめ。

このPCは費用より速度を優先する前提。承認ルールの置き換えなど速度のための手順は APPLY_PROMPT.md の手順6(fast mode は使わない)。
