#!/usr/bin/env bash
# Applies configuration changes (the entrypoint renders the configuration on start).
set -euo pipefail

cd "$(dirname "$0")"

docker compose restart postfix
