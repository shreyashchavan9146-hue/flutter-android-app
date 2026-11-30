# 🚐  Tours & Travels

### Smart Travel & Vehicle Management System

A modern **Flutter + Firebase** application developed for **Chavan Tours & Travels** to manage vehicles, drivers, bookings, trips, diesel expenses, maintenance, and customer communication from a centralized platform.

---

## 📱 Project Overview

**Chavan Tours & Travels** is a travel-business management application designed to simplify day-to-day travel operations.

The system helps manage:

- 🚐 Vehicles
- 👨‍✈️ Drivers
- 📅 Customer Bookings
- 🛣️ Trip Details
- ⛽ Diesel / Fuel Records
- 🔧 Vehicle Maintenance
- 📱 WhatsApp Customer Communication
- ⭐ Google Review Requests
- 🔐 Firebase Authentication
- ☁️ Cloud Firestore Data Management

The application is designed with a simple and user-friendly interface so that travel operators can manage their business efficiently.

---

## ✨ Key Features

### 🔐 Authentication

- Firebase Authentication
- Mobile number login
- OTP-based verification
- Secure user access

### 🚐 Vehicle Management

- Add vehicles
- View vehicle details
- Manage vehicle information
- Track vehicle usage
- Maintain vehicle records

### 👨‍✈️ Driver Management

- Add driver details
- Driver name
- Mobile number
- License number
- Address
- Driver records stored in Firebase

### 📅 Booking Management

- Create customer bookings
- Store booking information
- Manage trip details
- Track booking status
- Maintain customer information

### 🛣️ Trip Management

- Record trip details
- Track vehicle usage
- Record departure and return information
- Maintain trip-related data

### ⛽ Diesel Management

- Record diesel quantity
- Record diesel amount
- Track fuel expenses
- Maintain vehicle fuel history

### 🔧 Maintenance Management

- Record vehicle maintenance
- Maintenance date
- Work/service details
- Maintenance cost
- Maintain service history

### 📱 WhatsApp Automation

The application supports customer communication through WhatsApp.

After completion of a trip, a customer message can be prepared/sent for:

- Trip completion
- Thank-you communication
- Customer follow-up
- Google review request

### ⭐ Google Review

After a completed trip, customers can be directed toward the **Chavan Tours & Travels Google review page**.

This helps improve customer engagement and online visibility.

---

# 🖼️ Application Screenshots

## 🔐 Login Screen

![Login Screen](screenshots/login.png)

---

## 📊 Dashboard

![Dashboard](screenshots/dashboard.png)

---

## 🚐 Vehicle Management

![Vehicles](screenshots/vehicles.png)

---

## 👨‍✈️ Driver Management

![Drivers](screenshots/drivers.png)

---

## 📅 Booking Management

![Bookings](screenshots/bookings.png)

---

## ⛽ Diesel Management

![Diesel](screenshots/diesel.png)

---

## 🔧 Maintenance Management

![Maintenance](screenshots/maintenance.png)

---

## 📱 Trip End WhatsApp Message

![Trip End WhatsApp](screenshots/trip_end_whatsapp.png)

---

# 🛠️ Technology Stack

| Technology | Usage |
|---|---|
| Flutter | Mobile/Web application development |
| Dart | Programming language |
| Firebase Authentication | User authentication |
| Cloud Firestore | Database |
| Firebase Core | Firebase integration |
| Material 3 | UI design |
| Android | Mobile application |
| Web | Dashboard/Web support |
| VS Code | Development environment |
| Git & GitHub | Version control |

---

# 🏗️ Application Architecture

```text
User
 │
 ▼
Flutter Application
 │
 ├── Login / Authentication
 │
 ├── Dashboard
 │
 ├── Vehicle Management
 │
 ├── Driver Management
 │
 ├── Booking Management
 │
 ├── Trip Management
 │
 ├── Diesel Management
 │
 ├── Maintenance Management
 │
 └── Customer Communication
          │
          ├── WhatsApp
          └── Google Review
          
              │
              ▼
        Firebase Services
              │
              ├── Firebase Authentication
              │
              └── Cloud Firestore
```

