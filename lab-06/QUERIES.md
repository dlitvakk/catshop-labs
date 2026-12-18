# Queries

Run in https://grizik.tech/obs/vmui/ (22:25-22:54, UTC+02:00, evening of 2026-12-18). Every query aggregates over `copy`, because each copy counts in its own memory and a bare `rate(...)` would give two answers.

## 1. Error rate by environment

```promql
sum by (env) (rate(app_errors_total{student="dlitvakk"}[5m]))
```

Answer it returned (last point): `env="prod"` 0.01 errors/s, `env="integration"` 0.003333 errors/s. That is about 3 and 1 errors in the 5-minute window, from my `/cats?page=x` requests.

The first attempt returned 0 for both. The counter only appears after the first error, and the first batch arrived between two scrapes, so `rate()` had no earlier sample to compare with. I sent more errors with a pause between them and ran it again. A 404 does not move this counter (`route="unmatched"`, no error increment).

## 2. p95 latency, from the histogram

```promql
histogram_quantile(0.95,
  sum by (le, env) (rate(app_request_seconds_bucket{student="dlitvakk"}[5m])))
```

Answer it returned: `integration` max 0.04271 s (last 0.004927 s), `prod` max 0.0049083 s (last 0.0048307 s).

The floor of 0.00475 s in both environments is a bucket artefact, not a measurement: 0.95 x 0.005. Almost all requests fall in the first bucket (up to 5 ms), and `histogram_quantile` interpolates inside it, so the real p95 is anywhere between 0 and 5 ms. The `integration` spike to about 0.043 s sits in the 0.025-0.05 bucket, so its exact value inside that bucket is also unknown. It coincided with my test traffic and a redeploy, so I read it as a transient, not a degradation.

## 3. A question of my own: how much traffic does each environment get?

```promql
sum by (env) (rate(app_requests_total{student="dlitvakk"}[5m]))
```

Answer it returned: `prod` max 1.939 req/s (last 0.7778), `integration` max 1.076 req/s (last 0.7822).

The two environments answer differently because of what I did to each: I ran my `curl` loops against `integration` and `prod` separately, so the bursts differ in size and timing, and `prod` was scraped for the first time later than `integration`. Before my traffic both sat at about 0.13-0.2 req/s; that baseline is not from my `curl` (probably the container healthchecks, which I have not confirmed by `route`). Once the bursts passed, both settled at almost the same rate.

## Is anything arriving at all?

```promql
scrape_samples_scraped{student="dlitvakk"}
```

Four series (integration and prod, copy 0 and 1), each greater than zero. Last values: `integration` copy 0 = 88, copy 1 = 54; `prod` copy 0 = 88, copy 1 = 71. `up` is not used, because an empty body still parses as a healthy scrape.

Around 22:37-22:39 every series dropped to 0 while the containers were being replaced by a deploy and answered with errors or an empty body, which is exactly what `up` alone would not have shown.
