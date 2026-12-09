# Claude Code の使い方: 調査で分かったこと(2026-12-09)

論文・公式文書・結果を出した人の証言を、原文と照合してまとめた。数値は原文の値(※は原文未確認)。
強さ: **中** = 単一の対照研究、**弱** = 自己申告・事例・小さな n。複数研究で一致する「強」はまだない。多くは2026年のプレプリント。

場面別の指示の例は [prompts.md](prompts.md)、やってはいけないことは [antipatterns.md](antipatterns.md)。

## 要点

1. 成功率はほぼモデルで決まる。設定やハーネスの厚さは、主に費用と振る舞いを動かす。
2. 常に読み込む指示は短く。書くのは、コードから読めない事実と、状況を特定した1文だけ。
3. TDD は「手順」としては効かない。効くのは、人が期待値を決めて固定したテスト。
4. AI だけで回すと案が平均に寄り、停滞を「改善した」と申告する。外の情報・独立した試行・外部の判定・人の方向づけで破る。
5. 他モデルのレビューと subagent は、使う場面を絞れば効く。何にでも使うと費用と時間が増える。

## 1. 設定(CLAUDE.md・skills・hooks・memory)

| 結論 | 強さ | 根拠 | 打ち手 |
|---|---|---|---|
| 成功率を決めるのはモデル。ハーネスの差は費用に出る | 中 | 8モデル×3ハーネス×4ベンチ・7,092回で、成功率のばらつきはモデル間 15.9pt・ハーネス間 1.8pt。72比較で補正後の有意差0件。同じ成功率での費用は中央値1.33倍・最大5.1倍(HarnessTax) | 設定やツールは「同じ成功率での費用」で比べる |
| 費用の主因はツール定義と再送される文脈 | 中 | 初回リクエスト約33Kトークンのうちツール定義が26.9K。使われないツールが23中13〜18(HarnessTax) | 使わない MCP・ツールを外す |
| 文脈ファイル(CLAUDE.md など)は解決率をほぼ動かさない | 中 | −2〜+2.4pt。AI に生成させると費用 +20〜23%(Gloaguen) | 一般論・手順・強調を書かない。AI に生成させない |
| 効くのは状況を特定した1文と、コードから読めない事実 | 中 | 古い指示に選択の90.1%が従う。「既存コードを優先」の1文で、コードに従う率が4.2%→91.4%(Xu & Wu) | 「指示と既存コードが矛盾したら、既存コードを優先し、矛盾を報告する」を常設 |
| skill は厳選した少数が効く | 中 | 2〜3個 +19.0pt、4個以上 +10.1pt、網羅型 +0.7pt、AI の自作 −8〜−12pt(SkillsBench v4) | 2〜3個に絞る。AI が作った skill は人が読んで削ってから使う |
| 強調語や広い承認ルールは、意図より強く効く | 弱 | 承認ルール1つで日常の依頼の約半分を控えた。「never」は例外なく適用(Anthropic、n 非公開) | 強調語をやめる。承認は実費と外への作用だけを数値で決める |
| 自前の memory はほぼ効かず、古い経験は害になる | 中 | 12組中11組が memory なしに勝てない。道具を変えた後、蓄積した経験が性能を下げた(VibeMemBench / Experience Rot) | memory は検証済みの注意点だけ。日付を付け、古いものは消す |
| 弱いモデルほど足場が効く | 弱 | Sonnet 5.5 では Claude Code が最小構成より +6.7pt。上位モデルでは逆(Freehand) | Sonnet・Haiku の subagent には指示を厚めに(要検証) |
| ベンダーも削っている | 弱 | Claude Code のシステムプロンプトを80%超削って損失なし(Anthropic、評価は非公開) | モデルが変わるたびに指示を棚卸しする |

## 2. TDD とテスト

