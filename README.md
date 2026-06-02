# ProLab 🧭

> Discover your future profession — psychometric tests with AI-assisted results, guidance, and premium insights.

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-FFCA28?logo=firebase&logoColor=black)
![Gemini](https://img.shields.io/badge/AI-Gemini-8E75B2?logo=googlegemini&logoColor=white)
![BLoC](https://img.shields.io/badge/State-BLoC-13B9FD)
![License](https://img.shields.io/badge/License-MIT-green)

Choosing a career is overwhelming, and generic online quizzes give shallow results with no follow-up. ProLab helps students and young people find a fitting path through validated tests, clear **Gemini-powered** result interpretation, career news, and a premium tier — all localized and built on a full Firebase backend.

## ✨ Features
- 🧪 Structured **aptitude / psychometric tests**
- 🤖 **AI result interpretation** and career advice (Gemini)
- 🗂️ History tracking and a career **news feed**
- 💎 **Premium tier** via in-app purchases + Cloud Functions
- 📈 Quality-monitored with Analytics & Crashlytics
- 🌐 Localized, multi-platform

## 🛠️ Tech Stack
- **Languages:** Dart (app), TypeScript (Cloud Functions)
- **Framework:** Flutter
- **State:** flutter_bloc, formz, rxdart · **Routing:** go_router
- **Backend:** Firebase (Auth, Firestore, Storage, Analytics, Crashlytics, Messaging, Remote Config, Functions)
- **AI:** google_generative_ai (Gemini)
- **Payments:** in_app_purchase, sign_in_with_apple
- **UI:** Lottie, fl_chart, animated_text_kit, Google Fonts

## 📁 Project Structure
```
lib/
├── core/          # theme, DI, services, constants
├── data/          # models, repositories, data sources
├── features/      # auth, test_taking, results, history, news, payment …
├── presentation/  # shared screens / shells
├── landing_page/  # web landing
└── admin_panel/   # admin dashboard
functions/         # Firebase Cloud Functions (TypeScript)
```

## 🚀 Getting Started
```bash
flutter pub get
flutter run                       # development
flutter build apk --release       # / flutter build ipa
flutter build web --release       # then: firebase deploy --only hosting

cd functions && npm install && firebase deploy --only functions
```

---

<div align="center">

**Powered by [ARZUCODER](https://arzucoder.uz)** ⚡

</div>
