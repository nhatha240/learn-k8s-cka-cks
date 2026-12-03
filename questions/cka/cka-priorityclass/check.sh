#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
highest=$(k get priorityclass -o json | jq --arg pc "$PC" '[.items[] | select((.metadata.name|startswith("system-")|not) and .metadata.name != $pc) | .value] | max')
if [[ $MODE == below-system ]]; then want=$(( highest - 1 )); else want=$(( highest + 1000 )); fi
check "PriorityClass $PC has value $want" jp_eq "$want" priorityclass "$PC" -o jsonpath='{.value}'
check "$PC is not globalDefault and preempts lower priority" jp_eq "/PreemptLowerPriority" priorityclass "$PC" \
  -o jsonpath='{.globalDefault}/{.preemptionPolicy}'
check "Deployment $APP uses $PC" jp_eq "$PC" deploy "$APP" -n "$NS" -o jsonpath='{.spec.template.spec.priorityClassName}'
running_with_prio() { [[ "$(k -n "$NS" get pods -l "app=$APP" -o jsonpath='{.items[*].spec.priority}' | tr ' ' '\n' | sort -u)" == "$want" ]] && deploy_ready "$NS" "$APP" 5s; }
check "running Pods have priority $want" eventually 90 running_with_prio
finish
