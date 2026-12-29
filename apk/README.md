# apk/

Release APKs are copied here after a build. Generated artifacts — do not edit by hand.

```powershell
cd ..\Source-Code
flutter build apk --release
Copy-Item ..\Source-Code\build\app\outputs\flutter-apk\app-release.apk .\<app_name>-1.0.0.apk
```

Install on a connected phone with `adb install -r <file>.apk`, or with
`flutter install` from `Source-Code/`.

GitHub Actions builds `app-release.apk`, copies it to
`apk/skill-prerequisite-map-1.0.0.apk`, uploads it as the
`skill-prerequisite-map-apk` artifact, and pushes it back to `main`.

Release builds currently use the Flutter debug signing config. Configure a production
keystore before publishing to a store.
