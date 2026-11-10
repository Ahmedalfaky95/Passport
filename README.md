# Passport 🛂

A Flutter app for online passport services, built as a university graduation project (2022) and updated in 2026 to run on current Flutter.

تطبيق Flutter لخدمات الجوازات إلكترونياً. بُني كمشروع تخرج جامعي عام 2022، وحُدّث في 2026 ليعمل على الإصدارات الحالية من Flutter.

## Features

- **Account:** register (national ID, phone, email, password) and log in.
- **Password reset** by phone number, with an OTP verification code.
- **New passport application** (جواز جديد): full name, national ID, phone, passport center and passport type.
- **Passport renewal** (تجديد جواز): old passport number, issue date, center and type.
- **Payment reference number** generated for every request.
- **Request tracking** (متابعة طلبك): a list of your requests and their status.
- **Settings** screen and logout.

## Running the app

Requirements: a recent stable **Flutter** release (Dart 3.9 or newer) and Android Studio or an Android device.

```bash
flutter pub get
flutter run
```

The app starts in **demo mode**. The original backend is no longer online, so every request is handled on the device and data is saved locally. Create an account first, then log in. In demo mode the OTP code appears on screen.

### iOS / Web (optional)

Only the Android platform folder is included. To add other platforms:

```bash
flutter create --platforms=ios,web .
```

## Connecting a real backend

The app was originally connected to PHP scripts on a server. To use a backend, pass these values at build time:

```bash
flutter run \
  --dart-define=USE_MOCK_API=false \
  --dart-define=API_BASE_URL=https://your-server.com/passport
```

| Endpoint (POST unless noted) | Fields | Expected response |
|---|---|---|
| `registration.php` | `id_national`, `phone`, `email`, `pass` | `{"StatusCode": 200}` |
| `login.php` | `email`, `password` | `{"id": "...", "email": "..."}` |
| `newpassport.php` | `first_Name`, `second_Name`, `third_Name`, `fourth_Name`, `id_national`, `phone_Number`, `center`, `typee` | any JSON |
| `passport_renwal.php` | `number_Oldpassport`, `date_Of_Create_Oldpassport`, `choose_the_center`, `choose_the_type_passport` | any JSON |
| `reset_password.php` | `phone`, `pass` | any JSON |
| `getdata.php` (GET `?user_id=`) | none | JSON list of requests |

**SMS (OTP):** to send real SMS codes, pass `--dart-define=SMS_API_URL=...` and `--dart-define=SMS_API_KEY=...`. Never commit API keys to the repository.

## Project structure

```
lib/
├── main.dart
├── config/app_config.dart      # demo mode, server URL, SMS settings
├── services/api_service.dart   # all backend calls (+ local demo backend)
├── widgets/                    # shared button, text fields, validators
└── screens/                    # login, registration, home, new passport,
                                # renewal, tracking, OTP, reset password, settings
```

## Tech

Flutter · Dart 3 (null safety) · Material 3 · `http` · `shared_preferences`
