# exium_rx_app


## Release key

Release builds need `android/key.properties` and the keystore it names, on every
machine that builds them (see `android/key.properties.example`). Git ignores
both, so copy them from the team's backup. Don't create a new key: Android
installs an update only when it is signed with the same key as the installed app.

## Build Scripts

1. For Apk build

```bash
./scripts/prebuild.sh
flutter build apk --release
```

2. For Android App Bundle:

```bash
./scripts/prebuild.sh
flutter build appbundle
```
