#!/usr/bin/env bash
# Issue と Discord フォーラムのスレッドをつなぐスクリプト
# .github/workflows/discord.yml から呼ばれる
#
# 決まり
# - スレッドを持つのは「子を持つ Issue」と「親のいない Issue」だけ
# - それ以外（親がいて子がいない Issue）は、親のスレッドに書き込む
# - スレッド ID は、そのスレッドを持つ Issue に「<!-- discord-own-thread: 数字 -->」のコメントで残す
#   （<!-- --> で囲むので Issue の画面には表示されない）
set -euo pipefail

REPO="$GITHUB_REPOSITORY"
MARK="discord-own-thread: "

api() { gh api -H "X-GitHub-Api-Version: 2022-11-28" "$@"; }

# Discord に送り、書き込んだスレッドの ID を返す
# 1つ目：スレッド ID（空なら新しいスレッドを立てる） 2つ目：本文 3つ目：新しいスレッドの名前
post() {
  local tid="$1" content="$2" name="${3:-}" url body res
  if [ -n "$tid" ]; then
    url="$WEBHOOK?thread_id=$tid&wait=true"
    body=$(jq -n --arg c "$content" '{content: $c[0:2000]}')
  else
    url="$WEBHOOK?wait=true"
    body=$(jq -n --arg c "$content" --arg n "$name" '{content: $c[0:2000], thread_name: $n[0:100]}')
  fi
  res=$(curl -s -H "Content-Type: application/json" -d "$body" "$url")
  sleep 1 # Discord の送信回数の制限に引っかからないように少し待つ
  if ! echo "$res" | jq -e .channel_id > /dev/null 2>&1; then
    echo "Discord に断られた: $res" >&2
    return 1
  fi
  echo "$res" | jq -r .channel_id
}

title_of()    { api "repos/$REPO/issues/$1" --jq .title; }
url_of()      { echo "https://github.com/$REPO/issues/$1"; }
# Discord で押せるリンクにする。<> で囲むと、リンクの下に大きなプレビューが出ない
link_of()     { printf '[#%s %s](<%s>)' "$1" "$2" "$(url_of "$1")"; }
# 親がいないときは GitHub が「見つからない」と返すので、そのときは何も返さない
parent_of()   {
  local p
  if p=$(api "repos/$REPO/issues/$1/parent" --jq .number 2> /dev/null) && [[ "$p" =~ ^[0-9]+$ ]]; then
    echo "$p"
  fi
}
child_count() { api "repos/$REPO/issues/$1" --jq '.sub_issues_summary.total // 0'; }
own_thread()  {
  api "repos/$REPO/issues/$1/comments" --paginate \
    --jq ".[] | select(.body | contains(\"$MARK\")) | .body" | head -n 1 | sed -E "s/.*$MARK([0-9]+).*/\\1/"
}

# この Issue がスレッドを持つか
is_owner() {
  [ "$(child_count "$1")" -gt 0 ] || [ -z "$(parent_of "$1")" ]
}

# スレッドを持つ Issue のスレッド ID を返す。まだなければ立てる
ensure_thread() {
  local n="$1" tid
  tid=$(own_thread "$n")
  if [ -z "$tid" ]; then
    tid=$(post "" "$(url_of "$n")" "#$n $(title_of "$n")")
    gh issue comment "$n" -R "$REPO" --body "<!-- $MARK$tid -->" > /dev/null
  fi
  echo "$tid"
}

# この Issue の知らせを書き込むスレッド ID（自分か、スレッドを持つ一番近い親）
target_thread() {
  local n="$1"
  while ! is_owner "$n"; do n=$(parent_of "$n"); done
  ensure_thread "$n"
}

# 子タスクの一覧を、親のスレッドに書き込む
# Discord は1回に2000文字までなので、長いときは分けて送る
post_children() {
  local n="$1" tid="$2" line chunk="子タスクの一覧"
  while IFS= read -r line; do
    if [ $((${#chunk} + ${#line} + 1)) -gt 1900 ]; then
      post "$tid" "$chunk" > /dev/null
      chunk=""
    fi
    chunk="${chunk:+$chunk
}$line"
  done < <(api "repos/$REPO/issues/$n/sub_issues" --paginate \
    --jq '.[] | "- [#\(.number) \(.title)](<\(.html_url)>)（\(if .state == "open" then "未完了" else "完了" end)）"')
  if [ "$chunk" != "子タスクの一覧" ] && [ -n "$chunk" ]; then
    post "$tid" "$chunk" > /dev/null
  fi
}

case "$EVENT_ACTION" in
  opened)
    # 「Create sub-issue」で作られた場合、親が付くまで少し待つ
    sleep 15
    if is_owner "$NUMBER"; then
      ensure_thread "$NUMBER" > /dev/null
    else
      tid=$(target_thread "$NUMBER")
      post "$tid" "子タスク追加：$(link_of "$NUMBER" "$TITLE")" > /dev/null
    fi
    ;;

  closed | reopened)
    if [ "$EVENT_ACTION" = "reopened" ]; then
      msg="再開"
    elif [ "$REASON" = "not_planned" ]; then
      msg="Closed（やらないことにした）"
    else
      msg="Closed（完了）"
    fi
    tid=$(target_thread "$NUMBER")
    post "$tid" "$msg：$(link_of "$NUMBER" "$TITLE")" > /dev/null
    ;;

  edited)
    # 本文だけの編集では何もしない
    if [ -z "${OLD_TITLE:-}" ]; then exit 0; fi
    tid=$(target_thread "$NUMBER")
    post "$tid" "タイトル変更：$(link_of "$NUMBER" "$TITLE")
「$OLD_TITLE」から「$TITLE」に変わりました" > /dev/null
    ;;

  resync)
    # 1. 以前の仕組みで残したスレッド ID のコメントを全部消す
    for n in $(api "repos/$REPO/issues?state=all&per_page=100" --paginate \
        --jq '.[] | select(.pull_request | not) | .number'); do
      for cid in $(api "repos/$REPO/issues/$n/comments" --paginate \
          --jq ".[] | select(.user.login == \"github-actions[bot]\")
                    | select((.body | contains(\"discord-thread-id: \")) or (.body | contains(\"$MARK\")))
                    | .id"); do
        api -X DELETE "repos/$REPO/issues/comments/$cid"
      done
    done
    # 2. 開いている Issue のうち、スレッドを持つものに今の題名でスレッドを立て直す
    for n in $(api "repos/$REPO/issues?state=open&per_page=100" --paginate \
        --jq '.[] | select(.pull_request | not) | .number' | sort -n); do
      is_owner "$n" || continue
      tid=$(ensure_thread "$n")
      post_children "$n" "$tid"
    done
    ;;

  *)
    echo "対象外のイベント: $EVENT_ACTION"
    ;;
esac
