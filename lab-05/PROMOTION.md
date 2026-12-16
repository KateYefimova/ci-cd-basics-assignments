# Promotion

One image, built once, resolved to one digest, deployed to `integration` and then to `prod`.

| | |
|---|---|
| digest | ghcr.io/kateyefimova/catshop-lab-05@sha256:739bd4f4a03a30f0321fbcedd40def0deb65805415780227be5cf68ef3e19ca6 |
| run that put them there | https://github.com/KateYefimova/ci-cd-basics-assignments/actions/runs/49767638961 |
| integration deployment | https://grizik.tech/KateYefimova/integration/ |
| prod deployment | https://grizik.tech/KateYefimova/prod/ |

The digest is decided in the `resolve` job (the `echo "image=${image}@${digest}"` line), and both
deploy jobs receive it as `needs.resolve.outputs.image`. Neither deploy job builds an image or pulls
one by tag.

