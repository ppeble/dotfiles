#!/usr/bin/env bash
# PreToolUse/Bash guard: force a confirmation prompt for any state-changing
# kubectl or argocd command. Reads the hook JSON on stdin, emits an "ask"
# permission decision when the command looks mutating, otherwise stays silent
# so the normal permission flow (and read-only kubectl/argocd) proceeds
# untouched.
#
# ponytail: broad content scan. It OVER-asks (a read-only command that merely
# mentions a mutating word, or a pod name like "my-set-pod", triggers a prompt)
# and never UNDER-asks. That trade is deliberate: a write can hide
# inside `kubectl exec ... redis-cli slaveof`, so catching all kubectl
# exec + any mutating verb anywhere in the command (pipes/compound included) is
# the point. Upgrade path if prompts get noisy: parse the kubectl subcommand
# position instead of scanning the whole string.

cmd=$(jq -r '.tool_input.command // empty')
[ -z "$cmd" ] && exit 0

# argocd: ask for every invocation outside a read-only allowlist, so unknown or
# future subcommands prompt by default. An "argocd" word counts as an
# invocation when it is in command position (after env assignments and
# wrappers like sudo/timeout) or when, past any global flags, the next word is
# a real argocd command group (catches "xargs argocd app delete" and
# "bash -c 'argocd app sync x'"). "grep argocd file.yaml" matches neither.
# ponytail: quotes are stripped, not parsed, so a quoted phrase such as
# git commit -m "argocd app sync" over-asks. Never under-asks.
argocd_groups=' account admin app appset cert cluster completion configure context gpg help login logout proj relogin repo repocreds version '
argocd_value_flags=' --argocd-context --auth-token --client-crt --client-crt-key --config --controller-name --grpc-web-root-path -H --header --http-retry-max --kube-context --logformat --loglevel --port-forward-namespace --redis-compress --redis-haproxy-name --redis-name --repo-server-name --server --server-crt --server-name '

argocd_read_only() { # $1=group $2=subcommand
  case "$1" in login|logout|relogin|version|context|completion) return 0 ;; esac
  case "$1:$2" in
    app:get|app:list|app:history|app:manifests|app:diff|app:resources|app:logs) return 0 ;;
    appset:get|appset:list|cluster:get|cluster:list|proj:get|proj:list|repo:get|repo:list|gpg:get|gpg:list) return 0 ;;
    repocreds:list|cert:list) return 0 ;;
    account:get|account:get-user-info|account:list|account:can-i) return 0 ;;
  esac
  return 1
}

# aws: ask for every invocation in command position outside a read-only
# allowlist of operation verbs, so unknown verbs prompt by default. Reads that
# print credentials or secrets still ask. Incidental words ("grep aws",
# "my-wrapper aws devops") pass. A script that runs aws internally is invisible
# here.
aws_value_flags=' --profile --region --output --query --endpoint-url --ca-bundle --color --cli-binary-format --cli-read-timeout --cli-connect-timeout '

aws_read_only() { # $1=service $2=operation, words[] is the segment
  case "$1:$2" in
    :|help:*|*:help|*:wait) return 0 ;;
    secretsmanager:get-secret-value|secretsmanager:batch-get-secret-value|ecr:get-login-password|ecr:get-authorization-token|ecr-public:get-login-password|ecr-public:get-authorization-token|codeartifact:get-authorization-token|sts:get-session-token|sts:get-federation-token|eks:get-token) return 1 ;;
    ssm:get-parameter*) [[ " ${words[*]} " == *" --with-decryption "* ]] && return 1 || return 0 ;;
    s3:ls|sso:login|sso:logout|configure:list|configure:list-profiles|logs:start-query|logs:tail|dynamodb:query|dynamodb:scan) return 0 ;;
    s3:*|configure:*) return 1 ;;
    *:describe-*|*:get-*|*:list-*|*:head-*|*:batch-get-*|*:lookup-*|*:search-*|*:filter-*) return 0 ;;
  esac
  return 1
}

skip_flags() { # sets j to the first non-flag index of words[] at or after $1; $2 = flags that take a value
  j=$1
  while [ "$j" -lt "${#words[@]}" ]; do
    case "${words[$j]}" in
      -*=*) j=$((j + 1)) ;;
      -*) if [[ "$2" == *" ${words[$j]} "* ]]; then j=$((j + 2)); else j=$((j + 1)); fi ;;
      *) return ;;
    esac
  done
}

argocd_ask=0
aws_ask=0
segments=$(printf '%s' "${cmd//$'\\\n'/ }" | tr -d "\"'\\\\" | tr '|;&()`{}<>' '\n')
while IFS= read -r seg; do
  read -ra words <<<"$seg"
  cmd_pos=1
  for ((i = 0; i < ${#words[@]}; i++)); do
    w=${words[$i]}
    if [[ "$w" == argocd || "$w" == */argocd ]]; then
      skip_flags $((i + 1)) "$argocd_value_flags"; group=${words[$j]}
      if [ "$cmd_pos" = 1 ] || [[ -n "$group" && "$argocd_groups" == *" $group "* ]]; then
        skip_flags $((j + 1)) "$argocd_value_flags"
        argocd_read_only "$group" "${words[$j]}" || argocd_ask=1
      fi
    fi
    if [[ "$cmd_pos" = 1 && ( "$w" == aws || "$w" == */aws ) ]]; then
      skip_flags $((i + 1)) "$aws_value_flags"; service=${words[$j]}
      skip_flags $((j + 1)) "$aws_value_flags"
      aws_read_only "$service" "${words[$j]}" || aws_ask=1
    fi
    case "$w" in
      *=*|-*|[0-9]*|sudo|env|time|timeout|nice|nohup|command|exec|watch|xargs|bash|sh|zsh|if|then|else|elif|do|while|until|!) ;;
      *) cmd_pos=0 ;;
    esac
  done
done <<<"$segments"

if [ "$argocd_ask" = 1 ]; then
  jq -n '{hookSpecificOutput:{hookEventName:"PreToolUse",permissionDecision:"ask",permissionDecisionReason:"argocd command outside the read-only allowlist (could sync, delete, roll back, or change cluster/project/repo config). Confirm the exact command before running."}}'
  exit 0
fi

if [ "$aws_ask" = 1 ]; then
  jq -n '{hookSpecificOutput:{hookEventName:"PreToolUse",permissionDecision:"ask",permissionDecisionReason:"aws command outside the read-only allowlist (a write, an unrecognised verb, or a read that prints credentials or secrets). Confirm the exact command and profile before running."}}'
  exit 0
fi

# Only kubectl commands are in scope.
printf '%s' "$cmd" | grep -Eq '\bkubectl\b' || exit 0

verbs='apply|delete|edit|patch|scale|create|replace|rollout|cordon|drain|uncordon|drain|exec|cp|attach|annotate|label|set|expose|autoscale|taint|evict|run'

if printf '%s' "$cmd" | grep -Eq "\b(${verbs})\b"; then
  jq -n '{hookSpecificOutput:{hookEventName:"PreToolUse",permissionDecision:"ask",permissionDecisionReason:"State-changing kubectl (or kubectl exec, which can hide a write like redis-cli slaveof). Confirm the exact command before running."}}'
fi
exit 0
