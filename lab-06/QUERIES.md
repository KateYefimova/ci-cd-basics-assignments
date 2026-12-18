# Queries

All three run in https://grizik.tech/obs/vmui/ against my own data, `student="KateYefimova"`.
Every one aggregates over `copy`: without `sum by`, each environment would show two answers
(one per copy) and neither would be its request rate.

Window: <paste: the time range I queried, e.g. last 15 minutes>. Traffic: <paste: what I sent,
e.g. 200 requests to each environment, plus 5 x `/cats?page=oops` to integration>.

## 1. Error rate by environment

```promql
sum by (env) (rate(app_errors_total{student="KateYefimova"}[5m]))
  /
sum by (env) (rate(app_requests_total{student="KateYefimova"}[5m]))
```

Returned: <paste: integration = ..., prod = ...>

Reading: the share of requests that ended in a 5xx. A 404 is the caller's mistake and does not
count (the error handler lets HTTP errors through untouched), so mistyped paths do not move it.

## 2. p95 latency from the histogram

```promql
histogram_quantile(0.95,
  sum by (le, env) (rate(app_request_seconds_bucket{student="KateYefimova"}[5m])))
```

Returned: <paste: integration = ... s, prod = ... s>

Reading: the slow end, not the average. `sum by (le, env)` adds the buckets of the two copies
before the quantile is taken; a quantile of one copy and a quantile of the other cannot be
averaged afterwards.

## 3. My own: how evenly does each environment spread its requests over its two copies

```promql
sum by (env, copy) (rate(app_requests_total{student="KateYefimova"}[5m]))
```

Returned: <paste: integration copy 0 = ..., copy 1 = ...; prod copy 0 = ..., copy 1 = ...>

Reading: the two environments answer differently because they get different traffic. If one
copy of an environment is far above the other, the proxy is not balancing, or one copy is the one
being scraped through a load balancer; that is the shape the per-copy targets exist to avoid.
