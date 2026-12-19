# Official Argo CD image, pinned by digest and republished as ghcr.io/easive/argocd.
# Bump tag and digest together.
FROM quay.io/argoproj/argocd:v3.6.6@sha256:f9e5538c04b2939ba54b4b880af4eeefd5cd8a87b4c64c8eb7bafb2e7fa057dc

# Pick up OS security fixes published after the upstream image was built (the official
# image runs as UID 999, restored below).
USER root
# hadolint ignore=DL3005,DL3009,DL3002
RUN apt-get update && apt-get upgrade -y --no-install-recommends && rm -rf /var/lib/apt/lists/*
USER 999

LABEL org.opencontainers.image.source="https://github.com/Easive/omnidata-images" \
      org.opencontainers.image.title="argocd" \
      org.opencontainers.image.description="Argo CD, rebuilt from the official image" \
      org.opencontainers.image.vendor="Easive"
