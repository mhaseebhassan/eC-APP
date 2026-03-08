# ByteCart

ByteCart is a robust e-commerce application built with Flutter and Firebase. It provides a seamless shopping experience for users and a powerful dashboard for administrators. The app handles user authentication, product browsing, cart management, secure checkout, and real-time data updates.

## Features

- **User Authentication**: Secure login and registration using Firebase Authentication (Email/Password & Anonymous).
- **Product Catalog**: Browse a wide range of products with details fetched from Firestore.
- **Shopping Cart**: Real-time cart management (add, remove, update quantities).
- **Checkout Process**: Streamlined checkout flow with total calculation.
- **Admin Dashboard**: Dedicated panel for administrators to manage products.
- **Role-Based Access**: distinct experiences for regular users and administrators.
- **Responsive Design**: Clean and intuitive UI adapted for mobile devices.

## Tech Stack

- **Framework**: [Flutter](https://flutter.dev/) (Dart)
- **Backend**: [Firebase](https://firebase.google.com/)
  - **Authentication**: Firebase Auth
  - **Database**: Cloud Firestore
- **State Management**: `StreamBuilder` & `setState` (Native)
- **Utilities**: `intl` for formatting, `http` for network requests.

## Folder Structure

The project structure is organized as follows:

```
lib/
├── assets/          # Static assets (images, icons)
├── constants/       # App-wide constants (Colors, Strings)
├── data/            # Data models (Product, CartItem, User)
├── screens/         # UI Screens (Home, Cart, Checkout, Admin)
├── services/        # Business logic & API calls (Auth, Database)
├── widgets/         # Reusable UI components
└── main.dart        # Entry point of the application
```

## Getting Started

Follow these steps to set up the project locally.

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) installed.
- A Firebase project configured.

### Installation

1.  **Clone the repository**:
    ```bash
    git clone https://github.com/mhaseebhassan/eC-APP.git
    cd byte_cart
    ```

2.  **Install dependencies**:
    ```bash
    flutter pub get
    ```

3.  **Firebase Configuration**:
    - Ensure your `google-services.json` (Android) and `GoogleService-Info.plist` (iOS) are placed in their respective directories (`android/app` and `ios/Runner`).

4.  **Run the App**:
    ```bash
    flutter run
    ```

## Contributing

Contributions are welcome! Please fork the repository and create a pull request with your changes.

## License

This project is licensed under the MIT License.
