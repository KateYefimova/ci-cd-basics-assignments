"""My own QA scenarios, beside the five given ones in test_smoke.py.

They run in both rows of the matrix: QA_PROFILE=partner means the partner stub is up.
"""
import os

import pytest
import requests

BASE = os.environ.get("QA_BASE_URL", "http://localhost:8080")
PARTNER = os.environ.get("QA_PROFILE", "") == "partner"


def test_health_reply_is_not_empty_over_the_published_port():
    r = requests.get(f"{BASE}/health", timeout=5)
    assert r.status_code == 200
    assert r.content, "the port answered with an empty body"
    assert r.text.strip() == "ok"


def test_stack_really_uses_postgres():
    ready = requests.get(f"{BASE}/ready", timeout=5).json()
    assert ready["ready"] is True
    assert ready["store"] == "postgres"
    assert requests.get(f"{BASE}/visits", timeout=5).json()["store"] == "postgres"


def test_price_failure_names_the_partner_and_success_has_a_currency():
    r = requests.get(f"{BASE}/price/MK-II", timeout=10)
    body = r.json()
    assert body["source"].endswith("/v1/catalog/MK-II")
    if PARTNER:
        assert r.status_code == 200
        assert body["currency"] == "UAH"
    else:
        assert r.status_code == 502
        assert body["error"]


def test_health_is_read_only():
    assert requests.post(f"{BASE}/health", timeout=5).status_code == 405


@pytest.mark.xfail(strict=True, reason="known gap: the app does not tell an unknown SKU from a partner outage (200 or 502, never 404)")
def test_unknown_sku_is_404():
    assert requests.get(f"{BASE}/price/NO-SUCH-SKU", timeout=10).status_code == 404
