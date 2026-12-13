# Official Strimzi Kafka (operand) image, pinned by digest and republished as ghcr.io/easive/strimzi-kafka.
# Bump tag and digest together.
FROM quay.io/strimzi/kafka:1.3.1-kafka-4.3.2@sha256:bc23e15a057a5e26e19b10eaa5be4d727b2483a1fe63f9645dcbeca4116d1013

# Pick up security fixes published after the upstream image was built.
USER root
# hadolint ignore=DL3041
RUN microdnf upgrade -y --setopt=install_weak_deps=0 && microdnf clean all
USER 1001

LABEL org.opencontainers.image.source="https://github.com/Easive/omnidata-images" \
      org.opencontainers.image.title="strimzi-kafka" \
      org.opencontainers.image.description="Strimzi Kafka (operand), rebuilt from the official image" \
      org.opencontainers.image.vendor="Easive"
