#!/usr/bin/env bash
# shellcheck source=../../../lib/question.sh
. /opt/lab/lib/question.sh
read -r -a us <<<"$USERS"
bad=${us[$BADIDX]}
rb_of() { echo "access-$(printf '%s' "$1$NSW" | sha256sum | cut -c1-6)"; }
answer_ok() { [[ $(tr -d '[:space:]' <"$OUT" 2>/dev/null) == "$bad" ]]; }
check "$OUT names the user" answer_ok
check "RoleBinding of that user was deleted" missing rolebinding "$(rb_of "$bad")" -n "$NS"
for u in "${us[@]}"; do [[ $u == "$bad" ]] && continue; check "RoleBinding of $u was kept" exists rolebinding "$(rb_of "$u")" -n "$NS"; done
finish
