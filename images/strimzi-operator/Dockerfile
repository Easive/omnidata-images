# Official Strimzi operator image, pinned by digest and republished as ghcr.io/easive/strimzi-operator.
# Bump tag and digest together.
FROM quay.io/strimzi/operator:1.3.1@sha256:55460ee268f7c7108badb50421fcb215cadd2182406c288c4a939744107a7926

# Pick up security fixes published after the upstream image was built.
USER root
# hadolint ignore=DL3041
RUN microdnf upgrade -y --setopt=install_weak_deps=0 && microdnf clean all
USER 1001

LABEL org.opencontainers.image.source="https://github.com/Easive/omnidata-images" \
      org.opencontainers.image.title="strimzi-operator" \
      org.opencontainers.image.description="Strimzi operator, rebuilt from the official image" \
      org.opencontainers.image.vendor="Easive"
