# Official Grafana (AGPLv3, used unmodified as an internal tool) image, pinned by digest
# and republished as ghcr.io/easive/grafana. Bump tag and digest together.
FROM docker.io/grafana/grafana:13.4.0@sha256:0dcf4655bb133fe9f477dadc16c89b28d3da234b4598221ea693c391ac0d68b2

# Pick up security fixes published after the upstream image was built (the official image
# runs as UID 472, restored below).
USER root
# hadolint ignore=DL3017
RUN apk upgrade --no-cache
USER 472

LABEL org.opencontainers.image.source="https://github.com/Easive/omnidata-images" \
      org.opencontainers.image.title="grafana" \
      org.opencontainers.image.description="Grafana OSS, rebuilt from the official image" \
      org.opencontainers.image.vendor="Easive" \
      org.opencontainers.image.licenses="AGPL-3.0-only"
