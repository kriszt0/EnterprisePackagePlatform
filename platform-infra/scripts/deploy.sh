#!/usr/bin/env bash
set -Eeuo pipefail

IMAGE_REPO="${IMAGE_REPO:-epplatformacr.azurecr.io/demo-api}"
IMAGE_TAG="${1:?Usage: deploy.sh <image-tag>}"

STATE_DIR="${HOME}/.local/state/demo-api"
QUADLET_DIR="${HOME}/.config/containers/systemd"
QUADLET_FILE="${QUADLET_DIR}/demo-api.container"
VERSION_FILE="${STATE_DIR}/current-tag"

mkdir -p "$STATE_DIR" "$QUADLET_DIR"

PREVIOUS_TAG=""
if [[ -f "$VERSION_FILE" ]]; then
    PREVIOUS_TAG="$(cat "$VERSION_FILE")"
fi

write_quadlet() {
    local tag="$1"
    cat > "$QUADLET_FILE" <<EOF
[Unit]
Description=Enterprise Demo API
After=network-online.target
Wants=network-online.target

[Container]
Image=${IMAGE_REPO}:${tag}
ContainerName=demo-api
PublishPort=127.0.0.1:8000:8000
NoNewPrivileges=true
DropCapability=ALL
ReadOnly=true
Tmpfs=/tmp:rw,noexec,nosuid,size=64m
PidsLimit=100
Memory=512m
LogDriver=journald

[Service]
Restart=always
RestartSec=5

[Install]
WantedBy=default.target
EOF
}

health_check() {
    local attempt
    for attempt in $(seq 1 30); do
        if curl --fail --silent --show-error \
            http://127.0.0.1:8000/health >/dev/null; then
            return 0
        fi
        sleep 2
    done
    return 1
}

rollback() {
    echo "Deployment failed; attempting rollback." >&2

    if [[ -z "$PREVIOUS_TAG" ]]; then
        echo "No previous successful version is recorded." >&2
        return 2
    fi

    podman pull "${IMAGE_REPO}:${PREVIOUS_TAG}"
    write_quadlet "$PREVIOUS_TAG"
    systemctl --user daemon-reload
    systemctl --user restart demo-api.service

    if health_check; then
        echo "Rollback successful: ${PREVIOUS_TAG}" >&2
        return 1
    fi

    echo "Rollback health check failed." >&2
    return 2
}

echo "Pulling ${IMAGE_REPO}:${IMAGE_TAG}"
podman pull "${IMAGE_REPO}:${IMAGE_TAG}"

write_quadlet "$IMAGE_TAG"
systemctl --user daemon-reload
systemctl --user restart demo-api.service

if ! health_check; then
    rollback
    exit $?
fi

printf '%s\n' "$IMAGE_TAG" > "${VERSION_FILE}.tmp"
mv "${VERSION_FILE}.tmp" "$VERSION_FILE"

echo "Deployment successful: ${IMAGE_TAG}"
