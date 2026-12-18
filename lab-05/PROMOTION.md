# Promotion

One image, built once, deployed to `integration` and then to `prod` by digest.

| | |
|---|---|
| digest | `ghcr.io/dlitvakk/catshop-labs/catshop-lab-05@sha256:07dc284afedfdb261692eb5c35ac8a93d54f60282a9e2652589b3b7e077cb801` |
| commit | `0f9bc30d124e9256016d6a87778850f3a983373d` (main) |
| integration deployment | https://github.com/dlitvakk/catshop-labs/deployments/integration (deployment 8671220328, 2026-12-18 18:21:45Z) → https://grizik.tech/dlitvakk/integration/ |
| prod deployment | https://github.com/dlitvakk/catshop-labs/deployments/prod (deployment 8671241544, 2026-12-18 18:22:40Z) → https://grizik.tech/dlitvakk/prod/ |
| the run that put them there | https://github.com/dlitvakk/catshop-labs/actions/runs/50358720122 (run #7, attempt 2) |

`/version` on both environments returns the same digest, and `/ready` returns two different configuration hashes:

| | `config` |
|---|---|
| integration | `805479335465e647` |
| prod | `9d5b2db87df5b43f` |
