# Official Valkey image, pinned by digest and republished as ghcr.io/easive/valkey.
# Bump tag and digest together.
FROM docker.io/valkey/valkey:9.2.2@sha256:1789cb9924bde095461d6d1f4543deefa5929aaff7808a86f4b8f0f275a60b91

# Pick up security fixes published after the upstream image was built.
# Upstream runs as root and drops privileges in its entrypoint, so we keep it.
# hadolint ignore=DL3002
USER root
# hadolint ignore=DL3005,DL3009
RUN apt-get update && apt-get upgrade -y --no-install-recommends && rm -rf /var/lib/apt/lists/*

LABEL org.opencontainers.image.source="https://github.com/Easive/omnidata-images" \
      org.opencontainers.image.title="valkey" \
      org.opencontainers.image.description="Valkey, rebuilt from the official image" \
      org.opencontainers.image.vendor="Easive"
