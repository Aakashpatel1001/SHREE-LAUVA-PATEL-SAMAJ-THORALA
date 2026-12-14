# Lauva Patel Samaj Thorala

A Gujarati-first Flutter app for Samaj notices, history, Vadi information, committee contacts, events, donations, expenses, and fund reports. Members can browse without signing in. Committee editing uses Firebase phone OTP and an administrator allow-list.

## What is included

- Gujarati-first interface with an English language switch and large, high-contrast controls.
- Home page, notices, Samaj information, Vadi details, committee contacts, events, photo gallery, and finance screens.
- Firebase Firestore streams for shared online content.
- Admin phone OTP sign-in and add/edit forms for notices, events, donations, expenses, and Samaj information.
- Firestore rules that allow public reads of published content and restrict writes to enabled admin accounts.
- Monthly and yearly income/expense totals; current balance is calculated from all recorded donations minus expenses.

Content such as the Samaj history, Vadi address and rules, committee names, photos, and financial records is intentionally not fabricated. Add the Samaj-approved information after Firebase is connected.

## 1. Install Flutter and Android build tools

Install the Flutter stable SDK and Android Studio (or Android command-line tools) on Windows. In a new PowerShell window, check the setup:

```powershell
flutter doctor
flutter doctor --android-licenses
```

Accept the Android SDK licenses and resolve the Android toolchain items reported by `flutter doctor`.

This folder contains the Flutter/Dart app source but does not yet contain Flutter-generated Android wrapper files. To generate only those files without replacing this app's `lib` or `pubspec.yaml`, create a temporary Flutter project and copy its Android folder:

```powershell
$scaffold = Join-Path $env:TEMP 'lauva_samaj_android'
flutter create --platforms android --project-name lauva_samaj --org com.lauvasamajthorala --no-pub $scaffold
Copy-Item -Path (Join-Path $scaffold 'android') -Destination .
Copy-Item -Path (Join-Path $scaffold '.metadata') -Destination .
flutter pub get
```

Run these commands from this project folder. The resulting Android application ID is `com.lauvasamajthorala.lauva_samaj`.

## 2. Connect Firebase

Create a Firebase project and register an Android app with application ID `com.lauvasamajthorala.lauva_samaj`. Enable **Phone** under Authentication sign-in providers and create a Cloud Firestore database.

Install Node.js and the Firebase CLI if they are not already available, then run:

```powershell
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
flutterfire configure
```

Choose the Firebase project and Android platform. `flutterfire configure` generates `lib/firebase_options.dart`; then change `firebaseConfigured` from `false` to `true` in `lib/app_config.dart`.

For Android phone OTP, add the app's SHA-1 and SHA-256 signing fingerprints in Firebase project settings. For local testing, Firebase Authentication supports configured test phone numbers so SMS is not required.

Deploy the provided database rules:

```powershell
firebase deploy --only firestore:rules
```

The rules make published documents readable without sign-in. They grant writes only when the signed-in UID has an `admins/{uid}` document with `enabled: true`. Create that document manually in the Firebase console after the committee member has signed in once; do not allow the app to create admin records.

## 3. Add community content

The admin screen can create and edit records. Photo fields accept image download URLs; upload approved photos using the Firebase console or another trusted image host, then paste the URL in the form.

Firestore collections used by the app:

| Collection | Common fields |
| --- | --- |
| `notices` | `titleGu`, `titleEn`, `bodyGu`, `bodyEn` |
| `events` | `titleGu`, `titleEn`, `bodyGu`, `bodyEn`, `date`, `imageUrl` |
| `donations` | `donorName`, `bodyGu` (purpose), `amount`, `date` |
| `expenses` | `titleGu`, `titleEn`, `bodyGu`, `bodyEn`, `amount`, `date` |
| `about` | `titleGu`, `titleEn`, `bodyGu`, `bodyEn` |
| `vadi` | `titleGu`, `titleEn`, `bodyGu`, `bodyEn`, `imageUrl`, `mapsUrl` |
| `committee` | `titleGu`, `titleEn`, `roleGu`, `roleEn`, `term`, `phone`, `imageUrl` |
| `gallery` | `titleGu`, `titleEn`, `bodyGu`, `bodyEn`, `imageUrl`, `date` |

Amounts are stored as numbers and dates as Firestore timestamps. Add accurate Samaj-approved data before publishing the app.

## 4. Run and build

```powershell
flutter run
flutter build apk --release
```

The APK is written to `build\app\outputs\flutter-apk\app-release.apk`. Without Firebase configuration the app opens in preview mode, shows a setup notice, and does not provide shared online data or admin sign-in.
