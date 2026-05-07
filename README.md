# CleanHome Services

Premium Android and web housekeeping booking system built with Flutter, Riverpod, Firebase Auth, Firestore, Storage, FCM, and Firebase Hosting.

## What Is Included

- Flutter customer app for Android.
- Flutter web admin/customer app in the same codebase, including `/admin`.
- Email/password auth, mobile OTP auth scaffolding, registration, forgot password, and persistent Firebase sessions.
- Customer profile, default GPS location, Google Maps URL generation, and profile image upload.
- Service discovery, service details, flat pricing, area-based pricing, booking review, and realtime booking history.
- Admin dashboard, revenue metrics, booking status management, service man assignment, service CRUD, user activation, staff CRUD, notifications, and global settings.
- Firestore security rules, Storage rules, indexes, Firebase Functions FCM bridge, seed data, and deployment configuration.

## Local Setup

1. Install Flutter and Firebase CLI.

2. Generate Android and web runners in this folder:

   ```bash
   flutter create --platforms=android,web .
   ```

3. Install packages:

   ```bash
   flutter pub get
   ```

4. Configure Firebase:

   ```bash
   firebase login
   flutterfire configure
   ```

   You can either keep the generated `lib/firebase_options.dart`, or pass the values shown in `.env.example` with `--dart-define`.

5. Enable Firebase products:

   - Authentication: Email/password and Phone.
   - Firestore Database.
   - Firebase Storage.
   - Cloud Messaging.
   - Firebase Hosting.
   - Cloud Functions for Firebase.

6. Copy `.firebaserc.example` to `.firebaserc` and set your Firebase project id.

7. For web FCM, copy `web/firebase-messaging-sw.template.js` to `web/firebase-messaging-sw.js` and replace the Firebase values.

## Run

Android app:

```bash
flutter run -d android
```

Web admin/customer:

```bash
flutter run -d chrome
```

Routes:

- Customer app: `/`
- Admin panel: `/admin`
- Admin login: `/admin/login`

## Seed Data

Install admin tooling once:

```bash
npm install firebase-admin
```

Authenticate with a Firebase service account or application default credentials:

```bash
gcloud auth application-default login
```

Import starter categories, settings, and services:

```bash
node tools/import_seed.js
```

Create an admin account:

1. Create a Firebase Auth user from the Firebase Console.
2. Copy the Auth UID.
3. Run:

```bash
node tools/create_admin.js AUTH_UID admin@example.com "CleanHome Admin"
```

## Firestore Collections

- `users`
- `admins`
- `categories`
- `services`
- `bookings`
- `service_men`
- `notifications`
- `settings`

Booking documents store customer identity snapshot, service/pricing snapshot, selected date/time, address, latitude, longitude, Google Maps URL, status, assigned service man, instructions, and timestamps.

## Push Notifications

Clients write notification documents. Firebase Functions sends the actual FCM message:

- `sendNotificationRecord`: sends direct user notifications or topic broadcasts from `notifications`.
- `bookingStatusNotification`: creates a notification when an admin changes booking status.

This keeps FCM server credentials out of Flutter apps.

## Deploy

Deploy rules, indexes, functions, and hosting:

```bash
firebase deploy
```

Deploy only Firestore and Storage rules:

```bash
firebase deploy --only firestore,storage
```

Build and deploy Flutter Web:

```bash
flutter build web --release
firebase deploy --only hosting
```

Deploy functions:

```bash
cd functions
npm install
cd ..
firebase deploy --only functions
```

## Production Notes

- Restrict Google Maps API keys by platform and domain.
- Add Android notification credentials in Firebase Console.
- Add composite indexes shown in `firestore.indexes.json`.
- Use App Check before launch.
- Extend `settings/global` for tax, service radius, cancellation policy, and time slots.
- For payment collection, add a server-side payment provider integration and store payment state on bookings.
