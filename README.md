# refuge-club-demos

Two tiny **demo** web apps for [Refuge](https://salesdemo.refugesite.com), each showing one club feature. **Demo, fake data**: all clubs and names are made up, and nothing is saved or sent (state lives only on the screen).

| App | Feature | Live |
| --- | --- | --- |
| [`runclub/`](runclub/) | Weekly group-run schedule with pace groups and RSVP | <https://refuge-runclub-demo.web.app> |
| [`golfclub/`](golfclub/) | Tee-time sign-up sheet (four players per time) | <https://refuge-golfclub-demo.web.app> |

## Run / build

```bash
cd runclub   # or golfclub
flutter run -d chrome
flutter build web --release
```

## Deploy (Firebase Hosting)

```bash
(cd runclub && flutter build web --release) && (cd golfclub && flutter build web --release)
firebase deploy --only hosting
```

License: MIT.
