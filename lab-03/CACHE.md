# Cache measurements

Caches:
- dependencies: `actions/cache` on `~/.cache/pip`, key `pip-<os>-py<version>-<hashFiles of requirements>`, `restore-keys` falls back to the same prefix without the hash
- layers: `docker/build-push-action` with `cache-from: type=gha,scope=...` and `cache-to: type=gha,mode=max,scope=...`

| | run | what | duration |
|---|---|---|---|
| cold | <посилання> | no cache entries existed | <Total duration> |
| warm | <посилання> | same code, caches restored | <Total duration> |

Saving: <різниця в секундах> (<відсоток від холодного>).

What did the work: 
