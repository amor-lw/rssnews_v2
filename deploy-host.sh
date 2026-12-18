#!/usr/bin/env bash
set -euo pipefail
repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
host_repo="${LIGHTSAIL_HOST_REPO:-$repo_dir/../aws-10-lightsail-vnstat-var-log}"
exec bash "$host_repo/scripts/deploy.sh" --tags rss "$@"