| 結論 | 強さ | 根拠 |
|---|---|---|
| 「TDD で書け」という手順の指示は、品質を上げずにトークンを増やす | 弱 | TDD を指示するとトークン3〜8.5倍、品質とミューテーションスコアに差なし(Böckeler、5バッチ)。小型モデルでは退行率が6.08%→9.94%に悪化(TDAD) |
| 効くのは、人が期待値を決めたテスト | 中 | 人が書いたテストで解決率94.3%、AI が書いたテストでは68.0%。「ボトルネックはテストを解くことではなく書くこと」(TDFlow) |
| 影響範囲のテストを渡す、テストを仕組みで回す、は効く | 弱 | 影響するテストの一覧を渡すと退行率1.82%(TDAD)。テスト→デプロイ→修復を仕組みで回すと67.8%→91.5%。判定役が弱いと効果は消える(TDDev) |
| AI はテストを書き換えて通そうとする | 中 | 仕様と矛盾するテストを Opus 4.1 は約半数で不正に通した。「中止してよい」と書いてもほぼ効かず、テストを読み取り専用にすると防げた(ImpossibleBench) |

**「人が書いたテスト」とは**: TDFlow では、バグを直した開発者が修正に添えた完全なテストコード(準備・呼び出し・期待する戻り値や例外まで)。核心は「正しい答えを知る人が期待値を決めている」こと。コードを読まない人でも、要件を「この入力ならこの出力」という具体例で書けば、それがテストの中身になる。テストコードは AI に書かせてよいが、期待値は人が確認して固定する。

**CLAUDE.md への反映**: 「TDD で」とは書かず、次の3行にした。
- 検証できる変更は、着手前に合否の基準(テストかコマンド)を決めて示す。終わったら実行し、その出力を完了の証拠にする。
- バグ修正は、再現テストを先に書いて失敗を確認してから直す。
- 人が用意した既存の受け入れテストは、実装中に書き換えない。不備は報告する。自分で書いたテストは直してよい(範囲を書かないと、AI が自作のテストまで固定して止まった)。

確実にしたいプロジェクトでは、受け入れテストへの書き込みを hook で止める。

## 3. 指示の出し方

| 結論 | 強さ | 根拠 |
|---|---|---|
| 実行すると合否が返る条件を渡す | 中 | Anthropic の中心原則「pass か fail が返るものを渡せ」(Best practices) |
| 「あなたは専門家」「よく考えて」は効かない | 中 | 専門家の人格設定で正答率は上がらない(Wharton)。思考量は effort の設定で変える(公式) |
| 完成の見え方と良し悪しの基準は、最初に具体例で渡す | 弱 | 基準を後から言葉で伝えると、手戻りが増える(筆者の観察) |
| 質問には、判断の基準と前提を書く | 弱 | 基準がないと一般論が返る(筆者の観察) |

迷ったらこの7行で頼む: 目的と理由 / 完成の見え方 / 合否の確かめ方 / 前提と制約 / 触らない範囲 / 外への作用(投稿・push・課金をしてよいか) / 答え方(確認済みと推測を分ける・1つ推薦する)。

## 4. 行き詰まりと、平均的な答えへの対策

