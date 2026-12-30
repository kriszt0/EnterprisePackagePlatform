# EnterprisePackagePlatform – Azure Artifacts + Podman + CI/CD

Podman-first reference project for Linux self-hosted Azure Pipelines agents.
The project contains:
- `company-common`: private Python package published to Azure Artifacts.
- `demo-api`: FastAPI application consuming that package from Azure Artifacts.
- `platform-infra`: production deployment script and Podman Quadlet template.

## Architecture

1. PR validation runs tests and quality checks.
2. Main-branch build publishes `company-common` to Azure Artifacts.
3. `demo-api` authenticates to the feed, downloads wheels, tests the app, builds an OCI image with Podman.
4. Trivy scans the filesystem and image; Syft generates an SBOM.
5. The pipeline pushes the image to Azure Container Registry (ACR).
6. A production deployment stage (protected by an Azure DevOps Environment approval) uses SSH to deploy with Podman Quadlet.
7. The deployment script performs a health check and attempts rollback to the previous image tag.

## Prerequisites

- Azure DevOps project: `EnterprisePackagePlatform`
- Azure Artifacts feed: `company-python` (project-scoped)
- Azure Container Registry (ACR), e.g. `epplatformacr`
- Linux self-hosted agent pool: `Linux-Podman-Agents`
- Production Linux host with rootless Podman and systemd user services
- Azure DevOps service connections:
  - `ACR-Connection`: Azure Resource Manager connection with ACR push permissions
  - `production-linux`: SSH endpoint for the `deploy` user
- Pipeline identity permissions:
  - `company-common` build identity: Feed Publisher (Contributor)
  - `demo-api` build identity: Feed Reader
  - Production host identity: ACR repository pull/read only

Replace example organization, registry, project, and service-connection names in YAML before running.

## Important implementation notes

- Do not use `latest` for production deployments. The pipeline uses `$(Build.BuildId)` as an immutable image tag.
- Python package versions are immutable in Azure Artifacts. Increment the version in `pyproject.toml` and `src/company_common/__init__.py` before publishing a new release.
- The demo pipeline downloads packages to `wheelhouse/` using authenticated `pip`, then builds the container offline from that wheelhouse. No feed token is copied into the image.
- Keep CI and production deployment identities separate. Protect the `production` Environment with approvals and branch-control checks.
- The provided rollback is application-level rollback. Database migrations need a separate backward-compatible migration strategy.
- Pin tool and base-image versions/digests in a real production environment and manage vulnerability exceptions with an expiry date.

## Suggested setup order

1. Create Azure DevOps project and repositories.
2. Create the private Python feed `company-python`; enable PyPI upstream if desired.
3. Configure feed permissions for the appropriate project build service identities.
4. Install and register the Linux self-hosted agent.
5. Create ACR and `ACR-Connection`.
6. Create `production` Environment and add approval/checks.
7. Configure the `production-linux` SSH service connection.
8. Prepare the production host as described in `platform-infra/README.md`.
9. Push `company-common` to `main` and verify package publication.
10. Set the exact package version in `demo-api/requirements.txt`, then push `demo-api`.

## Security baseline

- Agent runs as a dedicated unprivileged user; no general sudo.
- Production uses a dedicated rootless `deploy` account.
- ACR admin user disabled.
- Use Workload Identity Federation for Azure service connection where supported.
- Store SSH private key in Azure DevOps secure service connection / Secure Files, never in Git.
- Production pull credentials must be read-only and stored in the deploy user's Podman auth store.
- Restrict production deployment to a protected branch and approved Environment.
