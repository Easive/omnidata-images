# Official Apache Kafka image, pinned by digest and republished as ghcr.io/easive/kafka.
# Bump tag and digest together.
FROM docker.io/apache/kafka:4.4.0@sha256:833b867a9585a141da455dc2b57431c65cbccb27f11c91f694444cca9f777e0f

# Pick up security fixes published after the upstream image was built.
USER root
# hadolint ignore=DL3017
RUN apk upgrade --no-cache
USER appuser

LABEL org.opencontainers.image.source="https://github.com/Easive/omnidata-images" \
      org.opencontainers.image.title="kafka" \
      org.opencontainers.image.description="Apache Kafka, rebuilt from the official image" \
      org.opencontainers.image.vendor="Easive"