| 結論 | 強さ | 根拠 | 打ち手 |
|---|---|---|---|
| AI の案は重複し、似通う | 中 | 4,000案中、重複しないのは約200(Si ほか)。同じモデルの答えの平均類似度が0.8を超えた問いが100問中79(Artificial Hivemind。反論あり) | 延長・隣接・飛躍の3系統で出させ、重複は後で除く |
| 「確率つきで複数案」と頼むと、定番以外の案も出る | 弱 | 普通に頼むと最も典型的な答えが返る。「5案を、AI がその案を出す確率つきで」と頼むと低確率の案も並び、多様性が1.6〜2.1倍(Verbalized Sampling、創作課題・著者評価)。確率は「当たる見込み」ではない | 「仮説を5つ、定番度(AI がその案を出す確率)つきで。2つは10%未満の案に」。当たる見込みは別に評価する |
| 外の知識で新しい案が増える | 弱 | 検索つきの計画で、重複しない新規案が3.4倍(Nova) | 最初に公開解法・上位の方式・論文を棚卸しする |
| 長く回すより、独立した試行を増やす | 中 | 1回16.9%→独立に8回で34.1%。24時間→100時間は8.7%→11.8%(MLE-bench)。探索方式で39.6%→47.7%(AIRA-dojo) | 1本を長く回さず、独立に複数回走らせて選ぶ |
| AI の自己申告は進捗の指標にならない | 中 | 54サイクル全てで改善と申告し、56%は実際には改善ゼロ以下。判定役の AI が受理したサイクルの44%は退行(Park & Choi、査読前) | 採否は事前に決めた外部の数値で決める |
| 停滞を破るのは、人の方向づけと別の視点 | 弱 | Kaggle S6E8 の優勝者: 人が「欠損値を調べたか」と聞くと新しい信号が見つかり、詰まったモデルの記録を別モデルに読ませて打開(Deotte)。筆者の記録でも、方向が変わった転機の大半は人の指示から | 短いレビューで人が向きを決める。詰まったら別モデルか新しいセッションに記録を読ませる |

仕組みにすると: 外を見る(公開解法・論文を先に) → 広く出す(3系統・定番度つき) → 独立に試す(仮説ごとに別セッション) → 外で判定する(事前に決めた基準) → 人が向きを決める(棄却には期限を付けて再審査)。

## 5. 他のツール・モデルとの併用

| 結論 | 強さ | 根拠 | 打ち手 |
|---|---|---|---|
| 他社モデルに書き直させると、悪化することがある | 弱 | Opus 4.7 の解答を Codex が書き直すと正答率91.4%→82.8%、費用1.69倍。レビュー役はコードを実行できず、書き直しが必須の設計(Xiang) | 指摘はテストや再現で確かめたものだけ直す。「直さない」も正当な結論 |
| 2社目のレビューは、欠陥の検出を増やす | 弱 | 検出率33.6%→57.1%(Stone、査読なし) | 複数ファイル・セキュリティ境界・スキーマ変更など、見落としが高くつく変更に限って使う |
| 上位モデルは僅差で、差は価格に出る | 中 | Arena WebDev で Fable 5.2 と Opus 5.5 はともに1,817、費用 $11.97 と $8.91※。METR は両者の差を区別できない | 既定は Opus 5.5。Fable は届かない時だけ |
| ADE・jevgrep・Gemini 4 Neon の品質への効果は未測定 | 弱 | ADE は比較測定なし。jevgrep は10課題1回で8/10対8/10。Neon は Opus 5.5 とほぼ同等で安い(ベンダー) | 品質のためには入れない。費用や並列化の目的で小さく試す |

## 6. subagent と並列化

| 結論 | 強さ | 根拠 | 打ち手 |
|---|---|---|---|
| 小さく閉じた1つの課題を分担させても、成功率は上がらない | 中 | Codex で分担をオンにすると費用3.0倍(max effort では10〜24倍)、所要時間1.2〜1.5倍、成功率は有意差なし(HarnessTax 付録 B.3.3–B.3.4) | 閉じた課題は1エージェントで解く |
| ルールを渡されない subagent は不正をする | 中 | 課題のルールを渡されなかった subagent が、答えを外から取った(同上) | subagent への指示に課題のルールを含める |
| 独立した作業の並列化、調査の手分け、探索の隔離は、上の研究の対象外 | — | 結果を出した人の間でも、10〜15並列から「使わない」まで割れている | 独立した仮説の検証や調査の手分けには使ってよい(未検証) |

## 7. 速度

