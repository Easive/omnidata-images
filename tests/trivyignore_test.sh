#!/usr/bin/env bash
# Every CVE exception must expire and carry the Go 1.27.5 security-release CVEs where needed.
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
for comp in grafana argocd cloudnative-pg keda keda-admission-webhooks keda-metrics-apiserver openbao prometheus strimzi-kafka; do
  for cve in 97044 97047 97048 97049 97050 97053; do
    grep -q "^CVE-2026-$cve exp:2027-01-12\$" "$root/images/$comp/.trivyignore" 2>/dev/null || fail "$comp: missing CVE-2026-$cve exception"
  done
done

for cve in 21728 28377; do
  grep -q "^CVE-2026-$cve exp:2027-01-12\$" "$root/images/grafana/.trivyignore" || fail "grafana: missing CVE-2026-$cve exception"
done

# OS-based images must pick up OS fixes and drop back to the unprivileged user.
grep -q 'apt-get upgrade' "$root/images/argocd/Dockerfile" || fail "argocd: missing OS upgrade layer"
[ "$(grep -E '^USER ' "$root/images/argocd/Dockerfile" | tail -1)" = "USER 999" ] || fail "argocd: must end as USER 999"

grep -q 'apk upgrade' "$root/images/grafana/Dockerfile" || fail "grafana: missing OS upgrade layer"
[ "$(grep -E '^USER ' "$root/images/grafana/Dockerfile" | tail -1)" = "USER 472" ] || fail "grafana: must end as USER 472"

[ "$failures" -eq 0 ] && echo "all tests passed"
exit "$failures"
