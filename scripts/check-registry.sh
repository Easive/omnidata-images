#!/usr/bin/env bash
# Fails when manifests or Dockerfiles use images outside our registry policy.
#
#   check-registry.sh PATH...            consumer mode: every image must come
#                                        from ghcr.io/easive/ (charts, manifests)
#   check-registry.sh --builder PATH...  builder mode: Dockerfile FROM lines must
#                                        be pinned by digest and never come from
#                                        a vendor repackager such as Bitnami
set -u

registry="ghcr.io/easive/"
mode=consumer
if [ "${1:-}" = "--builder" ]; then mode=builder; shift; fi
[ "$#" -gt 0 ] || { echo "usage: $0 [--builder] PATH..." >&2; exit 2; }

violations=0
report() { echo "$1:$2: $3" >&2; violations=$((violations + 1)); }

# Strips quotes and the "image:"/"repository:" key, leaving the reference.
reference() { sed -E 's/^[^:]+:[[:space:]]*//; s/[[:space:]]*#.*$//; s/^["'\'']//; s/["'\'']$//' <<<"$1"; }

check_consumer_file() {
  local file=$1 n=0 line ref
  while IFS= read -r line; do
    n=$((n + 1))
    [[ "$line" =~ ^[[:space:]]*-?[[:space:]]*(image|repository):[[:space:]]*[^[:space:]#] ]] || continue
    ref=$(reference "$line")
    [[ "$ref" == *"{{"* || "$ref" != */* ]] && continue
    [[ "$ref" == "$registry"* ]] || report "$file" "$n" "image '$ref' is not from $registry"
  done < "$file"
}

check_builder_file() {
  local file=$1 n=0 line ref known stages=" "
  while IFS= read -r line; do
    n=$((n + 1))
    [[ "$line" =~ ^[[:space:]]*[Ff][Rr][Oo][Mm][[:space:]] ]] || continue
    ref=$(awk '{ for (i = 2; i <= NF; i++) if ($i !~ /^--/) { print $i; exit } }' <<<"$line")
    known=0; [[ "$ref" == "scratch" || "$stages" == *" $ref "* ]] && known=1
    [[ "$line" =~ [[:space:]][Aa][Ss][[:space:]]+([^[:space:]]+) ]] && stages+="${BASH_REMATCH[1]} "
    [ "$known" -eq 1 ] && continue
    [[ "${ref,,}" == *bitnami* ]] && report "$file" "$n" "vendor repackaged image '$ref' is not allowed"
    [[ "$ref" == *@sha256:* ]] || report "$file" "$n" "base image '$ref' must be pinned by digest"
  done < "$file"
}

scan() {
  local path=$1 file
  if [ "$mode" = builder ]; then
    while IFS= read -r file; do check_builder_file "$file"; done \
      < <(find "$path" -type f \( -name 'Dockerfile*' -o -name '*.Dockerfile' \))
  else
    while IFS= read -r file; do check_consumer_file "$file"; done \
      < <(find "$path" -type f \( -name '*.yaml' -o -name '*.yml' -o -name '*.tpl' -o -name 'Dockerfile*' \))
  fi
}

for path in "$@"; do scan "$path"; done
[ "$violations" -eq 0 ]