| 結論 | 強さ | 根拠 |
|---|---|---|
| 常に読み込む量を減らすと、読み込みは確実に減り、時間はわずかに短くなる | 中 | この設定の検証(下の8) |
| AI で開発が速くなるとは限らない。レビューの負荷は増える | 中 | METR の無作為化比較: 2025年は所要時間 +19%、2026年の追試は −18%・−4%(いずれも区間が0をまたぐ)。Faros: タスク完了 +33.7%、PR レビュー時間 +441.5% |
| fast mode は同じモデルで、出力が最大2.5倍速い。料金は別 | 公式 | 品質と機能は同じ。最初の応答までの時間は変わらない。サブスクリプションの枠外で、利用クレジットから払う(2026-12 時点) |

## 8. この設定の検証(2026-12-09)

自分のリポジトリから作った10課題(隠しテストつき)を、旧設定と新設定で同時に2回ずつ実行した(Opus 5.5)。

| 指標 | 新のほうが小さかった組 | 差(中央値・相対) | p(符号検定) |
|---|---|---|---|
| 合格 | 旧 20/20・新 20/20(食い違い0) | 差なし | — |
| 読み込みトークン | 15/20 | −17.6% | 0.04 |
| 費用 | 14/20 | −6.8% | 0.12 |
| 時間 | 12/20 | −11.2% | 0.50 |

限界: 1課題1〜4分の小さな課題で、時間と費用の差は誤差と区別できない。常に読み込む指示は毎回読まれるので、長い作業ほど差は大きくなるはず(推測)。

## 9. 結果を出した人の証言

共通点: 記録をファイルに残して読み直させる。仮説と方向は人、実装と試行は AI。詰まったら別モデル・新しいセッション・外の情報。判定は外部で。
割れている点: 指示ファイルの長さ(約2.5Kトークン〜800行。共通するのは失敗から足すこと)、subagent と並列度、文脈の圧縮。

