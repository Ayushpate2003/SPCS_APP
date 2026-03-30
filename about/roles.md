# Project Roles and Page Structure

This document outlines the different user roles in the Healthcare App and their respective access permissions and navigation structures.

## Roles Overview

| Role | Description | Core Responsibilities |
| :--- | :--- | :--- |
| **Patient** | The primary user of the app. | Booking appointments, managing health records, and ordering from the e-shop. |
| **Doctor** | Healthcare professional. | Managing patient appointments, viewing schedules, and consulting. |
| **Delivery** | Logistical support. | Handling delivery requests for medicines and health products. |

---

## Role-Based Page Structure

### 1. Patient Role
The patient interface is focused on service discovery and personal health management.
- **Entry Point**: `lib/src/pages/user/home_Page.dart`
- **Key Modules**:
    - **Appointment Booking**: `lib/src/pages/detail_page.dart`
    - **Consultation**: `lib/src/pages/doctor_consultant_page.dart`
    - **E-Shop**: `lib/src/pages/eshop/eshop_home_page.dart`
    - **Cart & Checkout**: `lib/src/pages/eshop/eshop_cart_screen.dart`, `lib/src/pages/purchase_detail_screen.dart`

### 2. Doctor Role
The doctor interface is a management dashboard for handling consultations.
- **Entry Point**: `lib/src/pages/doctor/doctor_home_Page.dart`
- **Key Modules**:
    - **Appointment Management**: View and update scheduled appointments.
    - **Schedules**: Manage availability for patient bookings.

### 3. Delivery Role
The delivery interface is a simplified task-based dashboard.
- **Entry Point**: `lib/src/pages/delivery/delivery_page.dart`
- **Key Modules**:
    - **Request List**: View active delivery requests.
    - **Task Details**: View delivery destination and items.

---

## Authentication Flow (Current)

Currently, the application uses a legacy system where:
1. The user logs in via `LoginPage`.
2. A `GET` request is sent to a remote ASP.NET backend with plain-text credentials.
3. Upon success, the `role` is stored in `SharedPreferences`.
4. The app redirects based on a conditional check:
   ```dart
   if (role == "Patient") {
     navigate(PatientHome());
   } else if (role == "Doctor") {
     navigate(DoctorHome());
   } else if (role == "Delivery") {
     navigate(DeliveryPage());
   }
   ```

## Proposed JWT & Supabase Architecture

Transitioning to **Supabase + JWT** is highly recommended for security and scalability:

### Benefits:
- **JWT Authentication**: Secure, stateless authentication using JSON Web Tokens.
- **Row Level Security (RLS)**: Protect database records so users can only access their own data.
- **User Metadata**: Store the `role` directly in the JWT claims or Supabase user metadata for tamper-proof role management.
- **Modern Backend**: Replace legacy `.asmx` services with a proper PostgreSQL database.

### Implementation Checklist:
- [ ] Initialize Supabase Flutter SDK.
- [ ] Migrate users from legacy DB to Supabase Auth.
- [ ] Implement `AuthViewModel` using `supabase_flutter`.
- [ ] Use a `Middleware` or a `Wrapper` widget to handle conditional routing based on the authenticated user's role metadata.
