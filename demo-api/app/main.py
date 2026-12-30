from fastapi import FastAPI
from company_common import calculate_sum, get_app_info

app = FastAPI(title="Enterprise Demo API", version="1.0.0")


@app.get("/")
def root() -> dict:
    return {
        "message": "Enterprise API running",
        "package": get_app_info(),
    }


@app.get("/health")
def health() -> dict[str, str]:
    return {"status": "healthy"}


@app.get("/sum")
def sum_values(a: float, b: float) -> dict[str, float]:
    return {"result": calculate_sum(a, b)}
