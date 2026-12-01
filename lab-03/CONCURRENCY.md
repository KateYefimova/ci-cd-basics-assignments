# Concurrency

`ci-lab-03.yml` has `concurrency: group: ci-lab-03-${{ github.ref }}` and
`cancel-in-progress: ${{ github.event_name == 'pull_request' }}`.

- The group is keyed on the ref, not on a constant, so a push to one branch never cancels a run on another.
- It is not a bare `true`: runs on `push` publish an image to GHCR and write `published.txt`, so they queue and are never cancelled half way.
- Only `pull_request` runs are cancelled. They build and test but never push an image and never record a digest.

| | run | what happened |
|---|---|---|
| cancelled | <RUN URL OF THE CANCELLED RUN> | <fill in: which commit it was running> |
| replaced it | <RUN URL OF THE NEWER RUN> | <fill in: which commit> |

Why that one was safe to cancel: <fill in after the real cancellation>



