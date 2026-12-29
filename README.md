# Refuge Club Demos

This repository holds legacy demo applications for the Refuge project. The `master` branch contains fake data and is awaiting a full hosting cutover.

**Important:** Active development uses `refuge_core` and `refuge_ui` inside `neiljaywarner/refuge-demo`.

## Live Demos

| App | URL |
| --- | --- |
| Run Club | https://refuge-runclub-demo.web.app |
| Golf Club | https://refuge-golfclub-demo.web.app |

## Canonical Code

- [Run Club](https://github.com/neiljaywarner/refuge-demo/tree/main/apps/runclub)
- [Golf Club](https://github.com/neiljaywarner/refuge-demo/tree/main/apps/golfclub)

## Build & Deploy Cutover (from `refuge-demo`)

1. `cd apps/runclub && flutter build web --release`
2. `cd apps/golfclub && flutter build web --release`
3. `firebase deploy --only hosting`

New contributions should go to `neiljaywarner/refuge-demo` instead of this `master` branch.

License: MIT.
