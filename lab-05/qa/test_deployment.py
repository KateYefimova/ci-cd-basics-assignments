import os
import re

import requests

BASE = os.environ["QA_BASE_URL"].rstrip("/")
EXPECT_ENV = os.environ.get("QA_EXPECT_ENV", "")
EXPECT_DIGEST = os.environ.get("QA_EXPECT_DIGEST", "")


def get(path, **kw):
    return requests.get(f"{BASE}{path}", timeout=10, **kw)


def test_health_answers_ok():
    r = get("/health")
    assert r.status_code == 200
    assert r.text.strip() == "ok"


def test_ready_is_this_environment_on_postgres():
    body = get("/ready").json()
    assert body["ready"] is True
    assert body["store"] == "postgres"
    assert re.fullmatch(r"[0-9a-f]{16}", body["config"])
    assert body["secret"] != "unset", "APP_SECRET did not arrive"
    assert body["database"] != "unset", "DATABASE_URL did not arrive"
    if EXPECT_ENV:
        assert body["env"] == EXPECT_ENV


def test_two_copies_answer():
    names = {get("/whoami").json()["instance"] for _ in range(30)}
    assert len(names) == 2, f"expected two application copies, saw {sorted(names)}"


def test_running_bytes_are_the_promoted_digest():
    body = get("/version").json()
    assert re.fullmatch(r"sha256:[0-9a-f]{64}", body["digest"])
    if EXPECT_DIGEST:
        assert body["digest"] == EXPECT_DIGEST


def test_visits_counts_up_in_the_shared_database():
    first = get("/visits").json()["visits"]
    second = get("/visits").json()["visits"]
    assert second > first


def test_shop_is_paged_by_the_environments_own_setting():
    ready = get("/ready").json()
    shop = get("/cats").json()
    assert shop["per_page"] == ready["cats_per_page"]
    assert shop["greeting"] == ready["greeting"]
    assert len(shop["cats"]) == min(shop["per_page"], shop["total"])


def test_unknown_route_is_404():
    assert get("/nope").status_code == 404


def test_metrics_are_refused_to_the_internet():
    assert get("/metrics/0").status_code in (403, 404)
    assert get("/metrics").status_code in (403, 404)
