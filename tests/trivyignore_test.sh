#!/usr/bin/env bash
# Every CVE exception must expire and carry the known CVE-2026-97044 entry where needed.
# Run: tests/trivyignore_test.sh
set -u
root=$(cd "$(dirname "$0")/.." && pwd)
failures=0
fail() { echo "FAIL: $1"; failures=$((failures + 1)); }

while IFS= read -r file; do
  while IFS= read -r line; do
    grep -Eq '^CVE-[0-9]{4}-[0-9]+ exp:20[0-9]{2}-[0-9]{2}-[0-9]{2}$' <<<"$line" || fail "$file: entry without expiry date: $line"
  done < <(grep -vE '^\s*(#|$)' "$file")
done < <(find "$root/images" -name .trivyignore)

# Go-based upstream binaries built with Go 1.27.4 or older, no fixed release yet.
for comp in argocd cloudnative-pg keda keda-admission-webhooks keda-metrics-apiserver openbao prometheus strimzi-kafka; do
  grep -q '^CVE-2026-97044 exp:2027-01-12$' "$root/images/$comp/.trivyignore" 2>/dev/null || fail "$comp: missing CVE-2026-97044 exception"
done

[ "$failures" -eq 0 ] && echo "all tests passed"
exit "$failures"
