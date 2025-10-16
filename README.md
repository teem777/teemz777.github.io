# Scan App

A Flutter application that demonstrates the integration of Firebase, Image Picker, and Shared Preferences.

## Features

- **Image Picker**: Select images from camera or gallery
- **Shared Preferences**: Save and load text data locally
- **Firebase Integration**: Ready for Firebase services (Authentication, Firestore, Storage)

## Dependencies

This project uses the following main dependencies:

- `firebase_core`: ^3.6.0 - Firebase core functionality
- `firebase_auth`: ^5.3.3 - Firebase Authentication
- `cloud_firestore`: ^5.5.0 - Cloud Firestore database
- `firebase_storage`: ^12.3.3 - Firebase Storage
- `image_picker`: ^1.1.2 - Image selection from camera/gallery
- `shared_preferences`: ^2.3.3 - Local data storage

## Getting Started

### Prerequisites

- Flutter SDK (latest stable version)
- Dart SDK
- Android Studio / VS Code
- Firebase project (for full functionality)

### Installation

1. Clone the repository or navigate to the project directory
2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Run the application:
   ```bash
   flutter run
   ```

## Firebase Setup

To use Firebase features, you need to:

1. Create a Firebase project at [Firebase Console](https://console.firebase.google.com/)
2. Add your Android/iOS app to the Firebase project
3. Download the configuration files:
   - `google-services.json` for Android (place in `android/app/`)
   - `GoogleService-Info.plist` for iOS (place in `ios/Runner/`)

4. Enable the services you want to use:
   - Authentication
   - Firestore Database
   - Storage

## Project Structure

```
lib/
├── main.dart          # Main application entry point
└── README.md          # This file
```

## Usage

### Image Picker
- Tap the "Pick Image" button
- Choose between Camera or Gallery
- Selected image will be displayed in the app

### Shared Preferences
- Enter text in the text field
- Tap "Save Text" to store it locally
- The saved text will persist between app sessions
- Use "Clear" to remove saved text

### Firebase Status
- Shows Firebase initialization status
- Green indicator when Firebase is properly initialized

## Platform Support

This app supports:
- Android
- iOS
- Web (with limitations for camera access)

## Permissions

The app requires the following permissions:

### Android (`android/app/src/main/AndroidManifest.xml`)
```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />
```

### iOS (`ios/Runner/Info.plist`)
```xml
<key>NSCameraUsageDescription</key>
<string>This app needs camera access to take photos</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>This app needs photo library access to select images</string>
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## License

This project is open source and available under the [MIT License](LICENSE).

## Support

For support and questions, please open an issue in the repository.
