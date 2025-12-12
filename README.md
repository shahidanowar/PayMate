<p align="center">
  <img src="assets/app_icon.png" alt="PayMate Logo" width="120" height="120">
</p>

<h1 align="center">PayMate</h1>

<p align="center">
  <strong>Your Personal Finance Companion</strong><br>
  Track expenses, manage dues, and get AI-powered financial insights — all in one beautiful app.
</p>

<p align="center">
  <a href="#features">Features</a> •
  <a href="#screenshots">Screenshots</a> •
  <a href="#installation">Installation</a> •
  <a href="#contributing">Contributing</a> •
  <a href="#license">License</a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.10+-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter">
  <img src="https://img.shields.io/badge/Dart-3.0+-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart">
  <img src="https://img.shields.io/badge/Platform-Android-3DDC84?style=for-the-badge&logo=android&logoColor=white" alt="Android">
  <img src="https://img.shields.io/badge/License-MIT-green?style=for-the-badge" alt="License">
</p>

---

## ✨ Features

### 📊 **Dashboard**
- Real-time spending statistics (Total, Count, Average)
- Interactive 7-day spending bar chart
- Category breakdown pie chart
- Recent transactions list

### 💸 **Smart GPay Detection** (Android)
- Automatically detects Google Pay Closure to show overlay to add transactions
- Native overlay for quick expense logging
- Background service with minimal battery usage

### 📝 **Dues Management**
- Track money you owe (**To Pay**) and money owed to you (**To Receive**)
- Mark dues as settled with one tap
- View complete settlement history

### 🤖 **AI Financial Insights**
- Powered by Google Gemini API
- Ask questions about your spending habits
- Get personalized financial advice

### 🎨 **Modern UI/UX**
- Beautiful dark theme with green accent
- Smooth animations and transitions
- Clean, minimalist design

---

## 📱 Screenshots

<!-- Add your screenshots here -->
| Dashboard | Dues | AI Chat |
|:---------:|:----:|:-------:|
| ![Dashboard](docs/screenshots/dashboard.png) | ![Dues](docs/screenshots/dues.png) | ![Chat](docs/screenshots/chat.png) |

---

## 🚀 Installation

### Prerequisites

- [Flutter SDK](https://flutter.dev/docs/get-started/install) (3.10+)
- [Android Studio](https://developer.android.com/studio) or [VS Code](https://code.visualstudio.com/)
- Android device or emulator (API 26+)

### Quick Start

```bash
# Clone the repository
git clone https://github.com/yourusername/paymate.git
cd paymate

# Install dependencies
flutter pub get

# Run the app
flutter run
```

### Build Release APK

```bash
flutter build apk --release
```

The APK will be at: `build/app/outputs/flutter-apk/app-release.apk`

---

## 🏗️ Project Structure

```
lib/
├── main.dart                 # App entry point
├── theme/
│   └── app_theme.dart        # Dark theme configuration
├── models/
│   ├── transaction.dart      # Transaction model
│   ├── due.dart              # Dues model
│   └── category.dart         # Expense categories
├── services/
│   ├── storage_service.dart  # Hive local storage
│   ├── ai_service.dart       # Gemini API integration
│   └── gpay_detection_service.dart
├── providers/
│   ├── transaction_provider.dart
│   └── dues_provider.dart
├── screens/
│   ├── dashboard_screen.dart
│   ├── transactions_screen.dart
│   ├── dues_screen.dart
│   ├── chat_screen.dart
│   └── settings_screen.dart
└── widgets/
    ├── stat_card.dart
    ├── spending_chart.dart
    ├── category_chart.dart
    └── transaction_list.dart

android/
├── app/src/main/
│   ├── kotlin/.../
│   │   ├── MainActivity.kt
│   │   └── GPayAccessibilityService.kt
│   └── res/
│       └── layout/
│           └── overlay_transaction.xml
```

---

## 📦 Dependencies

| Package | Purpose |
|---------|---------|
| `provider` | State management |
| `hive_flutter` | Local data persistence |
| `fl_chart` | Beautiful charts |
| `google_fonts` | Inter font family |
| `http` | API requests |
| `url_launcher` | External links |
| `intl` | Date formatting |
| `uuid` | Unique IDs |

---

## 🤝 Contributing

We welcome contributions! Here's how you can help:

### Getting Started

1. **Fork** the repository
2. **Clone** your fork: `git clone https://github.com/YOUR_USERNAME/paymate.git`
3. **Create** a branch: `git checkout -b feature/amazing-feature`
4. **Make** your changes
5. **Test** thoroughly
6. **Commit**: `git commit -m 'Add amazing feature'`
7. **Push**: `git push origin feature/amazing-feature`
8. **Open** a Pull Request

### Contribution Guidelines

- Follow [Dart style guide](https://dart.dev/guides/language/effective-dart/style)
- Write meaningful commit messages
- Add comments for complex logic
- Test on both emulator and physical device
- Update documentation if needed

### Areas for Contribution

- 🐛 Bug fixes
- ✨ New features
- 📱 iOS support
- 🌍 Internationalization (i18n)
- 📚 Documentation
- 🧪 Tests
- 🎨 UI/UX improvements

---

## 🔧 Configuration

### Gemini API Key

1. Get an API key from [Google AI Studio](https://aistudio.google.com/)
2. In the app, go to **AI Chat** → **Settings icon**
3. Enter your API key

### GPay Detection (Android)

1. Go to **Settings** → **Accessibility**
2. Find **PayMate** and enable it
3. Grant **Usage Access** permission

---

## 📄 License

This project is licensed under the **MIT License** - see the [LICENSE](LICENSE) file for details.

```
MIT License

Copyright (c) 2024 Shahid Anowar

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.
```

---

## 👨‍💻 Developer

<p align="center">
  <strong>Shahid Anowar</strong><br>
  <a href="https://shahidanowar.me">🌐 Website</a> •
  <a href="https://linkedin.com/in/shahid-anowar">💼 LinkedIn</a>
</p>

---

<p align="center">
  Made with ❤️ and Flutter
</p>
