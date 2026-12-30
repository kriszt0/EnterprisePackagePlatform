from datetime import datetime, timezone


def get_app_info() -> dict[str, str]:
    return {
        "name": "EnterprisePackagePlatform",
        "environment": "development",
        "timestamp": datetime.now(timezone.utc).isoformat(),
    }


def calculate_sum(a: float, b: float) -> float:
    return a + b
