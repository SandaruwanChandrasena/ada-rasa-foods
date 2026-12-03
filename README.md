<p align="center">
  <img src="assets/images/logo.png" alt="Ada Rasa logo" width="140" />
</p>

<h1 align="center">Ada Rasa</h1>

<p align="center">
  A food delivery app for Android, built with Flutter and Firebase.<br/>
  <i>"Ada Rasa" means "today's taste" in Sinhala.</i>
</p>

<p align="center">
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white" />
  <img alt="Dart" src="https://img.shields.io/badge/Dart-0175C2?logo=dart&logoColor=white" />
  <img alt="Firebase" src="https://img.shields.io/badge/Firebase-FFCA28?logo=firebase&logoColor=black" />
  <img alt="BLoC" src="https://img.shields.io/badge/State-BLoC%20%2F%20Cubit-FF5000" />
  <img alt="Tests" src="https://img.shields.io/badge/tests-1316%20passing-2E7D32" />
  <img alt="Platform" src="https://img.shields.io/badge/platform-Android-3DDC84?logo=android&logoColor=white" />
</p>

<p align="center">
  <a href="https://youtu.be/Z-0n6gVFTEg">
    <img alt="Watch the demo video" src="https://img.shields.io/badge/Watch%20the%20demo-YouTube-FF0000?logo=youtube&logoColor=white" />
  </a>
</p>

---

## About

Ada Rasa is a food ordering app like Uber Eats or PickMe Food. Customers order from local restaurants and pick the food up. Restaurant owners get a live orders board, a menu manager and a sales dashboard.

It is a portfolio and demo project. It uses free tools only: the Firebase free plan and the Cloudinary free plan.

The app is built in two stages:

| Stage | What it covers | Status |
| --- | --- | --- |
| Stage 1 | Customers, restaurant owners, pickup orders, cash or demo card payment | Customer and owner sides done |
| Stage 2 | Riders, delivery and a live map | Planned |

---

## Features

### Customer

- Sign up and sign in with email, or with the official Google Sign-In button.
- Browse restaurants, search by name and filter by cuisine.
- Restaurant page with photo header, description, address and a Call button.
- Dish details page with photo, description and price.
- Cart saved on the phone (Hive): one restaurant at a time, warns when a dish or shop becomes unavailable.
- Modern add-to-cart: the dish photo flies to the cart icon.
- Checkout with **cash** or a saved **demo card**.
- Demo card payment with clear steps (Checking card, Paying, Saving order). A card ending in 0002 always fails, for demos.
- My cards: add a card with a live preview, Luhn check, expiry check and default card. Only the card type, last 4 digits, name and expiry are saved.
- Live order status with 5 steps. Cancel while the order is still "Placed".
- My orders: active and past orders.
- Profile, edit profile and app settings (including a Reduce animations switch).

### Restaurant owner

- **Home dashboard:** sales and completed orders for Today, 7 days or 30 days, a 7-day sales chart, New / Active / Rejected counts, and top dishes.
- **Orders board:** New, Active and Done tabs, updated live. Accept, Reject, Preparing, Ready and Completed in one tap. Call the customer from the order card.
- **Open / Closed switch.** Closing asks first.
- **Menu:** dishes by category, Available switch, add, edit and delete dishes.
- **Photos:** dish and shop photos uploaded to Cloudinary, with a "Use this photo?" check first.
- **Shop details:** edit name, cuisine, phone and a short description.

### Quality

- **1,316 automated tests:** unit, bloc and widget tests.
- Firestore security rules check each user's role and allow only valid order status steps.
- Layouts are safe for large phone fonts (text shrinks or ends with "...").
- Every animation follows the Reduce animations setting.

---

## Screenshots

> Add screenshots to `docs/screenshots/` and they will show here.

| Customer home | Restaurant page | Cart | Order status |
| --- | --- | --- | --- |
| <img src="docs/screenshots/customer_home.png" width="180" /> | <img src="docs/screenshots/restaurant_page.png" width="180" /> | <img src="docs/screenshots/cart.png" width="180" /> | <img src="docs/screenshots/order_status.png" width="180" /> |

| Owner dashboard | Orders board | Menu | Shop profile |
| --- | --- | --- | --- |
| <img src="docs/screenshots/owner_dashboard.png" width="180" /> | <img src="docs/screenshots/orders_board.png" width="180" /> | <img src="docs/screenshots/menu.png" width="180" /> | <img src="docs/screenshots/owner_profile.png" width="180" /> |

---

## Tech stack

| Area | Tools |
| --- | --- |
| App | Flutter, Dart |
| State management | flutter_bloc (Cubit), equatable |
| Navigation | go_router (role-based start page, tab shells) |
| Dependency injection | get_it |
| Backend | Firebase Authentication, Cloud Firestore |
| Sign-in | Email and password, google_sign_in |
| Local storage | hive_ce (cart, seen orders, settings) |
| Images | image_picker, dio, Cloudinary (unsigned upload) |
| Other | url_launcher (phone calls), flutter_svg |
| Testing | flutter_test, bloc_test, mocktail, fake_cloud_firestore |

