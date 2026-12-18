# Queries

Run in https://grizik.tech/obs/vmui/ . Every query aggregates over `copy`, because each copy counts in its own memory and a bare `rate(...)` would give two answers.

## 1. Error rate by environment

```promql
sum by (env) (rate(app_errors_total{student="dlitvakk"}[5m]))
```

Answer it returned: TODO (paste the result and the time)

## 2. p95 latency, from the histogram

```promql
histogram_quantile(0.95,
  sum by (le, env) (rate(app_request_seconds_bucket{student="dlitvakk"}[5m])))
```

Answer it returned: TODO

## 3. A question of my own: how much traffic does each environment get?

```promql
sum by (env) (rate(app_requests_total{student="dlitvakk"}[5m]))
```

The two environments answer differently because TODO (say why, from what you actually did to each)

## Is anything arriving at all?

```promql
scrape_samples_scraped{student="dlitvakk"}
```

Four series (integration and prod, copy 0 and 1), each greater than zero. `up` is not used, because an empty body still parses as a healthy scrape.
