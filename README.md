# 💰 CoinSense

**Your Personal Finance Companion — Built with Flutter & Firebase**

CoinSense helps you manage your money effortlessly with  **intuitive design** ,  **powerful analytics** , and  **secure cloud integration** .

Track your expenses, set goals, and visualize your financial habits — all in one beautifully designed app.

---

## 🚀 Features

| Category                              | Description                                                           |
| ------------------------------------- | --------------------------------------------------------------------- |
| 🔐**Secure & Reliable**         | Firebase Authentication ensures safe and seamless login/logout.       |
| 🌍**Global Ready**              | Choose your preferred currency for a personalized experience.         |
| 📊**Comprehensive Dashboard**   | Get a quick overview of your income, expenses, and balance.           |
| 📝**Smart Tracking**            | Categorize income and expenses for better insights.                   |
| 🎯**Monthly Goals**             | Set and monitor your spending or saving goals.                        |
| 📈**Visual Insights**           | Beautiful charts to understand spending habits.                       |
| ⚙️**Personalized Experience** | Light/Dark mode, custom preferences, and more.                        |
| ☁️**Cloud Synced**            | All your data is securely stored in Firebase for multi-device access. |

---

## 🧩 Tech Stack

* **Flutter** – Cross-platform app development
* **Dart** – Reactive programming language
* **Firebase** – Authentication, Firestore, and Cloud Storage
* **fl_chart** – Visual data insights
* **Intl** – Currency & date formatting
* **Flutter Local Notifications** – Smart reminders
* **Timezone** – Accurate time-based notifications

---

## 📦 Dependencies

| Package                               | Version | Description                                     |
| ------------------------------------- | ------- | ----------------------------------------------- |
| **flutter**                     | SDK     | Core Flutter framework                          |
| **fl_chart**                    | ^0.70.0 | For charts and financial analytics              |
| **firebase_core**               | ^3.5.0  | Firebase integration                            |
| **firebase_auth**               | ^5.3.0  | Firebase Authentication                         |
| **cloud_firestore**             | ^5.4.4  | Cloud Firestore for real-time data              |
| **intl**                        | ^0.19.0 | Currency, date, and number formatting           |
| **flutter_local_notifications** | 16.2.0  | Local notifications and reminders               |
| **timezone**                    | ^0.9.0  | Handles time zones for scheduling notifications |
| **cupertino_icons**             | ^1.0.8  | iOS-style icons                                 |

---

## 🧰 Dev Dependencies

| Package                          | Version | Description                |
| -------------------------------- | ------- | -------------------------- |
| **flutter_test**           | SDK     | Unit and widget testing    |
| **flutter_lints**          | ^5.0.0  | Linting and best practices |
| **flutter_launcher_icons** | ^0.13.1 | App icon generation        |

---

## 🛠️ Getting Started

### 📋 Prerequisites

Make sure you have the following installed:

* [Flutter SDK](https://docs.flutter.dev/get-started/install)
* [Firebase CLI](https://firebase.google.com/docs/cli)
* Android Studio / VS Code (with Flutter plugin)
* A configured [Firebase project](https://console.firebase.google.com/)

---

### ⚙️ Installation Steps

1. **Clone the repository**
   <pre class="overflow-visible!" data-start="3183" data-end="3275"><div class="contain-inline-size rounded-2xl relative bg-token-sidebar-surface-primary"><div class="sticky top-9"><div class="absolute end-0 bottom-0 flex h-9 items-center pe-2"><div class="bg-token-bg-elevated-secondary text-token-text-secondary flex items-center gap-4 rounded-sm px-2 font-sans text-xs"></div></div></div><div class="overflow-y-auto p-4" dir="ltr"><code class="whitespace-pre! language-bash"><span><span>git </span><span>clone</span><span> https://github.com/your-username/coin_sense.git
   </span><span>cd</span><span> coin_sense
   </span></span></code></div></div></pre>
2. **Install dependencies**
   <pre class="overflow-visible!" data-start="3308" data-end="3341"><div class="contain-inline-size rounded-2xl relative bg-token-sidebar-surface-primary"><div class="sticky top-9"><div class="absolute end-0 bottom-0 flex h-9 items-center pe-2"><div class="bg-token-bg-elevated-secondary text-token-text-secondary flex items-center gap-4 rounded-sm px-2 font-sans text-xs"></div></div></div><div class="overflow-y-auto p-4" dir="ltr"><code class="whitespace-pre! language-bash"><span><span>flutter pub get
   </span></span></code></div></div></pre>
3. **Set up Firebase**
   * Create a Firebase project in the [Firebase Console](https://console.firebase.google.com/)
   * Add Android and/or iOS apps to the project
   * Download and place `google-services.json` (Android) and/or `GoogleService-Info.plist` (iOS) in the appropriate directories
   * Enable Authentication (Email/Password)
   * Create Firestore database
4. **Run the app**
   <pre class="overflow-visible!" data-start="3735" data-end="3764"><div class="contain-inline-size rounded-2xl relative bg-token-sidebar-surface-primary"><div class="sticky top-9"><div class="absolute end-0 bottom-0 flex h-9 items-center pe-2"><div class="bg-token-bg-elevated-secondary text-token-text-secondary flex items-center gap-4 rounded-sm px-2 font-sans text-xs"></div></div></div><div class="overflow-y-auto p-4" dir="ltr"><code class="whitespace-pre! language-bash"><span><span>flutter run
   </span></span></code></div></div></pre>

---