---

# 📂 Project Structure

```text
chavan_travels/
│
├── android/
│
├── ios/
│
├── web/
│
├── windows/
│
├── lib/
│   ├── main.dart
│   ├── firebase_options.dart
│   │
│   ├── login_page.dart
│   ├── dashboard_page.dart
│   ├── vehicle_page.dart
│   ├── vehicle_list_page.dart
│   ├── driver_page.dart
│   ├── booking_page.dart
│   ├── diesel_page.dart
│   └── maintenance_page.dart
│
├── screenshots/
│   ├── login.png
│   ├── dashboard.png
│   ├── vehicles.png
│   ├── drivers.png
│   ├── bookings.png
│   ├── diesel.png
│   ├── maintenance.png
│   └── trip_end_whatsapp.png
│
├── assets/
│   └── logo.png
│
├── pubspec.yaml
├── README.md
├── LICENSE
└── .gitignore
```

---

# 🔥 Firebase Integration

The application uses Firebase for backend services.

### Firebase Services Used

```text
Firebase
│
├── Firebase Authentication
│      └── Phone / OTP Login
│
└── Cloud Firestore
       ├── Drivers
       ├── Vehicles
       ├── Bookings
       ├── Diesel Records
       └── Maintenance Records
```

---

# 📊 Main Firestore Collections

The application uses collections such as:

```text
drivers
vehicles
bookings
diesel
maintenance
```

Example driver record:

```text
Driver
│
├── name
├── phone
├── licenseNumber
├── address
└── createdAt
```

---

# 🚀 Getting Started

## 1. Clone the Repository

```bash
git clone https://github.com/YOUR_USERNAME/chavan_travels.git
```

Move into the project:

```bash
cd chavan_travels
```

---

## 2. Install Flutter Dependencies

```bash
flutter pub get
```

---

## 3. Check Flutter Installation

```bash
flutter doctor
```

---

## 4. Configure Firebase

Create/configure your Firebase project and connect it with the Flutter application.

The project uses:

```text
Firebase Core
Firebase Authentication
Cloud Firestore
```

---

## 5. Run the Application

For Chrome:

```bash
flutter run -d chrome
```

For Windows:

```bash
flutter run -d windows
```

For Android:

```bash
flutter run
```

---

# 📱 Supported Platforms

The project is configured for multiple platforms:

- 🤖 Android
- 🌐 Web
- 🪟 Windows
- 🍎 iOS
- 💻 macOS

Platform availability may depend on the local Flutter/Firebase configuration.

---

# 🔄 Application Workflow

```text
Login
  │
  ▼
Dashboard
  │
  ├── Vehicles
  │
  ├── Drivers
  │
  ├── Bookings
  │
  ├── Trips
  │
  ├── Diesel
  │
  └── Maintenance
          │
          ▼
      Trip Completed
          │
          ▼
   Customer Communication
          │
          ├── WhatsApp Message
          │
          └── Google Review Request
```

---

# 💼 Business Benefits

The application is designed to help travel businesses:

### ✅ Reduce Manual Work

Centralized digital records reduce dependence on notebooks and manual tracking.

### ✅ Manage Vehicles

Vehicle-related information can be maintained in one application.

### ✅ Track Expenses

Diesel and maintenance expenses can be recorded for better monitoring.

### ✅ Manage Drivers

Driver information can be stored and accessed easily.

### ✅ Manage Bookings

Customer booking and trip information can be organized digitally.

### ✅ Improve Customer Communication

Post-trip WhatsApp communication and review requests can improve customer engagement.

---

# 🎯 Project Objective

The main objective of this project is to develop a **simple, centralized and scalable travel-business management system** that can help travel operators manage daily operations digitally.

---

# 🔮 Future Enhancements

The project can be extended with additional features such as:

- 📈 Business analytics dashboard
- 💰
