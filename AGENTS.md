## Installing on the user's phone

The phone holds the user's real Workouts; every install must keep them. Upgrade in place: `flutter build apk` then `adb install -r <apk>` (or `flutter run`). `flutter install` uninstalls first and wipes app data, as do `adb uninstall` and `pm clear`. If an in-place install fails (e.g. signature mismatch), stop and ask the user rather than uninstalling.

## Agent skills

### Issue tracker

Issues are tracked in GitHub Issues on `GP4cK/workout_timer` via the `gh` CLI. See `docs/agents/issue-tracker.md`.

### Domain docs

Single-context: one `GLOSSARY.md` and `docs/adr/` at the repo root. See `docs/agents/domain.md`.