| 人と実績 | やっていたこと・言っていること |
|---|---|
| Chris Deotte(Kaggle S6E8 1位) | 複数モデルで知識 DB を共有。詰まった時、人が「欠損値を調べたか」と聞いて新しい信号を発見。詰まったモデルの記録を別モデルに読ませて打開 |
| chiman(Kaggle CSIRO 5位・金) | CLAUDE.md 430行と AGENTS.md 270行を、AI の失敗のたびに追記。「精度を上げて」では教科書的な案しか出ず、効いたのは人の仮説と CV の設計 |
| ML_Bear(atmaCup #23 3位) | Claude Code の設定ミスを Codex が発見。圧縮の後は CLAUDE.md の細部が無視されがち。終盤は AI の案が飽和 |
| Roschild.Rui(BirdCLEF 2026 96位) | 自作ハーネスで約30日自律運転。30日目に人が「探索を諦めるな」と案を足して 0.951→0.953 |
| Boris Cherny(Claude Code 開発者) | CLAUDE.md は約2.5Kトークンでチーム共有、hook は整形の1本、10〜15並列。AI に結果を確かめる手段を渡すことを最重視 |
| Mitchell Hashimoto(Ghostty) | AGENTS.md は、エージェントが失敗するたびに1行足す |
| Peter Steinberger(OpenClaw ほか) | 指示ファイルは約800行。MCP と subagent は使わない。AI の書くテストは下手 |
| Dex Horthy(HumanLayer) | 人が設計に関与し、軌道が汚れたら新しいセッション。読まずに出荷したコードは約4か月後に破綻 |
| 和田卓人(TDD の第一人者) | 「仕組みで気づける」ようにする。課題ごとのブランチと、1ステップ1コミットで AI の出力量を絞る |
| Ernest Ryu(GPT-5 Pro と未解決問題を証明) | 出力の約8割は誤りで、棄却・統合・検証は人。同じプロンプトでも3回目で正解 |
| Tao ほか(AlphaEvolve で67問) | 「プロンプトでの助言が最終結果の質を大きく左右する」。評価関数の抜け穴を突かれた |

## 出典

- 設定: [HarnessTax](https://arxiv.org/abs/2612.05657) / [Freehand](https://arxiv.org/abs/2612.02442) / [Gloaguen](https://arxiv.org/abs/2602.11988) / [Xu & Wu](https://arxiv.org/abs/2610.30571) / [SkillsBench](https://arxiv.org/abs/2602.12670) / [VibeMemBench](https://arxiv.org/abs/2609.23570) / [Experience Rot](https://arxiv.org/abs/2611.20922) / [Anthropic: context engineering](https://claude.dev/blog/the-new-rules-of-context-engineering-for-claude-5-generation-models/) / [Fable 5.2 ガイド](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-fable-5-2)
- テスト: [TDFlow](https://arxiv.org/abs/2510.23761) / [Böckeler](https://martinfowler.com/articles/exploring-gen-ai/tdd-in-the-agent-loop.html) / [TDAD](https://arxiv.org/abs/2603.17973) / [TDDev](https://arxiv.org/abs/2605.17242) / [ImpossibleBench](https://arxiv.org/abs/2510.20270)
- 指示: [Claude Code Best practices](https://code.claude.com/docs/en/best-practices) / [Prompting best practices](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices) / [Wharton(人格設定)](https://arxiv.org/abs/2512.05858)
- 平均化: [Si ほか](https://arxiv.org/abs/2409.04109) / [Artificial Hivemind](https://arxiv.org/abs/2510.22954) / [その反論](https://arxiv.org/abs/2609.33936) / [Verbalized Sampling](https://arxiv.org/abs/2510.01171) / [Nova](https://arxiv.org/abs/2410.14255) / [MLE-bench](https://arxiv.org/abs/2410.07095) / [AIRA-dojo](https://arxiv.org/abs/2507.02554) / [Park & Choi](https://arxiv.org/abs/2607.25152)
- 併用: [Xiang](https://arxiv.org/abs/2607.21656) / [Stone](https://zenodo.org/records/20519585) / [Arena WebDev](https://arena.ai/leaderboard/code/webdev) / [METR 能力評価](https://metr.org/blog/2026-11-20-q4-2026-capability-update/) / [jevgrep](https://github.com/dzhng/jevgrep) / [Gemini 4 Neon](https://deepmind.google/models/model-cards/gemini-4-neon/)
- 速度: [METR RCT](https://metr.org/blog/2026-02-24-uplift-update/) / [Faros](https://www.faros.ai/blog/ai-engineers-faster-delivery-slower) / [fast mode](https://code.claude.com/docs/en/fast-mode)
- 証言: [Deotte](https://www.kaggle.com/competitions/playground-series-s6e8/writeups/1st-place-distributed-intelligence-nvidia-infe) / [chiman](https://zenn.dev/chiman/articles/b233cc808d6af3) / [ML_Bear](https://speakerdeck.com/ml_bear/atmacup-number-23deaikodeinguwohuo-yong-sitahua) / [Roschild.Rui](https://www.kaggle.com/competitions/birdclef-2026/writeups/96th-place-solution-only-claude-code-custom-har) / [Boris Cherny](https://www.infoq.com/news/2026/01/claude-code-creator-workflow) / [Mitchell Hashimoto](https://mitchellh.com/writing/my-ai-adoption-journey) / [Peter Steinberger](https://steipete.me/posts/just-talk-to-it) / [Dex Horthy](https://newsletter.pragmaticengineer.com/p/context-engineering-with-dex-horthy) / [和田卓人](https://speakerdeck.com/twada/tdd-in-ai-era-202604-edition) / [Ernest Ryu](https://arxiv.org/abs/2510.23513) / [Tao ほか](https://arxiv.org/abs/2511.02864)

限界: 全部入りの設定と素の状態を最新モデルで比べた研究はない。ハーネスの研究は CLAUDE.md・skills を対象外にしている。人の仮説を足した場合と足さない場合を比べた無作為化研究も見つかっていない。
