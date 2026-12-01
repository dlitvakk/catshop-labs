# Cache measurements

Two runs of the same `pipeline` workflow on the same branch (`lab-03`), with no change to `requirements*.txt` or the Dockerfile between them.

| | run URL | duration |
|---|---|---|
| cold (no cache existed) | https://github.com/dlitvakk/catshop-labs/actions/runs/46720403134 | 1m 7s |
| warm (caches restored)  | https://github.com/dlitvakk/catshop-labs/actions/runs/46722283638 | 56s |

Saving: 11s (67s → 56s), about 16%

Both caches helped. The layer cache helped more: publish / build went from 13s (0% cached) to 4s (47% cached), with pip install marked CACHED. 
The pip cache cut publish / test from 16s to 9s (install 7s → 4s, and no cache save). The whole run went from 1m 7s to 56s, which is less than the two job savings add up to, because runner startup and queueing time varies