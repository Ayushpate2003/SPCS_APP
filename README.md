# SPCS Healthcare App 🏥

SPCS Healthcare is a comprehensive, multi-role healthcare application built using **Flutter** and **Supabase**. It provides a seamless experience for patients and doctors, integrating features like appointment booking, laboratory test management, an e-commerce pharmacy, and emergency SOS services.

---

## 🚀 Key Features

### 👤 Patient Dashboard
- **Home & Overview**: Quick access to appointment counts and health services.
- **Appointment Management**: Book and manage consultations with multi-specialty doctors.
- **Lab Test Portal**: Browse test categories, view details, and book diagnostic tests.
- **E-Shop (Pharmacy)**: Purchase medical supplies and healthcare products directly within the app.
- **Activity History**: Detailed logs of appointments, laboratory results, and pharmacy orders.
- **SOS Emergency**: One-tap emergency alerts for critical situations.

### 🩺 Doctor Portal
- **Dashboard**: Overview of upcoming and past appointments.
- **Patient Management**: Access patient history and consultation logs.
- **Profile Customization**: Update specialization, availability, and professional details.

---

## 🛠 Tech Stack

- **Frontend**: Flutter (3.41.4)
- **Backend/Database**: Supabase
- **Authentication**: Supabase Auth (OTP and Password-based)
- **Mapping**: Google Maps Flutter
- **State Management**: Provider
- **Local Storage**: Shared Preferences

---

## 🏁 Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (>= 2.12.0 < 4.0.0)
- Android Studio / Xcode (for mobile development)
- VS Code / IntelliJ (with Flutter extensions)

### Installation
1.  **Clone the Repository**
    ```bash
    git clone https://github.com/your-repo/flutter_healthcare_app.git
    cd flutter_healthcare_app
    ```
2.  **Install Dependencies**
    ```bash
    flutter pub get
    ```
3.  **Run the Application**
    ```bash
    flutter run
    ```

---

## 📱 Mobile Application (Android & iOS)

### 🤖 Android Setup
1.  **Generate a Digital Signature**:
    Follow the [Flutter guide on signing Android apps](https://docs.flutter.dev/deployment/android#signing-the-app).
2.  **Configure `android/app/build.gradle`**:
    Update the `applicationId` (currently `com.example.flutter_healthcare_app`).
3.  **Build the APK**:
    ```bash
    flutter build apk --release
    ```
    The APK will be located at: `build/app/outputs/flutter-apk/app-release.apk`.

### 🍎 iOS Setup
1.  **Install CocoaPods**:
    Ensure you have CocoaPods installed on your Mac.
    ```bash
    cd ios
    pod install
    ```
2.  **Set Up Signing (Xcode)**:
    Open `ios/Runner.xcworkspace` in Xcode. Select a development team in **Signing & Capabilities**.
3.  **Build the IPA**:
    ```bash
    flutter build ipa --release
    ```
    The installer can be found in `build/ios/archive/Runner.xcarchive`.

---

## 📂 Project Structure
```
|-- lib/src/
|   |-- config/      # Routing & Global configurations
|   |-- model/       # Data models (Doctor, Appointment, etc.)
|   |-- pages/       # UI screens (Home, Login, Dashboard)
|   |-- services/    # API & Database service (Supabase)
|   |-- theme/       # Custom themes & color palettes
|   |-- viewModel/   # Business logic & state management
|   '-- widgets/     # Reusable UI components
|-- assets/          # Images, icons, and logos
'-- pubspec.yaml     # Dependencies & project metadata
```

---

## 🤝 Support
For any questions or support, please contact the development team at [support@spcs.com](mailto:support@spcs.com) or visit our website at [www.spcshealthcare.com](http://www.spcshealthcare.com).
