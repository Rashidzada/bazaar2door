# 🛍️ Bazaar2Door

> **Your daily needs delivered to your doorstep**

A full-featured **Flutter delivery app** (single APK, role-based) built with Firebase — connecting customers, drivers, and admins in one seamless platform. Supports **English & Urdu (اردو)** bilingual UI.

---

## ✨ Features

### 👤 Customer
- Browse products by category (Groceries, Personal Care, Cleaning, etc.)
- Add to cart with live quantity controls
- Checkout with delivery address
- Real-time order tracking (Processing → Out for Delivery → Delivered)
- Order history
- In-app chat with driver
- Profile management with language switcher (EN / UR)

### 🚗 Driver
- Delivery dashboard — view assigned orders
- Accept & update order status
- Google Maps navigation to delivery address
- In-app chat with customer

### 🛠️ Admin
- Full admin dashboard with analytics (orders, revenue, user stats)
- Manage orders — assign drivers, update status
- Manage products — add, edit, delete with image upload
- Manage users — view all customers & drivers
- Charts: pie chart (order status breakdown) + bar chart (orders by day)

---

## 🏗️ Architecture

```
lib/
├── core/
│   ├── constants/       # AppColors, AppRoutes, AppStrings, AppTheme
│   ├── localization/    # AppLocalizations (English + Urdu, map-based)
│   ├── utils/           # Validators, Helpers, Extensions, PlatformHelper
│   └── widgets/         # CustomButton, CustomTextField, LoadingShimmer,
│                        # OrderStatusBadge, ProductCard
├── data/
│   ├── models/          # User, Order, OrderItem, Product, CartItem,
│   │                    # Category, ChatMessage
│   └── services/        # Auth, User, Order, Product, Chat, Storage
├── providers/           # Auth, Cart, Chat, Product, Order, User (Provider)
├── screens/
│   ├── auth/            # Splash, Login, Register, ForgotPassword
│   ├── customer/        # Home, ProductDetail, Cart, Checkout,
│   │                    # OrderHistory, OrderTracking, Profile
│   ├── driver/          # DeliveryDashboard, DeliveryOrderDetail, DeliveryMap
│   ├── admin/           # Dashboard, Orders, OrderDetail, Users,
│   │                    # Products, AddEditProduct, Analytics
│   └── shared/          # Chat
└── main.dart
```

---

## 🔧 Tech Stack

