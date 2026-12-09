# 別PCへの適用指示(このPCの Claude Code に、この文書をそのまま渡す)

このフォルダの CLAUDE.md と参照文書(model-policy.md・workflow-findings.md・prompts.md・antipatterns.md)を、このPCのグローバル設定に適用してください。共有設定を書き換えるので、手順4の前に一度、私に確認を取ってください。
適用の前に README.md と workflow-findings.md を読み、何をなぜ変えるのかを3行で私に説明してください。

1. 現状を測って報告する
   - ~/.claude/CLAUDE.md の行数と shasum
   - ~/.claude/rules/ の構成。paths: 指定がないファイルは常に読み込まれる
   - ~/.claude/settings.json の hooks.UserPromptSubmit に skill-reminder があるか
   - このフォルダの measure_tokens.sh を実行し、1回あたりの読み込みトークン数を記録する(適用前の値)
2. 退避する
   - ~/.claude/backups/<今日の日付>-sysprompt-slim/ を作る
   - CLAUDE.md と settings.json をコピーし、rules/common があれば丸ごと移動する
   - 元に戻すコマンドを README.md に書く
3. 差分を確認する
   - 今の CLAUDE.md の shasum が 21801c8ad117646e4997bd54cd608157c61a6b08 なら、元のPCと同じ旧版なので、そのまま置き換えてよい
   - 違う場合は、新しい CLAUDE.md にない内容のうち、コードを読んでも分からない事実・このPC固有の事情・私の好みに当たる行を一覧にして、残すか私に確認する。勝手に捨てない
   - 新しい CLAUDE.md の中で、このPCに当てはまらない前提(例: zellij で複数の Claude を並行運用、承認の閾値 $5・30分)があれば、直し方を提案する
4. 適用する(私の確認の後)
   - このフォルダの CLAUDE.md を ~/.claude/CLAUDE.md に置く。手順3で残すと決めた行は追記する
   - model-policy.md・workflow-findings.md・prompts.md・antipatterns.md を ~/.claude/docs/ に置く(CLAUDE.md の1行が workflow-findings.md を指している)
   - settings.json からは skill-reminder の hook だけを削除し、ほかは変えない
   - paths: 指定のある rules(言語別など)はそのまま残す
5. 検証して報告する
   - settings.json が JSON として読めること、CLAUDE.md の行数、CLAUDE.md の強調語(絶対・必ず・NEVER・CRITICAL など)が0であること、~/.claude/docs/ に4つの文書があること
   - measure_tokens.sh をもう一度実行し、適用前後の読み込みトークン数を並べる
   - 退避先と元に戻す方法を伝え、ほかに開いている Claude Code のセッションは開き直すよう私に伝える

## このPCは「費用より速度」を優先する(追加の手順)

6. 速度のための設定(手順5の後、私の確認を取ってから)
   - CLAUDE.md の「実費が出る操作は推定 $5 超または 30 分超のものだけ…承認を待つ」の行を、「取り消せない操作と外部への作用(投稿・push・削除・課金の有効化)だけ、実行前に確認する」に置き換える。このPCでは金額で止めない
   - 小さく閉じた1つの課題は subagent に分担させない(分担で所要時間が1.2〜1.5倍に延びた研究がある)。独立した作業の並列化や、大量の探索の隔離には使ってよい
   - 適用後、measure_tokens.sh の値と、いつもの作業1件の所要時間を記録して報告する
