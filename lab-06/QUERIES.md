# Queries

All three run in https://grizik.tech/obs/vmui/ against my own data, `student="KateYefimova"`.
Every one aggregates over `copy`: without `sum by`, each environment would show two answers
(one per copy) and neither would be its request rate.

Window: last 30 minutes, 2026-12-18 about 11:05 to 11:45 (UTC+02:00), graphs read in vmui.
Traffic: after the deploy, 200 x `GET /cats` to each environment, 5 x `GET /cats?page=oops` to
integration (the deliberate 500), and a handful of single probes (`/nope`, `/metrics/0`).
The numbers below are read off the graphs, so they are approximate.

## 1. Error rate by environment

```promql
sum by (env) (rate(app_errors_total{student="KateYefimova"}[5m]))
  /
sum by (env) (rate(app_requests_total{student="KateYefimova"}[5m]))
```

Returned: one line only, `env="integration"`: near 0 (about 0.01 to 0.02) while the 200 normal
requests were in the window, then 1.0 at the last points, when the five deliberate 500s were the
only requests left in the 5 minute window. **No line for prod at all**: prod never had an error,
so its `app_errors_total` series was never created and the division has nothing to divide.
That is "absent", not "zero".

Reading: the share of requests that ended in a 5xx. A 404 is the caller's mistake and does not
count (the error handler lets HTTP errors through untouched), so mistyped paths do not move it.

## 2. p95 latency from the histogram

```promql
histogram_quantile(0.95,
  sum by (le, env) (rate(app_request_seconds_bucket{student="KateYefimova"}[5m])))
```

Returned: integration about 0.0024 s at the last point (0.002 to 0.0025 for most of the window,
a bump to 0.012 to 0.013 s around 11:34 to 11:36 and 0.024 s on the very first requests);
prod a flat line at about 0.00095 s.

Reading: the slow end, not the average. `sum by (le, env)` adds the buckets of the two copies
before the quantile is taken; a quantile of one copy and a quantile of the other cannot be
averaged afterwards.

## 3. My own: how evenly does each environment spread its requests over its two copies

```promql
sum by (env, copy) (increase(app_requests_total{student="KateYefimova"}[30m]))
```

Returned (30 minute window):

| env | copy 0 | copy 1 | total |
|---|---|---|---|
| integration | 125 | 109 | 234 |
| prod | 102 | 101 | 203 |

Reading: both proxies balance, prod almost exactly (102 / 101), integration a little less so
(125 / 109, 53% against 47%). The two environments answer differently because they were given
different traffic: prod got my 200 `/cats` plus the 3 probes of its own deploy job, integration got
the same 200, the 5 deliberate 500s, my hand probes, and the QA job's requests (that job sends about
thirty `/whoami` alone), which is why it is the busier one. The uneven split inside integration is
small; with `max_fails=1 fail_timeout=2s` a copy that answers badly for a moment is skipped, which
shifts a few requests to the other one. I did not investigate it further.
`/metrics` scrapes are not in these numbers: the application does not count its own scrapes.
