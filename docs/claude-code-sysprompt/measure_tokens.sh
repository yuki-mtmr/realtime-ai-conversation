#!/usr/bin/env bash
# 1回の呼び出しで毎回読み込まれるトークン数を測る(Haiku で1回、数セント未満)
set -euo pipefail
d=$(mktemp -d)
cd "$d"
claude -p "OKとだけ返してください。ツールは使わないでください。" --model haiku --max-turns 1 --output-format json < /dev/null > out.json
python3 -I -c 'import json;d=json.load(open("out.json"));u=d.get("usage",{}) or {};print("毎回読み込む量(トークン):",sum((u.get(k) or 0) for k in ("input_tokens","cache_creation_input_tokens","cache_read_input_tokens")),"/ 費用 $",d.get("total_cost_usd"))'
cd /; rm -rf "$d"
