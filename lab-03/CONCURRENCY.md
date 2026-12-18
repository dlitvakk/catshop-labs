# Concurrency

```yaml
concurrency:
  group: ${{ github.workflow }}-${{ github.ref }}
  cancel-in-progress: ${{ github.ref != 'refs/heads/main' }}
```

The group is the workflow name plus the ref (not a hand-written prefix, so renaming the workflow or adding another one cannot make two pipelines share a queue), so each branch has its own queue and `lab-03` never waits for or cancels `main`. On `main`, the publishing path, `cancel-in-progress` is false and runs queue instead; on every other ref a newer push replaces the older run.

| | run URL |
|---|---|
| the run that was cancelled | https://github.com/dlitvakk/catshop-labs/actions/runs/46731501738 (commit `0f61b30`, cancelled after 26s) |
| the run that replaced it | https://github.com/dlitvakk/catshop-labs/actions/runs/46731568565 (commit `31dd1da`, "concurrency: second push" #15) |

What was cancelled: both `test` jobs had already passed (`publish / test` 10s, `compat / test` 11s). `publish / build` and `compat / build` were cancelled 3s and 4s into their run, with the annotation "Canceling since a higher priority waiting request for pipeline-refs/heads/lab-03 exists". `qa / qa` never started, and `report` and `record` were cancelled before running.

Why that one was safe:
- The run was stopped in the middle of the build, before it had pushed an image, and `record`, the only job that writes `published.txt`, needs QA, which never ran. So the cancelled run published and recorded nothing.
- Even if a build had been cancelled while pushing, images are tagged with the commit sha and a digest is immutable, so it could not overwrite anything the replacement run publishes. At worst a few untagged layers would be left in the registry.
- The cancelled run was for a commit that a newer push to the same branch had already superseded, so nobody needed its result.
- It is the branch that is cancelled; on `main` the publishing runs are never cancelled.
