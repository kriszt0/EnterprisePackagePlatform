# demo-api

FastAPI sample application that consumes the private `company-common` package from Azure Artifacts.

Before running the pipeline:
1. Publish `company-common==1.0.0` to the `company-python` feed.
2. Keep the version in `requirements.txt` aligned with the published package.
3. Configure the `ACR-Connection` and `production-linux` service connections.
4. Create and protect the `production` Azure DevOps Environment.

Local installation from Azure Artifacts:
- Authenticate with the feed using the Azure Artifacts instructions for pip.
- Or use the Azure Pipelines `PipAuthenticate@1` task, as configured in the pipeline.

Local container build:
```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements-dev.txt
mkdir -p wheelhouse
pip download -r requirements.txt -d wheelhouse
podman build -f Containerfile -t demo-api:local .
podman run --rm -p 8000:8000 demo-api:local
curl http://127.0.0.1:8000/health
```
