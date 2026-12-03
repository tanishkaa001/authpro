#### **# AuthPro**



AuthPro is a Flutter application implementing user authentication and account management using Firebase Authentication and Cloud Firestore. It supports multiple sign-in methods, user profile management, account linking and role-based access control.



**## Features**



\- Email and password authentication

\- Google Sign-In

\- Phone number authentication using OTP

\- Email verification and password reset

\- User profile management

\- Authentication provider linking and unlinking

\- Role-based access control (User/Admin)

\- Real-time user management dashboard for admins

\- User re-authentication for sensitive operations

\- Account deletion

\- Persistent login sessions

\- Firebase error handling



**## Authentication Methods**



| Method | Description |

|---|---|

| Email \& Password | User registration and login with email verification |

| Google | Authentication using a Google account |

| Phone | Mobile number authentication using SMS OTP |



**## Application Modules**



**### Authentication**



Handles user registration, login, email verification, password recovery, Google Sign-In and phone OTP verification using Firebase Authentication.



**### User Dashboard**



Displays user information, email verification status, linked authentication providers and account role.



**### Profile Management**



\- Update display name

\- Change email address

\- Change password

\- Link and unlink authentication providers

\- Delete user account



**### Admin Panel**



Provides a real-time list of registered user profiles stored in Cloud Firestore. Admin access is managed through Firebase custom claims, with database access controlled by Firestore security rules.



**## Security**



\- Firebase Authentication for identity management.

\- Re-authentication for sensitive account operations.

\- Email verification for email address changes.

\- Role-based access using Firebase custom claims.

\- Prevention of unlinking the last authentication provider.

\- Firestore security rules required for database access control.



**## Tech Stack**



| Technology | Purpose |

|---|---|

| Flutter | Application development |

| Dart | Programming language |

| Firebase Authentication | User authentication |

| Cloud Firestore | User profile storage |

| Google Sign-In | Google authentication |

| Material 3 | User interface |



**## Database Structure**



User profiles are stored in the `users` collection in Cloud Firestore, with the Firebase UID as the document ID.



&#x20;   users/

&#x20;   └── {uid}/

&#x20;       ├── uid

&#x20;       ├── name

&#x20;       ├── email

&#x20;       ├── phone

&#x20;       ├── providers

&#x20;       ├── createdAt

&#x20;       └── lastLogin



**## Project Structure**



&#x20;   lib/

&#x20;   ├── main.dart

&#x20;   ├── firebase\_options.dart

&#x20;   ├── utils.dart

&#x20;   ├── services/

&#x20;   │   └── auth\_service.dart

&#x20;   └── screens/

&#x20;       ├── login\_screen.dart

&#x20;       ├── phone\_screen.dart

&#x20;       ├── home\_screen.dart

&#x20;       ├── profile\_screen.dart

&#x20;       └── admin\_screen.dart



**## Getting Started**



**### Prerequisites**



\- Flutter SDK

\- Firebase project

\- Firebase CLI

\- FlutterFire CLI



**### Firebase Configuration**



1\. Create a project in the Firebase Console.

2\. Enable Email/Password, Google and Phone authentication.

3\. Create a Cloud Firestore database.

4\. Configure the required Firestore security rules.

5\. Configure Firebase with the Flutter application:



&#x20;      flutterfire configure



**### Installation**



Install the project dependencies:



&#x20;   flutter pub get



Run the application:



&#x20;   flutter run



**### Android Build**



Generate a release APK:



&#x20;   flutter build apk --release



**## Platform Support**



The project includes Flutter platform configurations for Android, iOS, Web, Windows, macOS and Linux. Authentication provider availability depends on the platform and Firebase configuration.



**## Project Objective**



To implement a centralized authentication system with multiple sign-in providers, user account management, cloud database integration and role-based access control using Flutter and Firebase.

