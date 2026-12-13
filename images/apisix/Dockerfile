# Official Apache APISIX image, pinned by digest and republished as ghcr.io/easive/apisix.
# Bump tag and digest together.
FROM docker.io/apache/apisix:3.21.0-debian@sha256:1741a8e1186e5c39ea10e6b4fb3e682534d1705efb8328195de5b41ad0657380

# Pick up security fixes published after the upstream image was built.
USER root
# hadolint ignore=DL3005,DL3009
RUN apt-get update && apt-get upgrade -y --no-install-recommends && rm -rf /var/lib/apt/lists/*
USER apisix

LABEL org.opencontainers.image.source="https://github.com/Easive/omnidata-images" \
      org.opencontainers.image.title="apisix" \
      org.opencontainers.image.description="Apache APISIX, rebuilt from the official image" \
      org.opencontainers.image.vendor="Easive"
