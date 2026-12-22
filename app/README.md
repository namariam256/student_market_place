# CampusMart - Flutter app

Student marketplace app. Screens follow `CampusMart_Redesigned_Prototype.html`; all data comes from the FastAPI backend.

## Run

1. Install Flutter (3.35 or newer) and an emulator or phone.
2. Create the platform folders around this code (once):
   ```
   cd app
   flutter create . --project-name campusmart --org com.campusmart
   ```
   Accept to keep the existing `lib/` and `pubspec.yaml` (do not let it overwrite them).
3. Android only - edit `android/app/src/main/AndroidManifest.xml`:
   ```xml
   <uses-permission android:name="android.permission.INTERNET"/>
   <application ... android:usesCleartextTraffic="true">
   ```
   (needed because the dev server is plain `http://`).
4. `flutter pub get`
5. Start the backend (see `backend_patch/PATCH_NOTES.md`), then `flutter run`.

## Server address
- Android emulator: `http://10.0.2.2:8000` (default).
- iOS simulator: `http://127.0.0.1:8000` (default).
- Physical phone: your computer's LAN IP, e.g. `http://192.168.1.10:8000`. Change it on the login screen ("Server settings") or Profile > Settings, then "Save & test connection".

## Structure
```
lib/
  models/      Product, Category, Order, AppUser ...
  services/    ApiClient (JWT header, errors), Auth/Product/Order services
  providers/   session (token), catalog, cart, saved, filters, nav
  screens/     login, register, home, search, detail, cart, checkout, orders, saved, sell, profile ...
  widgets/     header, bottom nav, product card/grid, buttons, fields, loading/error/empty views
  theme/       colours and text styles taken from the HTML
```
