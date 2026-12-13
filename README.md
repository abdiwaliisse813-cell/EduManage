# EduManage – Student Management System

**EduManage** is a responsive Student Management System developed using Flutter and Firebase. It helps administrators manage student records, teacher information, attendance, and academic results through a simple and user-friendly interface.

## Live Website

https://edumanage-d8746.web.app

## GitHub Repository

https://github.com/abdiwaliisse813-cell/EduManage

## Main Features

- **Administrator Authentication:** Secure administrator login using Firebase Authentication.
- **Dashboard:** Overview of the student management system.
- **Student Management:** Add, view, update, and delete student records.
- **Teacher Management:** Manage teacher information.
- **Attendance Management:** Record and manage student attendance.
- **Results Management:** Add and manage student academic results.
- **Cloud Database:** Store and retrieve records using Firebase Cloud Firestore.
- **Responsive Design:** Supports Web and Android platforms.

## Technologies Used

- Flutter
- Dart
- Firebase Authentication
- Cloud Firestore
- Firebase Hosting
- Git and GitHub

## Project Structure

```text
lib/
├── main.dart
├── firebase_options.dart
├── models/
│   └── records.dart
├── screens/
│   ├── login_screen.dart
│   ├── dashboard_screen.dart
│   └── management_screen.dart
├── services/
│   └── edu_repository.dart
└── widgets/
    └── common_widgets.dart
```

## Run the Project Locally

Make sure Flutter and the required development tools are installed.

1. Clone the repository:

```bash
git clone https://github.com/abdiwaliisse813-cell/EduManage.git
```

2. Open the project directory:

```bash
cd EduManage
```

3. Install dependencies:

```bash
flutter pub get
```

4. Run the application:

```bash
flutter run -d chrome
```

Firebase configuration is required to connect the application to the EduManage Firebase project.

## Testing and Code Analysis

Run the following commands:

```bash
flutter analyze
flutter test
```

## Deployment

The web application is deployed using Firebase Hosting.

**Live URL:** https://edumanage-d8746.web.app

## Project Purpose

This project was developed as a Flutter and Firebase academic project to demonstrate application development, authentication, cloud database integration, version control using GitHub, and web deployment.

---

**Project Name:** EduManage  
**Project Type:** Student Management System  
**Platforms:** Web and Android