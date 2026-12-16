# Akhada app

Build with Flutter 3.50.3 (Dart 3.14). Put its `bin` first on PATH for the command.

```
flutter test
flutter build apk --release --split-per-abi
```

## Database

Tables are in `lib/data/database.dart`. After any change to them:

1. Raise `schemaVersion` and add the step in `migration.onUpgrade`.
2. `dart run build_runner build`
3. `dart run drift_dev schema dump lib/data/database.dart drift_schemas/`
4. `dart run drift_dev schema generate drift_schemas/ test/generated/`
5. Add a test that migrates from the previous version with `SchemaVerifier`.

Keep every file in `drift_schemas/`: they are how old installs are tested.
