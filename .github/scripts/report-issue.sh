#!/usr/bin/env bash
# 점검 실패를 이슈 하나로 모은다: 같은 라벨의 열린 이슈가 있으면 코멘트, 없으면 새로 연다.
# 매주 새 이슈가 쌓이지 않게 하려는 것이다.
# 사용: report-issue.sh <label> <title> <body-file>   (env: GH_TOKEN, GH_REPO)
set -euo pipefail
label="$1"; title="$2"; body="$3"
existing="$(gh issue list --label "$label" --state open --limit 1 --json number --jq '.[0].number // empty')"
if [ -n "$existing" ]; then
  gh issue comment "$existing" --body-file "$body"
  echo "기존 이슈 #$existing 에 코멘트"
else
  gh label create "$label" --color D93F0B --description "site-checks 자동 점검" --force >/dev/null
  gh issue create --title "$title" --label "$label" --body-file "$body"
fi
