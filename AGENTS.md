# Refuge Club Demos — Agent Guidelines

1. **Public Demo Honesty:** Both `runclub` and `golfclub` are public fictional demos. Never commit secrets, PII, real member names, customer counts, testimonials, or pricing claims. Keep `DemoBanner` and `RefugeBridgeFooter` honest about what works in this demo versus what is **Soon**.
2. **No Agent Deploys:** Never run `firebase deploy` from an agent; list the deploy command in the PR description for Neil to run when ready.
3. **Concise Modern Dart (Dart 3.10+):**
   - Both apps enforce `prefer_expression_function_bodies: true`, `prefer_const_constructors: true`, `prefer_final_locals: true`, `avoid_print: true`, and strict analyzer modes in `analysis_options.yaml`.
   - Use expression bodies (`=>`) for single-expression `build()` methods, getters, and helpers.
   - Use Dart 3.10+ dot shorthands (such as `.start`, `.all(16)`, `.circular(12)`, `.bold`, `.zero`) wherever the static context type allows.
   - When adding persistent form controllers or ephemeral state during `refuge_core` migration, prefer `HookWidget` (`useState`, `useTextEditingController`) over verbose `StatefulWidget` boilerplate; keep zero-state presentation widgets as concise `StatelessWidget` with `=>`.
4. **Verification:** Format (`dart format --language-version=3.11 --output=none --set-exit-if-changed .`), analyze (`dart analyze --fatal-infos`), and run `flutter test` inside both `runclub/` and `golfclub/` before merging.
