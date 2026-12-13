#!/usr/bin/env bash
# Tests for scripts/check-registry.sh. Run: tests/check_registry_test.sh
set -u
here=$(cd "$(dirname "$0")" && pwd)
script="$here/../scripts/check-registry.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
failures=0
digest="sha256:$(printf 'a%.0s' {1..64})"

# expect <name> <want-exit> <args...>
expect() {
  local name=$1 want=$2; shift 2
  "$script" "$@" >/dev/null 2>&1
  local got=$?
  if [ "$got" -ne "$want" ]; then
    echo "FAIL: $name (exit $got, want $want)"
    failures=$((failures + 1))
  fi
}

write() { printf '%s\n' "$2" > "$tmp/$1"; }

# consumer mode: only ghcr.io/easive images are accepted
write ok.yaml 'image: ghcr.io/easive/valkey:8.0.1'
write ok-quoted.yaml 'image: "ghcr.io/easive/valkey:8.0.1"'
write ok-template.yaml 'image: "{{ .Values.image.repository }}:{{ .Values.image.tag }}"'
write bitnami.yaml 'image: docker.io/bitnami/valkey:8.0.1'
write hub.yaml 'image: valkey/valkey:8.0.1'
write repo.yaml '  repository: quay.io/strimzi/operator'
write repo-ok.yaml '  repository: ghcr.io/easive/strimzi-operator'
write comment.yaml '# image: docker.io/bitnami/valkey:8.0.1'
expect "accepts ghcr.io/easive image" 0 "$tmp/ok.yaml"
expect "accepts quoted image" 0 "$tmp/ok-quoted.yaml"
expect "ignores templated image" 0 "$tmp/ok-template.yaml"
expect "rejects bitnami image" 1 "$tmp/bitnami.yaml"
expect "rejects docker hub image" 1 "$tmp/hub.yaml"
expect "rejects third-party repository value" 1 "$tmp/repo.yaml"
expect "accepts easive repository value" 0 "$tmp/repo-ok.yaml"
expect "ignores commented lines" 0 "$tmp/comment.yaml"

# builder mode: FROM must be pinned by digest and never from a vendor repackager
write good.Dockerfile "FROM docker.io/valkey/valkey:8.0.1@$digest AS base"
write unpinned.Dockerfile 'FROM docker.io/valkey/valkey:8.0.1'
write vendor.Dockerfile "FROM docker.io/bitnami/valkey:8.0.1@$digest"
write stages.Dockerfile "FROM docker.io/library/golang:1.25@$digest AS build
FROM scratch
FROM build"
expect "builder accepts pinned official base" 0 --builder "$tmp/good.Dockerfile"
expect "builder rejects unpinned base" 1 --builder "$tmp/unpinned.Dockerfile"
expect "builder rejects bitnami base" 1 --builder "$tmp/vendor.Dockerfile"
expect "builder accepts scratch and stage references" 0 --builder "$tmp/stages.Dockerfile"

write bare.Dockerfile 'FROM golang'
expect "builder rejects bare unpinned image name" 1 --builder "$tmp/bare.Dockerfile"

# usage and directory scanning
expect "fails without paths" 2
mkdir "$tmp/dir"; cp "$tmp/bitnami.yaml" "$tmp/dir/"
expect "scans directories recursively" 1 "$tmp/dir"

[ "$failures" -eq 0 ] && echo "all tests passed"
exit "$failures"
