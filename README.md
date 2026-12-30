# BD Travel

A travel booking app for Android and iOS, built with Flutter and Firebase. Users browse destinations, hotels and flights, book them, and follow their bookings.

## Features

- Sign up and log in with email or Google, and reset a forgotten password
- Browse destinations, hotels and flights, each with a detail page
- Book a hotel for chosen dates, or a flight
- See your bookings update live, and cancel one
- Light and dark themes

Payment is simulated: no real money moves.

## Built with

| Part | Technology |
| :-- | :-- |
| App | Flutter, Dart |
| State | Riverpod |
| Navigation | go_router, which sends signed-out users to the login page |
| Accounts | Firebase Authentication, Google Sign-In |
| Data | Cloud Firestore |

## Project structure

```
lib/
├── core/            Theme, routes and shared providers
└── features/        One folder per feature
    ├── auth/
    ├── bookings/
    ├── destinations/
    ├── flights/
    ├── home/
    ├── hotels/
    └── reviews/     Data layer only, no screens yet
```

Most features keep `data/` (models and repositories) apart from `presentation/` (screens).

## Run it

You need [Flutter](https://docs.flutter.dev/get-started/install) and a Firebase project of your own.

1. In Firebase, turn on Email/Password and Google sign-in, and create a Firestore database.
2. Add an Android app in Firebase and put its `google-services.json` in `android/app/`.
3. Add documents to the `destinations`, `hotels` and `flights` collections. The field names are in each feature's `data/models/` file. The files in `assets/data/` give sample values, but some of their field names differ.
4. Run the app:

```bash
flutter pub get
flutter run
```

Set Firestore rules so that users can read and change only their own `bookings`.