---

## Architecture

The app follows a simple **Clean Architecture**, split by feature. Each feature has three layers:

- **domain:** plain Dart models and repository contracts. No Flutter, no Firebase.
- **data:** Firestore models and repository code that talks to Firebase or Cloudinary.
- **presentation:** Cubits, states, screens and widgets.

```
lib/
├── main.dart
├── core/
│   ├── di/          # get_it setup (injection.dart)
│   ├── errors/      # DataFailure and error mapping
│   ├── router/      # go_router, customer shell, tab scroll
│   ├── theme/       # AppTheme, icon sizes by phone width
│   ├── utils/       # price format
│   └── widgets/     # shared widgets (round buttons, section cards, ...)
└── features/
    ├── auth/         # sign in, sign up, Google sign-in
    ├── restaurants/  # customer home, restaurant page, owner shell and profile
    ├── menu/         # dishes, owner menu, dish form, Cloudinary upload
    ├── cart/         # Hive cart
    ├── orders/       # checkout, my orders, order status, owner board
    ├── payments/     # cards and demo payment
    ├── profile/      # profile, edit profile, app settings
    ├── dashboard/    # owner Home dashboard
    ├── favorites/    # planned
    └── admin/        # planned
```

Big `presentation` folders are split into subfolders by screen (for example `orders/presentation/board/`). Tests copy the same folder paths under `test/`.

**Flow of data:** a screen asks its Cubit. The Cubit calls a repository from `domain`. The repository in `data` reads or writes Firestore. Firestore streams push live changes back up to the screen.

---

## Firestore data

| Collection | Main fields |
| --- | --- |
| `users/{uid}` | name, email, phone, role, restaurantId (owners) |
| `users/{uid}/cards/{id}` | brand, last4, holderName, expMonth, expYear, isDefault (never the full number or CVV) |
| `restaurants/{id}` | name, cuisine, ownerId, imageUrl, address, location, phone, description, isOpen, isActive |
| `restaurants/{id}/menuItems/{id}` | name, description, price (whole rupees), imageUrl, category, available |
| `orders/{id}` | customer, restaurant, items (a copy), total, status, payment method and status, placedAt, updatedAt |

Order items are **copied** into the order, so old orders stay correct when a menu changes.

**Order status steps (Stage 1):** Placed, Accepted, Preparing, Ready, Completed. A placed order can also end as Rejected (by the owner) or Cancelled (by the customer).

---

## Getting started

### 1. Requirements

- Flutter (stable channel) and an Android phone or emulator
- A Firebase project
- A Cloudinary account (free plan)

### 2. Clone and install

```bash
git clone https://github.com/SandaruwanChandrasena/ada-rasa-foods.git
cd ada-rasa-foods
flutter pub get
```

### 3. Connect your own Firebase project

`google-services.json` and `lib/firebase_options.dart` are not in this repo. Create them with the FlutterFire CLI:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

Then, in the Firebase console:

- Turn on **Authentication** with Email/Password and Google.
- Create a **Cloud Firestore** database.
- Publish the rules from [`firestore.rules`](firestore.rules).
- Add these composite indexes on the `orders` collection:
  - `customerId` Ascending, `placedAt` Descending
  - `restaurantId` Ascending, `status` Ascending, `placedAt` Descending

### 4. Cloudinary

Create an **unsigned** upload preset, then set your cloud name and preset in `lib/features/menu/data/cloudinary_uploader.dart`. No secret key is kept in the app.

### 5. Run

```bash
flutter run
```

New users sign up as **customers**. A restaurant owner needs a user with the `restaurant` role and a linked `restaurantId` (the demo data is added with a private seed script).

---

## Tests

```bash
flutter analyze
flutter test
```

- **1,316 tests** cover models, repositories, Cubits, routing and screens.
- Firestore is tested with `fake_cloud_firestore`, and other parts are faked with `mocktail`.
- Four `FirebaseException` lines in the output are expected. They come from tests that check error messages.

---

## Known limits

- No order notifications yet. Status changes show live inside the app.
- The order total is worked out in the app, not on a server.
- Only one time per order status change is saved (`updatedAt`).
- Images are not cached yet.

## Roadmap

- [ ] Admin: manage users, shops and all orders
- [ ] Favorites for restaurants and dishes
- [ ] Order notifications
- [ ] Food search across all restaurants
- [ ] Automated Firestore rules tests with the Firebase Emulator
- [ ] Stage 2: riders, delivery and a live map (OpenStreetMap)

---

## Author

**Sandaruwan Chandrasena**

- GitHub: [SandaruwanChandrasena](https://github.com/SandaruwanChandrasena)
- LinkedIn: [sandaruwanchandrasena](https://www.linkedin.com/in/sandaruwanchandrasena)
- YouTube: [@SandaruwanChandrasena-98](https://www.youtube.com/@SandaruwanChandrasena-98)