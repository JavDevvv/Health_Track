# HealthTrack

**HealthTrack** is a mobile health monitoring application that enables users to track health metrics such as blood pressure and glucose levels. It supports patient self-monitoring as well as responsible users (family members or healthcare providers) monitoring patient data.

The project consists of two main components:

1. **Backend:** Node.js API server with MySQL database.
2. **Frontend:** Flutter mobile application.

## Project Overview

HealthTrack allows users to:

- Register and log in as a patient or responsible user.
- Record and track health metrics (blood pressure, glucose).
- View patient data if authorized.
- Receive notifications for abnormal readings.

The backend and frontend run independently and communicate via API requests.

---

## Features

- User Registration & Authentication (JWT)
- Role-Based Access: Patient or Responsible user
- Health Metrics Recording: Blood pressure, glucose
- Notifications for abnormal metrics
- Profile Editing
- Secure RESTful API

---

## Technology Stack

- **Frontend:** Flutter
- **Backend:** Node.js, Express.js
- **Database:** MySQL
- **Authentication:** JWT
- **Notifications:** Email via NodeMailer / EmailJS
- **State Management:** Provider / Riverpod (if used)

---

## System Requirements

- Node.js >= 18.x
- npm >= 9.x
- MySQL >= 8.x
- Flutter >= 3.x
- Android Studio / Xcode for mobile testing
- Postman (optional)

---

## Installation & Setup

### Backend

1. Extract the `health_track_backend_server_run` folder.
2. Navigate to the folder in a terminal:
3. Install dependencies:
   ```bash
   npm install
   ```
4. Create a `.env` file (already included in your folder) with the following:

   ```env
   EMAIL_SERVICE=gmail
   EMAIL_USERNAME=your_email@gmail.com
   EMAIL_PASSWORD=your_email_password
   EMAIL_FROM=your_email@gmail.com
   RESET_TOKEN_EXPIRES=3600000
   RESET_URL_PREFIX=yourapp://reset
   JWT_SECRET=your_strong_secret_key
   DB_HOST=localhost
   DB_USER=root
   DB_PASSWORD=your_db_password
   DB_NAME=healthtrack
   ```

5. Initialize the database using MySQL and import `htrak.sql`:

   ```sql
   CREATE DATABASE healthtrack;
   USE healthtrack;
   SOURCE path/to/htrak.sql;
   ```

---

### Flutter Frontend

1. Navigate to the Flutter project root:
2. Install Flutter dependencies:

   ```bash
   flutter pub get
   ```

3. Update the API base URL in `lib/config.dart` to point to your backend:

   ```dart
   const String baseUrl = "http://localhost";
   ```

4. Run the Flutter app:

---

## Running the Project

1. **Backend:** Open a terminal inside `health_track_backend_server_run` and run:

   ```bash
   npm run dev
   ```

   The backend will be available at `http://localhost`.

2. **Frontend:** Open a separate terminal in the Flutter project folder and run the android simulator

   The app will connect to the backend API for all functionalities.

> ⚠️ **Important:** Both backend and frontend must be running in separate terminals to ensure proper communication.

---
