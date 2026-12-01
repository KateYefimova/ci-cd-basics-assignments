# Cache measurements

Caches:
- dependencies: `actions/cache` on `~/.cache/pip`, key `pip-<os>-py<version>-<hashFiles of requirements>`, `restore-keys` falls back to the same prefix without the hash
- layers: `docker/build-push-action` with `cache-from: type=gha,scope=...` and `cache-to: type=gha,mode=max,scope=...`

| | run | what | duration |
|---|---|---|---|
| cold | https://github.com/KateYefimova/ci-cd-basics-assignments/actions/runs/46608711287 | no cache entries existed  | 2m 13s |
| warm | https://github.com/KateYefimova/ci-cd-basics-assignments/actions/runs/46610025186 | same code, caches restored  | 1m 40s |

Saving: 33 s (25% of the cold run, 133 s -> 100 s).

Per step (job python-311): `setup-deps` 9 s -> 6 s, `Build and push` 27 s -> 5 s. The job itself went from about 1m to 35 s. The QA jobs are identical in both runs and are not cached, so they dilute the total saving.

What did the work: the layer cache did most of it (`Build and push` 27 s -> 5 s, Docker build summary shows 50% cached, 4 s build); the pip cache (`Cache hit occurred on the primary key pip-Linux-py3.11-d933acee..., not saving cache`) saved only about 3 s because the dependencies are small (7 MB).