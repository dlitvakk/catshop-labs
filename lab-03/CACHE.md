# Cache measurements

Two runs of the same `pipeline` workflow on the same branch (`lab-03`), with no change to `requirements*.txt` or the Dockerfile between them.

| | run URL | duration |
|---|---|---|
| cold (no cache existed) | https://github.com/dlitvakk/catshop-labs/actions/runs/46724510659 | 1m 2s |
| warm (caches restored)  | https://github.com/dlitvakk/catshop-labs/actions/runs/46725099758 | 58s |

Saving: 4s (62s → 58s), about 6%.

Which cache did the work: the layer cache. `publish / build` went from 13s (0% cached) to 9s (50% cached) and the `pip install` layer is CACHED. The pip cache hit on the primary key, but pip's downloads are only about 8 MB, so it saves little.
