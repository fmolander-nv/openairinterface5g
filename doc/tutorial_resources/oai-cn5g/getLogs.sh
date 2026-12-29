#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# Collect the CN5G container logs without overwriting earlier captures.
set -euo pipefail
umask 077
cd -- "$(dirname -- "$0")"

compose_file=${1:-docker-compose.yaml}
# Both CN5G Compose files use the service name as the container name.
services=$(docker compose -f "$compose_file" config --services)
if [[ -z "$services" ]]; then
    echo "No CN5G services found in $compose_file" >&2
    exit 1
fi

work=$(mktemp -d .cn5g-logs.XXXXXXXX)
trap 'rm -rf -- "$work"' EXIT
mkdir "$work/logs"
status=0
while IFS= read -r service; do
    if ! docker logs "$service" > "$work/logs/$service.log" 2>&1; then
        echo "Could not collect $service logs. See the archived error." >&2
        status=1
    fi
done <<< "$services"

archive="l2plusLogs-$(date +%F-%H%M%S)-${work##*.}.tgz"
tar -czf "$work/archive.tgz" -C "$work" logs
ln "$work/archive.tgz" "$archive"
printf '%s/%s\n' "$PWD" "$archive"
exit "$status"
