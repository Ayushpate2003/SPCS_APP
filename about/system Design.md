# System Design

## 1. High-Level Architecture
The Healthcare Application is a mobile-first platform implementing a client-server paradigm. It facilitates cross-platform mobile functionality via a Flutter frontend while delegating critical business logic to decentralized backend services (Node.js/Supabase Edge Functions) and external service integrations.

## 2. Component Diagram
```text
[ Mobile Application (Flutter) ]
        |
        +-- (Provider State Management) -> [ ViewModels ]
                                                |
        +-----------------------+---------------+-----------------+
        |                       |                                 |
 [ Supabase Backend ]   [ REST APIs (Node.js/External) ]     [ Custom Firebase ]
  (DB & Edge Functions)  (Doctors, Labs, Appointments)         (FCM Notifications)
        |                       |                                 |
        v                       v                                 v
[ Postgres DB ]        [ Doctor/Pharmacy DB ]           [ Apple APNs & Android FCM ]
[ Triggers/SOS SMS]    [ Transaction Processing ]
```

## 3. Communication Protocols
- **Client to REST APIs:** Over HTTPS (port 443). JSON payload models mapped locally to strict Dart models (`model/`). Using standard `http` packages.
- **Client to Supabase:** via `supabase_flutter` utilizing WebSockets for real-time db observation (where necessary) and standard POST requests for Edge execution (e.g. SOS feature).
- **Push Notifications:** Downstream Firebase Cloud Messaging configurations trigger background OS capabilities natively.

## 4. Key Sub-Systems

### 4.1. Mobile Application Framework (Frontend)
- **UI Components:** Reusable design-system tokens (`theme/light_color.dart`), complex interactive pages (`pages/`).
- **Data Hydration:** Pages observe `ChangeNotifier` updates triggered asynchronously by services.
- **Local Cache Strategy:** Stores JWT sessions and last-known data subsets locally using `shared_preferences` for performance and resilience.

### 4.2. E-Commerce & Transaction System
- Processes internal shopping cart entities tied to memory.
- Interacts securely with external REST payment processing or localized purchase validation forms. Emphasizes strict constraints on medication/sub-service delivery selections (`checkout_page.dart`).

### 4.3. Emergency Response (SOS Feature)
- A highly-available critical path explicitly avoiding typical API congestion.
- Invokes a minimal overhead Supabase Edge Function that formats and dispatches SMS payloads relying entirely on scalable cloud compute functions via specialized API providers like Twilio.

### 4.4. Push Notification Processing (FCM Integrations)
- Integrates Google Cloud Messaging API (Legacy/V1) credentials bounded specifically strictly to package and bundle IDs.
- Responsible for awakening the app process for background data syncing, delivering medical alerts or confirming booking states.

## 5. Security & Availability
- Relies on distributed infrastructure provided by comprehensive cloud solutions (Firebase, Supabase Postgres).
- Mobile application executes obfuscated logic using standardized Flutter `build --release` strategies (compiled to machine code via AOT) protecting proprietary app structures.
- Sensitive environment configurations isolated in deployment mechanisms rather than raw client codebase inclusions.
