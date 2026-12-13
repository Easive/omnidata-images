# Official CloudNativePG PostgreSQL operand image, pinned by digest and republished
# as ghcr.io/easive/postgresql. Bump tag and digest together.
FROM ghcr.io/cloudnative-pg/postgresql:18.6@sha256:899d3ed526b659d77935dde0e6bf2d69dbbf17d3d8c6486ca8cfd04bd3c18533

# Pick up security fixes published after the upstream image was built.
USER root
# hadolint ignore=DL3005,DL3008,DL3009
RUN apt-get update && apt-get upgrade -y --no-install-recommends && rm -rf /var/lib/apt/lists/*
USER 26

LABEL org.opencontainers.image.source="https://github.com/Easive/omnidata-images" \
      org.opencontainers.image.title="postgresql" \
      org.opencontainers.image.description="PostgreSQL (CloudNativePG operand), rebuilt from the official image" \
      org.opencontainers.image.vendor="Easive"
