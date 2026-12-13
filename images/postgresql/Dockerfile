# Official CloudNativePG PostgreSQL operand image, pinned by digest and republished
# as ghcr.io/easive/postgresql. Bump tag and digest together.
FROM ghcr.io/cloudnative-pg/postgresql:18.7-standard-trixie@sha256:1c9eaa2c2ac01df8deb789cd992f50d5814fa5b47e97e9ee83849638bd62c93f

# Pick up security fixes published after the upstream image was built.
USER root
# hadolint ignore=DL3005,DL3008,DL3009
# The Debian snakeoil key is a self-signed placeholder; CloudNativePG provisions its own TLS certificates.
RUN apt-get update && apt-get upgrade -y --no-install-recommends \
    && rm -rf /var/lib/apt/lists/* /etc/ssl/private/ssl-cert-snakeoil.key /etc/ssl/certs/ssl-cert-snakeoil.pem
USER 26

LABEL org.opencontainers.image.source="https://github.com/Easive/omnidata-images" \
      org.opencontainers.image.title="postgresql" \
      org.opencontainers.image.description="PostgreSQL (CloudNativePG operand), rebuilt from the official image" \
      org.opencontainers.image.vendor="Easive"
