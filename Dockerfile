# syntax=docker/dockerfile:1

# Debian trixie packages: Postfix 3.10, OpenSSL 3.5.
FROM debian:trixie-slim AS postfix

ARG TRIXIE_PACKAGES_VERSION

RUN apt-get update && apt-get install -y --no-install-recommends postfix ca-certificates \
    && rm -rf /var/lib/apt/lists/*

COPY postfix/entrypoint.sh /usr/local/bin/entrypoint.sh

STOPSIGNAL SIGTERM

CMD ["/usr/local/bin/entrypoint.sh"]
