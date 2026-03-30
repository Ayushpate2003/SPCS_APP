# Minimum Viable Product (MVP) Tech Doc

## 1. Goal
The primary objective of the initial MVP release is to provide an accessible and reliable healthcare management and telemedicine platform. The application connects users with healthcare professionals, enables remote consultations, supports medicine/lab test purchasing, and features an emergency SOS functionality.

## 2. Technology Stack
- **Frontend Framework:** Flutter SDK (`>=2.12.0 <4.0.0`)
- **Programming Language:** Dart
- **State Management:** Provider pattern framework (`provider`)
- **Server/Backend:** Node.js (assumed for REST capabilities), Firebase (FCM), Supabase (Edge Functions / Database)
- **Local Storage:** `shared_preferences` for caching session data and configurations.

## 3. Core MVP Features
1. **User Authentication & Profiles:** Register, login, manage patient profiles (using JWT/Tokens).
2. **Doctor Discovery & Consultation:** Browse available doctors, view specialized profiles, and book appointments.
3. **Pharmacy E-Shop:** A basic shopping cart implementation (`cart_page.dart` & `checkout_page.dart`) to purchase prescribed medications.
4. **Lab Tests:** Viewing and booking lab tests dynamically via `lab_test_view_model.dart`.
5. **SOS Emergency Feature:** Utilizing Supabase Edge Functions with an integrated communications API (e.g., Twilio) to dispatch SMS alerts to emergency contacts seamlessly from a dedicated interface.
6. **Push Notifications:** Deep integration with Firebase Cloud Messaging (FCM) to deliver instant updates on appointment status, reminders, and delivery tracking.
7. **Maps / Geolocation:** Google Maps integration (`map_screen.dart`, `geolocator`, `geocoding`) for locating nearby pharmacies, hospitals, and tracking orders.

## 4. Third-Party Integrations
- **Firebase:** Cloud Messaging implementation (auth keys mapped via Google Cloud console).
- **Supabase:** Used to invoke edge functions for specific server-side tasks without maintaining a dedicated backend infrastructure (like the SOS SMS feature).
- **Google Maps API:** Used for mapping and location services inside the app.
- **REST APIs:** Main communication method with the backend data layer (fetches using `http` package).

## 5. Security and Privacy
- Implementing secure JWT-based API authorization for all HTTP requests.
- Utilizing encrypted environment variables (e.g., `.env`) to manage API keys (FCM keys, Google Maps API key, Supabase Anonymous Key) to avoid leaking credentials to source control.

## 6. Deployment Infrastructure
- **iOS:** Built for deployment on the App Store via Xcode. Follows Apple Human Interface Guidelines. Needs configured capabilities for Maps and Push Notifications.
- **Android:** Automated Gradle builds (compatible with Java 25 / recent SDK implementations). Built into a shareable .APK / App Bundle for Play Store listing.
