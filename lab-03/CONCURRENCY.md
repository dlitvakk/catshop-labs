# Concurrency

```yaml
concurrency:
  group: pipeline-${{ github.ref }}
  cancel-in-progress: ${{ github.ref != 'refs/heads/main' }}
```

| | run URL |
|---|---|
| the run that was cancelled | - |
| the run that replaced it | - |

What was cancelled: -

Why that one was safe: -