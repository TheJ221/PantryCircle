# PantryCircle

**A shared food tracker for roommates.** Everyone in a household sees the same Fridge and Pantry list, live. PantryCircle shows what to eat first, and puts anything that runs low on one shared Shopping list by itself.

Final project for ICS26011 Applications Development and Emerging Technologies 3 · 3CSD · Group 7 · University of Santo Tomas

- **Try it in a browser:** [pantrycircle-420.web.app](https://pantrycircle-420.web.app)
- **Android:** install the APK built from this repository (see [Build](#build))

## Features

| Feature | What it does |
|---|---|
| Shared inventory | The Kitchen tab lists every Fridge and Pantry item. Changes reach every buddy's phone in real time, and search and filters keep the list quick to scan. |
| Personal food | Turn on **Just mine** in Add or Edit. Roommates see who the food is for in Kitchen, Use soon, Shopping and the item details. |
| Quantity and expiry tracking | Each item has an amount, a restock alert and an optional expiry date. Freshness pills count down the days, and Use soon groups what is due within 3 days. |
| Quick status updates | − and +, Opened, Running low, Used up and Remove from kitchen save at once, with Undo on the toast. |
| Automatic shopping list | Anything at or below its restock alert appears on everyone's Shopping list. Restock sets the new amount and date and takes it off for everyone. |
| Households and buddies | Start a household or join one with a 6-character invite code. One account can belong to several households and switch between them. |
| Notifications | The bell lists expiry reminders and what buddies added or used up. |
| Offline (Android) | Changes are saved on the phone and sync when the connection returns. |

## Built with

- Flutter 3.44.9 and Dart 3.12.2, for Android and the web
- Firebase: Cloud Firestore for data and live sync, Firebase Auth with Google sign-in, Firebase Hosting for the web build
- Packages: `firebase_core`, `cloud_firestore`, `firebase_auth`, `google_sign_in`, `google_fonts` (Baloo 2 and Nunito, bundled), `flutter_svg`, `intl`, `share_plus`, `url_launcher`

## Project structure

The app follows Model–View–Controller. Controllers extend `ChangeNotifier`, and views rebuild with `ListenableBuilder`.

```text
lib/
  main.dart          creates the data sources and controllers, then starts the app
  app.dart           theme, routes, and the first screen (Welcome, setup or Kitchen)
  models/            data classes, freshness rules, Google sign-in, every Firestore read and write
  controllers/       validation, rules and state for each feature
  views/             screens, sheets, the theme and shared widgets
assets/              bundled fonts, the fridge buddy, category and navigation pictures
firestore.rules      Firestore security rules
```

### Data in Firestore

```text
users/{uid}                          name, email, householdIds, currentHouseholdId, hidesKitchenSetup
households/{householdId}             name, inviteCode, createdBy, memberIds, createdAt
households/{householdId}/members     name, color, joinedAt
households/{householdId}/items       name, category, storage, quantity, restockAt, expiryDate,
                                     opened, personalOwnerUid (optional), addedBy, updatedBy, createdAt, updatedAt
inviteCodes/{code}                   householdId
```

The Shopping list, Use soon and notifications are worked out from the items, so they are never stored. Only members of a household can read or write its items.

## Run

```powershell
flutter pub get
flutter run
```

The Firebase settings for Android and the web are already in `lib/firebase_options.dart` and `android/app/google-services.json`.

## Build

```powershell
# ANDROID APK (build/app/outputs/flutter-apk/app-release.apk)
flutter build apk --release

# WEB, THEN PUBLISH IT TO FIREBASE HOSTING
flutter build web
firebase deploy --only hosting --project pantrycircle-420

# FIRESTORE SECURITY RULES
firebase deploy --only firestore:rules --project pantrycircle-420
```

Google sign-in on Android only works with a signing key whose SHA-1 fingerprint is registered in the Firebase console. Release builds currently use the debug key, which is registered.

## Team

Group 7 · 3CSD

- Santiago, Siegfrid (Lead)
- Chavez, Julio
- Dela Cruz, Kurt James
- Hernandez, Sean Matthew
- Moreno, Ked
- Tongcua, Jim Luigi
