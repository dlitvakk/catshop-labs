# Cache measurements

Two runs of the same `pipeline` workflow on the same branch (`lab-03`). All caches were deleted before the cold run, and nothing relevant to a cache key changed between the two runs (`requirements*.txt`, the Dockerfile and `qa/compose.qa.yaml` are the same).

| | run URL | duration |
|---|---|---|
| cold (no cache existed) | https://github.com/dlitvakk/catshop-labs/actions/runs/46728057280 | 1m 50s |
| warm (caches restored)  | https://github.com/dlitvakk/catshop-labs/actions/runs/46728711289 | 1m 24s |

Saving: 26s (110s → 84s), about 24%.

Per job (the `publish` call and the QA stage, which are the critical path):

| | `publish / test` | `publish / build` | `qa / qa` |
|---|---|---|---|
| cold | 23s | 33s | 42s |
| warm | 9s | 16s | 47s |

Which cache did the work:
- the pip cache cut `publish / test` by 14s (cache hit on the primary key);
- the layer cache cut `publish / build` by 17s: the `Build` step is 3s with 47% of its steps cached and `pip install` marked CACHED;
- the database image cache in the QA job did not help: `qa / qa` took 5s longer on the warm run (42s to 47s). A cache has to beat `docker pull` on a warm runner, and a ~70 MB postgres layer never will, so I deleted it. QA now pulls postgres through `docker compose up`.