| Layer | Technology |
|-------|-----------|
| UI Framework | Flutter 3.41.4 |
| Language | Dart 3.11 |
| State Management | Provider |
| Auth | Firebase Auth |
| Database | Cloud Firestore |
| Real-time Chat | Firebase Realtime Database |
| File Storage | Firebase Storage |
| Push Notifications | Firebase Cloud Messaging (FCM) |
| Maps & Navigation | Google Maps Flutter |
| Location | Geolocator |
| Route Drawing | Flutter Polyline Points |
| Charts | fl_chart |
| Localization | flutter_localizations + manual map (EN/UR) |

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK `>=3.22.0`
- Dart SDK `>=3.0.0`
- A Firebase project ([Create one here](https://console.firebase.google.com))
- Google Maps API key ([Get one here](https://console.cloud.google.com/apis))

### 1. Clone the repo
```bash
git clone https://github.com/Rashidzada/bazaar2door.git
cd bazaar2door
```

### 2. Install dependencies
```bash
flutter pub get
```

### 3. Connect Firebase
```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Configure Firebase (generates lib/firebase_options.dart)
flutterfire configure
```

Then update `lib/main.dart`:
```dart
// Replace:
await Firebase.initializeApp();

// With:
import 'firebase_options.dart';
await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
```

### 4. Add Google Maps API Key

**Android** — `android/app/src/main/AndroidManifest.xml`:
```xml
<meta-data
  android:name="com.google.android.geo.API_KEY"
  android:value="YOUR_GOOGLE_MAPS_API_KEY"/>
```

**Web** — `web/index.html` (inside `<head>`):
```html
<script src="https://maps.googleapis.com/maps/api/js?key=YOUR_GOOGLE_MAPS_API_KEY"></script>
```

### 5. Firestore Security Rules (recommended)
```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{uid} {
      allow read, write: if request.auth.uid == uid;
    }
    match /orders/{orderId} {
      allow read, write: if request.auth != null;
    }
    match /products/{productId} {
      allow read: if true;
      allow write: if request.auth != null;
    }
  }
}
```

### 6. Run the app
```bash
# Web preview (demo mode — works without Firebase config)
flutter build web
python -m http.server 8080 --directory build/web
# Open http://localhost:8080 in Chrome

# Android (requires Firebase config)
flutter run -d android
```

---

## 👥 User Roles

| Role | Default Route | Access |
|------|---------------|--------|
| `customer` | `/home` | Shop, cart, orders, chat |
| `driver` | `/delivery/dashboard` | Assigned orders, maps, chat |
| `admin` | `/admin/dashboard` | Full control panel |

> Role is set at registration. To promote a user to **admin**, manually set `role: "admin"` in Firestore under `users/{uid}`.

---

## 🌍 Localization

The app supports **English** and **Urdu** using a manual map-based system (no code generation required).

```dart
// Read a string
AppLocalizations.of(context).get('welcome')
// → "Welcome" (English) or "خوش آمدید" (Urdu)

// Switch language at runtime (from ProfileScreen)
BazaarToDoorApp.of(context)?.setLocale(const Locale('ur'));
```

To add new strings, edit `lib/core/localization/app_localizations.dart` and add keys to both the `'en'` and `'ur'` maps.

---

## 📦 Key Dependencies

```yaml
# Firebase
firebase_core: ^3.6.0
firebase_auth: ^5.3.1
cloud_firestore: ^5.4.1
firebase_storage: ^12.2.0
firebase_messaging: ^15.1.2
firebase_database: ^11.1.3

# Maps & Location
google_maps_flutter: ^2.5.3
geolocator: ^11.0.0
flutter_polyline_points: ^2.0.0

# UI & State
provider: ^6.1.1
fl_chart: ^0.65.0
shimmer: ^3.0.0
flutter_slidable: ^3.0.1
badges: ^3.1.2

# Utilities
intl: 0.20.2
shared_preferences: ^2.2.2
uuid: ^4.2.1
image_picker: ^1.0.4
```

---

## 🗃️ Data Model

```
Firestore:
  /users/{uid}
    name, email, phone, role, address, fcmToken, createdAt

  /orders/{orderId}
    userId, driverUid, status, totalPrice, deliveryAddress,
    createdAt, updatedAt, items[]

  /products/{productId}
    name, category, price, description, imageUrl,
    stockCount, isActive, createdAt

Realtime Database:
  /chats/{orderId}/messages/{messageId}
    senderId, senderRole, message, timestamp, isRead
```

---

## 📋 Roadmap

- [ ] Connect real Firebase project (`flutterfire configure`)
- [ ] Enable push notifications (FCM)
- [ ] Add product image upload (Firebase Storage)
- [ ] Integrate payment gateway (JazzCash / EasyPaisa)
- [ ] Add customer ratings & reviews
- [ ] Publish to Google Play Store
- [ ] Add iOS support

---

## 🤝 Contributing

Pull requests are welcome! For major changes, please open an issue first to discuss what you'd like to change.

1. Fork the repo
2. Create your feature branch: `git checkout -b feature/amazing-feature`
3. Commit your changes: `git commit -m 'Add amazing feature'`
4. Push to the branch: `git push origin feature/amazing-feature`
5. Open a Pull Request

---

## 📄 License

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.

---

<p align="center">
  Built with ❤️ using Flutter & Firebase<br/>
  <strong>Bazaar2Door</strong> — Your daily needs at your doorstep
</p>
