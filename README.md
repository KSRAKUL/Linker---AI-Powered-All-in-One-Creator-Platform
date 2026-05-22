# Linker — AI-Powered All-in-One Creator Platform 🔗

Linker is an AI-powered personal branding platform and link aggregator designed for creators, developers, and designers. Built with Flutter, it delivers a modern, high-contrast, professional workspace that combines traditional link trees with complete portfolio showcases, digital product stores, real-time analytics, and AI assistance.

---

## 🚀 Key Features

*   **🤖 AI Personal Assistant:** Integrated AI bio generator and automated profile reviews to optimize creator engagement and performance.
*   **💼 Unified Portfolio Showcase:** Custom, modular tab views for featuring projects, skills, and work history directly on the profile.
*   **🛍️ Digital Product Hub:** Easy listing, pricing, and download tracking for digital assets.
*   **📈 Graphic Analytics Dashboard:** Weekly performance graphs tracking profile views, link clicks, and global traffic metrics.
*   **🎨 Responsive Theme Engine:** Clean theme presets with immediate public profile page updates and QR code sharing options.
*   **🌐 Offline Demo Bypass:** Seamless, offline-capable environment with pre-filled parameters allowing quick onboarding evaluations without Firebase initialization requirements.

---

## 🏗️ Architecture & Folder Structure

The codebase is organized following a strict **Feature-First MVVM Architecture** combined with reactive **Riverpod** state providers to guarantee modular scalability.

```
lib/
├── core/
│   ├── constants/     # Global constants, icons, theme presets
│   ├── services/      # Auth, Firestore, Cloud Storage, and AI service interfaces
│   ├── theme/         # Harmonious Indigo/Slate styling tokens & text themes
│   ├── utils/         # Validations, responsive helpers, and formatters
│   └── widgets/       # Shared premium UI controls (Buttons, Fields, Avatars)
├── features/
│   ├── ai/            # AI bio generation & profile review views
│   ├── analytics/     # fl_chart analytics dashboard
│   ├── auth/          # Splash, onboarding, login, and registration flows
│   ├── home/          # Main navigation shell & creator dashboard
│   ├── links/         # Contrast icon selection & link CRUD views
│   ├── portfolio/     # Tabbed experience, projects, and skills manager
│   ├── products/      # Digital product showcase and catalog lists
│   ├── profile/       # Edit profile and live public preview view
│   └── settings/      # Account configurations & public links copy controls
├── models/            # Domain entities (User, Link, Analytics, Portfolio, Product)
├── routes/            # GoRouter definition with state-stable auth redirects
└── main.dart          # App initialization and MaterialApp.router setup
```

---

## 🛠️ Technology Stack

*   **Framework:** [Flutter](https://flutter.dev) (iOS, Android, Web)
*   **State Management:** [Flutter Riverpod](https://riverpod.dev) (StateNotifier, StreamProvider, FutureProvider)
*   **Navigation:** [GoRouter](https://pub.dev/packages/go_router) (Decoupled navigation refreshes)
*   **Animations:** [Flutter Animate](https://pub.dev/packages/flutter_animate) & [Lottie](https://pub.dev/packages/lottie)
*   **Charts:** [FL Chart](https://pub.dev/packages/fl_chart) (Responsive charts and line graphs)
*   **Backend:** [Firebase](https://firebase.google.com) (Authentication, Firestore, Cloud Storage, Analytics)

---

## ⚙️ Getting Started

### Prerequisites
*   Flutter SDK (^3.6.0)
*   Dart SDK (^3.6.0)

### Installation

1.  **Clone the repository:**
    ```bash
    git clone https://github.com/KSRAKUL/Linker---AI-Powered-All-in-One-Creator-Platform.git
    cd Linker---AI-Powered-All-in-One-Creator-Platform
    ```

2.  **Fetch project dependencies:**
    ```bash
    flutter pub get
    ```

3.  **Run static analysis:**
    Ensure everything is clean:
    ```bash
    flutter analyze
    ```

4.  **Run the application:**
    To test the offline Demo Mode fallback instantly without live Firebase keys, simply launch the app:
    ```bash
    flutter run
    ```
