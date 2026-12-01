# Cache measurements

Two runs of the same `pipeline` workflow on the same branch (`lab-03`), with no change to `requirements*.txt` or the Dockerfile between them.

| | run URL | duration |
|---|---|---|
| cold (no cache existed) | https://github.com/dlitvakk/catshop-labs/actions/runs/46724510659 | 1m 2s |
| warm (caches restored)  | - | - |

Saving: -

Which cache did the work: - 
