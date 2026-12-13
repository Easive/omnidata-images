#!/usr/bin/env bash
# Calcula a próxima versão SemVer a partir dos commits convencionais
# desde a última tag vX.Y.Z. Imprime a versão (sem "v") ou nada se não há
# mudança que gere versão.
#   feat:                       -> minor
#   fix: / perf:                -> patch
#   tipo!: ou BREAKING CHANGE   -> major (minor enquanto a versão for 0.x)
set -euo pipefail

last=$(git tag --list 'v[0-9]*.[0-9]*.[0-9]*' --sort=-v:refname | head -n1)
if [[ -z "$last" ]]; then
  base="0.0.0"; range="HEAD"
else
  base="${last#v}"; range="${last}..HEAD"
fi
IFS=. read -r major minor patch <<<"$base"

log=$(git log --format='%s%n%b' "$range")
bump=""
if grep -qE '^[a-z]+(\([^)]*\))?!:|^BREAKING[ -]CHANGE' <<<"$log"; then
  bump=major
elif grep -qE '^feat(\([^)]*\))?:' <<<"$log"; then
  bump=minor
elif grep -qE '^(fix|perf)(\([^)]*\))?:' <<<"$log"; then
  bump=patch
fi

if [[ -z "$last" && -z "$bump" ]]; then
  bump=minor # primeira versão: 0.1.0
fi
[[ -z "$bump" ]] && exit 0

if [[ "$bump" == major && "$major" == 0 ]]; then bump=minor; fi
case "$bump" in
  major) major=$((major + 1)); minor=0; patch=0 ;;
  minor) minor=$((minor + 1)); patch=0 ;;
  patch) patch=$((patch + 1)) ;;
esac
echo "${major}.${minor}.${patch}"
