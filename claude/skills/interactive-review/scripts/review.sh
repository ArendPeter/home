#!/usr/bin/env bash
# Manage the user's pending (draft) GitHub review on a PR. Nothing is visible to
# others until `submit`.
#
# Usage (comment bodies are read from stdin):
#   review.sh comment <pr-url> <path> <line> [start_line] [side]   # line comment; side LEFT|RIGHT (default RIGHT)
#   review.sh file-comment <pr-url> <path>                         # comment on a file as a whole
#   review.sh status <pr-url>                                      # list the draft's comments
#   review.sh submit <pr-url> <APPROVE|REQUEST_CHANGES|COMMENT>    # stdin: optional summary body
#
# The line numbers are in the head version of the file (RIGHT) or the base version (LEFT), and
# they must fall inside a diff hunk, because GitHub rejects comments on lines outside the diff.
set -euo pipefail

cmd=$1 url=$2; shift 2
if [[ ! "$url" =~ github\.com/([^/]+)/([^/]+)/pull/([0-9]+) ]]; then
  echo "error: expected a PR URL like https://github.com/owner/repo/pull/123" >&2; exit 1
fi
owner=${BASH_REMATCH[1]} name=${BASH_REMATCH[2]} number=${BASH_REMATCH[3]}

pr_info() {
  gh api graphql -f o="$owner" -f r="$name" -F n="$number" -f query='
    query($o:String!,$r:String!,$n:Int!){repository(owner:$o,name:$r){pullRequest(number:$n){
      id headRefOid reviews(states:PENDING,first:10){nodes{id viewerDidAuthor}}}}}' \
    --jq '.data.repository.pullRequest | [.id, .headRefOid, ([.reviews.nodes[] | select(.viewerDidAuthor) | .id][0] // "")] | @tsv'
}

pending_review() { # prints the draft review's id, creating the draft if needed
  local pr_id head rid
  IFS=$'\t' read -r pr_id head rid < <(pr_info)
  if [[ -z "$rid" ]]; then
    rid=$(gh api graphql -f pr="$pr_id" -f c="$head" -f query='
      mutation($pr:ID!,$c:GitObjectID){addPullRequestReview(input:{pullRequestId:$pr,commitOID:$c}){pullRequestReview{id}}}' \
      --jq '.data.addPullRequestReview.pullRequestReview.id')
  fi
  echo "$rid"
}

case "$cmd" in
  comment)
    path=$1 line=$2 start=${3:-} side=${4:-RIGHT}
    body=$(cat); rid=$(pending_review)
    if [[ -n "$start" && "$start" != "$line" ]]; then
      gh api graphql -f rid="$rid" -f path="$path" -f body="$body" -F line="$line" -F sl="$start" -f side="$side" -f query='
        mutation($rid:ID!,$path:String!,$body:String!,$line:Int!,$sl:Int!,$side:DiffSide!){
          addPullRequestReviewThread(input:{pullRequestReviewId:$rid,path:$path,body:$body,line:$line,side:$side,startLine:$sl,startSide:$side}){thread{id}}}' \
        --jq '.data.addPullRequestReviewThread.thread.id'
    else
      gh api graphql -f rid="$rid" -f path="$path" -f body="$body" -F line="$line" -f side="$side" -f query='
        mutation($rid:ID!,$path:String!,$body:String!,$line:Int!,$side:DiffSide!){
          addPullRequestReviewThread(input:{pullRequestReviewId:$rid,path:$path,body:$body,line:$line,side:$side}){thread{id}}}' \
        --jq '.data.addPullRequestReviewThread.thread.id'
    fi
    ;;
  file-comment)
    path=$1; body=$(cat); rid=$(pending_review)
    gh api graphql -f rid="$rid" -f path="$path" -f body="$body" -f query='
      mutation($rid:ID!,$path:String!,$body:String!){
        addPullRequestReviewThread(input:{pullRequestReviewId:$rid,path:$path,body:$body,subjectType:FILE}){thread{id}}}' \
      --jq '.data.addPullRequestReviewThread.thread.id'
    ;;
  status)
    IFS=$'\t' read -r _ _ rid < <(pr_info)
    if [[ -z "$rid" ]]; then echo "no pending review"; exit 0; fi
    gh api graphql -f rid="$rid" -f query='
      query($rid:ID!){node(id:$rid){... on PullRequestReview{comments(first:100){nodes{path line body}}}}}' \
      --jq '.data.node.comments.nodes[] | "\(.path):\(.line // "file")  \(.body)"'
    ;;
  submit)
    event=$1; body=$(cat || true); rid=$(pending_review)
    gh api graphql -f rid="$rid" -f e="$event" -f b="$body" -f query='
      mutation($rid:ID!,$e:PullRequestReviewEvent!,$b:String){
        submitPullRequestReview(input:{pullRequestReviewId:$rid,event:$e,body:$b}){pullRequestReview{state url}}}' \
      --jq '.data.submitPullRequestReview.pullRequestReview | "\(.state) \(.url)"'
    ;;
  *) echo "unknown command: $cmd" >&2; exit 1 ;;
esac
