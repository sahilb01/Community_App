# Community App

An admin-only community management app built with **Flutter** and **Firebase**.

## Features
- View community members across different cities
- Admin-only access to:
  - Add members
  - Delete members
  - Manage committee and president lists
  - Create and manage samity/groups
- Designed for community support, donations, and helping people in need

## Authentication
- Uses **Firebase Authentication**
- No public sign-up or password recovery
- Only authorized admin accounts can access write operations

## Backend
- Firebase Firestore for data storage
- Firebase rules enforce admin-only read/write access

## Setup
1. Clone the repository
2. Create your own Firebase project
3. Configure Firebase for Flutter (Android / iOS / Web)
4. Add your Firebase configuration files
5. Run the app:
   ```bash
   flutter pub get
   flutter run
