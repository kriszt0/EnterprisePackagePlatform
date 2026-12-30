from company_common import calculate_sum, get_app_info


def test_calculate_sum() -> None:
    assert calculate_sum(2, 3) == 5


def test_app_info() -> None:
    result = get_app_info()
    assert result["name"] == "EnterprisePackagePlatform"
    assert result["environment"] == "development"
    assert "timestamp" in result
