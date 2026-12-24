# VegLink

**A digital discovery app for vegetable sellers and buyers at Pasar Bandar Riyal, Kota Samarahan, Sarawak.**

VegLink was developed for the KMK 3323 Human-Computer Interaction group project (UNIMAS). It lets buyers find vegetables and the stalls that sell them before they travel to the market, and lets sellers manage their products, stock and orders from their own phones.

---

## What the app does

### Buyer
- Browse popular vegetables and nearby stalls on the Home screen
- Search for vegetables and filter by category; a no-results screen suggests alternatives
- View product information and the stall that sells it
- View stall details and a stall map showing the market row and stall number
- Save favourite vegetables
- Add products to a cart, check out and view order history
- Switch between Bahasa Melayu and English, and turn on large text

### Seller
- Add, edit and delete products, including photo upload
- Update stock and prices
- View incoming orders and update their status (new, preparing, ready, delivered)
- Receive and clear notifications
- Edit the stall profile (stall name, owner, market, row, stall number, opening hours, open/closed)
- Switch between Bahasa Melayu and English, and turn on large text

### Inclusive design
- Bahasa Melayu is the default language, with an English option
- Minimum text size of 16 sp, plus a large-text setting
- Colour contrast checked against WCAG 4.5:1 for main text and buttons

---

## Technology

| Layer | Technology |
|---|---|
| Front end | Flutter (Dart) |
| Backend | Supabase (PostgreSQL database, Authentication, Storage) |
| Image upload | `image_picker` |
| Development tools | Visual Studio Code, Android Studio |

The front end talks to Supabase through a service layer (`lib/services/`). Checkout is handled by a database function (`checkout_order`) that creates the order and deducts stock in one step.

---

## Project structure

```
lib/
├── main.dart              App entry point and Supabase setup
├── app_state.dart         App state (language, text size, cart, data)
├── strings.dart           Bahasa Melayu and English text
├── theme.dart             Colours and theme
├── widgets.dart           Shared widgets (buttons, status labels)
├── screens/
│   ├── splash.dart        Opening splash screen
│   ├── auth.dart          Sign-in and registration
│   ├── buyer.dart         Buyer screens
│   ├── seller.dart        Seller screens
│   └── settings_block.dart  Language and large-text settings
└── services/              Supabase calls (auth, profile, stall,
                           vegetable, order, favourite, notification)
assets/images/             Logo and product photos
```

---

## How to run

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (a recent stable version; the project needs Dart 3.14 or later)
- Google Chrome (for the web version)
- Android Studio (for the Android emulator and building the APK)

Check your setup with:

```
flutter doctor
```

### Run in Chrome
```
git clone https://github.com/Bellarsl/veglink_app.git
cd veglink_app
flutter pub get
flutter run -d chrome
```

Keep the terminal open while using the app. To see it at phone size, press **F12** in Chrome, then **Ctrl + Shift + M**.

### Run on an Android emulator or phone
1. Start an emulator in Android Studio (Device Manager), or connect a phone with USB debugging on.
2. Run:
   ```
   flutter devices
   flutter run
   ```

### Build the Android APK
```
flutter build apk --release
```
The file is created at `build/app/outputs/flutter-apk/app-release.apk`.

**Prototype tested on:** Android [12 and 14]

---

## Backend

The app connects to a hosted Supabase project, so no backend setup is needed to run it. The project's connection settings are in `lib/main.dart`.

Database tables: `profiles`, `stalls`, `products`, `orders`, `order_items`, `favourites`, `notifications`. Product photos are stored in the `product-images` storage bucket.

---

## Demo accounts

| Role | Email | Password |
|---|---|---|
| Buyer | [buyer demo email] | [password] |
| Seller | [seller demo email] | [password] |

---

## Project documents

The Phase 1 to Phase 4 reports (requirements, wireflow and style guide, paper prototype evaluation, and the final coded prototype evaluation) are submitted separately as part of the course.

---

## Team

KMK 3323 Human-Computer Interaction, Universiti Malaysia Sarawak (UNIMAS), 2026/2027

| Name | Matrics No |
|---|---|
| [NUR SAIDATUL SHUHADAH BINTI SHAMMURI] | [105707] |
| [LILY ANATASIA YANDAR@MAIMIN] | [104760] |
| [CAROLL DIANE IMBIE ANAK NOEL] | [103580] |
| [ALIAA MAISARAH BINTI WAHIT] | [102408] |
| [NUR AFIFAH NABILAH] | [105479] |
