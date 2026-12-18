# Promotion

One image, built once, resolved to one digest, deployed to `integration` and then to `prod`.

| | |
|---|---|
| digest | ghcr.io/kateyefimova/catshop-lab-05@sha256:9262584a890e47244017dd83edf79687435e6f94d536f3f788ed41bf4d587467 |
| run that put them there | https://github.com/KateYefimova/ci-cd-basics-assignments/actions/runs/50266217884/attempts/2 |
| integration deployment | https://grizik.tech/KateYefimova/integration/ |
| prod deployment | https://grizik.tech/KateYefimova/prod/ |

The digest is decided in the `resolve` job (the `echo "image=${image}@${digest}"` line), and both
deploy jobs receive it as `needs.resolve.outputs.image`. Neither deploy job builds an image or pulls
one by tag.

