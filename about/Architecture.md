# System Architecture

## 1. Overview
The Healthcare Application is built using the **Flutter** framework to provide a cross-platform mobile experience (iOS and Android). The application follows the **Model-View-ViewModel (MVVM)** architectural pattern. This pattern separates the user interface (View), the business and presentation logic (ViewModel), and the data structure (Model), resulting in a modular, testable, and maintainable codebase.

## 2. Architectural Pattern: MVVM (Model-View-ViewModel)

### 2.1. Model
The `Model` represents the data structures and business entities of the application (e.g., User, Doctor, Appointment, LabTest, Medication). It encapsulates the data schema and often corresponds directly to the payload format derived from REST API responses or Supabase queries.

### 2.2. View
The `View` consists of Flutter widgets responsible for rendering the UI. The Views are purely declarative and react to state changes provided by the ViewModels.
- **Pages/Screens:** Form the main navigation nodes (e.g., `home_page.dart`, `detail_page.dart`, `login_page.dart`).
- **Widgets:** Reusable UI components (buttons, cards, inputs).

### 2.3. ViewModel
The `ViewModel` acts as the intermediary between the View and the Model. It handles presentation logic, manages application state, and orchestrates data fetching from various service layers.
- We utilize the `provider` package to expose ViewModels to the widget tree and update the UI efficiently when data changes (via `ChangeNotifier`).
- Examples include `doctor_view_model.dart`, `lab_test_view_model.dart`.

## 3. Directory Structure
```text
lib/
├── main.dart              # Application entry point
└── src/
    ├── config/            # Application-wide configurations and constants
    ├── model/             # Data models and entities
    ├── pages/             # Main screens and UI flows
    │   ├── doctor/        # Doctor-specific screens
    │   ├── eshop/         # Pharmacy/E-shop screens
    │   └── user/          # User profile and settings
    ├── profile/           # Profile management logic
    ├── services/          # External services (API clients, Firebase, Supabase)
    ├── theme/             # Styling, colors, text styles, and themes
    ├── viewModel/         # ViewModels implementing presentation logic
    └── widgets/           # Global reusable UI components
```

## 4. Key Dependencies & Ecosystem
- **State Management:** `provider`
- **Networking:** `http` for REST APIs, `supabase_flutter` for Supabase edge functions/DB.
- **Location Services:** `geolocator`, `geocoding`, `google_maps_flutter`
- **UI Components:** `flutter_rating_bar`, `flutter_slidable`, `cached_network_image`, `convex_bottom_bar`
- **Notifications:** Firebase Cloud Messaging (FCM) integrations

## 5. Data Flow
1. **User Action:** The user interacts with the UI (e.g., clicks "Book Appointment").
2. **ViewModel Invocation:** The View calls a method on the injected ViewModel.
3. **Service Call:** The ViewModel calls the appropriate service repository (e.g., `ApiService` or `SupabaseService`) to perform network requests.
4. **State Update:** The ViewModel receives the data (Model), updates its internal state, and calls `notifyListeners()`.
5. **UI Rebuild:** The `Consumer` or `context.watch` in the View detects the change and rebuilds the relevant parts of the UI.
