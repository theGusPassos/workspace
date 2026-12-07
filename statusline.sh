#!/usr/bin/env bash
# Status line: model, context use, and the 5-hour and weekly limits.
# rate_limits arrives only after the first reply, so those parts may be missing.
j=$(cat)
model=$(jq -r '.model.display_name' <<<"$j")
ctx=$(jq -r '.context_window.used_percentage // 0 | floor' <<<"$j")
h5=$(jq -r '.rate_limits.five_hour.used_percentage // empty | floor' <<<"$j")
wk=$(jq -r '.rate_limits.seven_day.used_percentage // empty | floor' <<<"$j")
reset=$(jq -r '.rate_limits.five_hour.resets_at // empty' <<<"$j")
out="$model · ctx ${ctx}%"
if [ -n "$h5" ]; then
  out+=" · 5h ${h5}%"
  [ -n "$reset" ] && out+=" (resets $(date -d @"$reset" +%H:%M))"
fi
[ -n "$wk" ] && out+=" · week ${wk}%"
echo "$out"
