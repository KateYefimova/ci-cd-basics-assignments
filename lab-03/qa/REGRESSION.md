# Regression

**Incident (lab 1):** the app was up in compose, but `curl http://localhost:8080/health` printed
`curl: (52) Empty reply from server` and `docker compose ps` showed an empty `PORTS` column for the
gateway: the container was running and the port was not really published.

**The case that exists because of it:** `lab-03/qa/test_catshop.py::test_health_reply_is_not_empty_over_the_published_port`.
It calls `/health` on the published port and fails if the status is not 200 or the body is empty.

Other cases of mine: `test_stack_really_uses_postgres`, `test_price_failure_names_the_partner_and_success_has_a_currency`,
`test_health_is_read_only`, and `test_unknown_sku_is_404`, which is marked `xfail(strict=True)` on purpose:
it documents a known gap and turns red the day the gap is fixed.

The suite runs over a matrix of two rows (`no-partner` and `partner`, which sets `QA_PROFILE=partner`),
and each row uploads its JUnit report as the artifact `qa-report-<row>`.
