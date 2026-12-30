# platform-infra

Production host preparation and deployment scripts.

## Production host prerequisites

Ubuntu Server with:
- Podman (rootless)
- systemd with cgroup v2
- `curl`
- a dedicated `deploy` user
- lingering enabled for the deploy user
- read-only ACR credentials stored in the deploy user's Podman auth store

Example:
```bash
sudo apt update
sudo apt install -y podman curl uidmap slirp4netns fuse-overlayfs
sudo useradd --create-home --shell /bin/bash deploy
sudo loginctl enable-linger deploy
```

As `deploy`, authenticate to ACR using a dedicated read-only token. Do not put credentials in the Quadlet file or Git.

Install `scripts/deploy.sh` at `/opt/demo-api-deploy/deploy.sh` and make it executable. The SSH service connection must log in as `deploy`.

## Deployment behavior

`deploy.sh <image-tag>`:
- pulls the immutable image tag from ACR
- writes a rootless Quadlet container unit
- reloads user systemd and restarts the service
- checks `/health`
- on failure, restores the previously recorded tag and checks health again

The service listens on `127.0.0.1:8000`. Put a reverse proxy (for example Caddy or Nginx) in front if external access is needed.
