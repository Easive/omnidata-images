# Official OpenBao image, pinned by digest and republished as ghcr.io/easive/openbao.
# Bump tag and digest together.
FROM docker.io/openbao/openbao:2.7.3@sha256:ba4b133eb9586630024e71a617e66f37f29cc3534cdd46a6233e098ceded8dc9

# Pick up security fixes published after the upstream image was built.
USER root
# hadolint ignore=DL3017
RUN apk upgrade --no-cache
USER openbao

LABEL org.opencontainers.image.source="https://github.com/Easive/omnidata-images" \
      org.opencontainers.image.title="openbao" \
      org.opencontainers.image.description="OpenBao, rebuilt from the official image" \
      org.opencontainers.image.vendor="Easive"
