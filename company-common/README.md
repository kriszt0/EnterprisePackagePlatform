# company-common

Internal Python utility package published to the Azure Artifacts feed `company-python`.

## Local development

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -U pip build pytest ruff
pip install -e .
ruff check src tests
pytest -v
python -m build
```

Increment the version in both `pyproject.toml` and `src/company_common/__init__.py` before publishing.
