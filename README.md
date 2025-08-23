# 🌍 Locora - Location-Based Weather & Safety App

[![Flutter](https://img.shields.io/badge/Flutter-3.5.3-blue.svg)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-3.5.3-blue.svg)](https://dart.dev/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS%20%7C%20Web%20%7C%20Desktop-lightgrey.svg)](https://flutter.dev/docs/deployment)

A modern Flutter application that provides location-based weather information, safety features, and location management with a beautiful, intuitive interface.

## 📱 Features

### 🌤️ Weather & Location
- **Real-time Weather Data**: Get current weather conditions for your location
- **Location Services**: GPS-based location tracking with permission handling
- **Saved Locations**: Save and manage multiple favorite locations
- **Weather Cards**: Beautiful, animated weather information display

### 🔐 Authentication & Security
- **Google Sign-In**: Secure authentication using Google OAuth
- **Firebase Integration**: Robust backend with Firestore database
- **User Profiles**: Personalized user experience with profile management
- **Data Privacy**: Secure handling of user data and location information

### 🎨 User Experience
- **Modern UI/UX**: Material Design 3 with beautiful animations
- **Responsive Design**: Works seamlessly across different screen sizes
- **Dark/Light Theme**: Adaptive theming based on system preferences
- **Smooth Navigation**: Bottom navigation with animated transitions
- **Loading Animations**: Lottie animations for enhanced user experience

### 📍 Location Management
- **Permission Handling**: Graceful location permission requests
- **Location Cards**: Visual representation of current and saved locations
- **Quick Actions**: Easy access to location-based features
- **Offline Support**: Basic functionality when offline

## 🔒 Security Status

**⚠️ IMPORTANT SECURITY NOTICE**

This repository contains sensitive configuration files that should NOT be committed to version control:

- ✅ `lib/ads/ads_config.dart` - Added to .gitignore
- ✅ `android/app/google-services.json` - Already in .gitignore  
- ✅ `android/app/locora-key.jks` - Added to .gitignore
- ✅ Firebase configuration files - Already in .gitignore

**Current Issues Found:**
- ❌ Weather API key hardcoded in `weather_card.dart` (line 38)
- ❌ Production AdMob IDs exposed in `ads_config.dart`

**Action Required:**
1. Remove hardcoded API keys from source code
2. Use environment variables or secure configuration
3. Review all files before committing

For complete security setup instructions, see [SECURITY.md](SECURITY.md).

## 🚀 Getting Started

### Prerequisites

- [Flutter](https://flutter.dev/docs/get-started/install) (3.5.3 or higher)
- [Dart](https://dart.dev/get-dart) (3.5.3 or higher)
- [Android Studio](https://developer.android.com/studio) or [VS Code](https://code.visualstudio.com/)
- [Firebase Account](https://firebase.google.com/) (for backend services)

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/TrinetraGuard/locora.git
   cd locora
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Firebase Setup**
   
   **For Android:**
   - Go to [Firebase Console](https://console.firebase.google.com/)
   - Create a new project or select existing one
   - Add Android app with package name: `com.caygnus.locora`
   - Download `google-services.json` and place it in `android/app/`
   
   **For iOS:**
   - Add iOS app in Firebase Console
   - Download `GoogleService-Info.plist` and place it in `ios/Runner/`
   
   **For Web:**
   - Add Web app in Firebase Console
   - Copy Firebase config to `lib/firebase_options.dart`

4. **Configure Firebase Services**
   - Enable Authentication (Google Sign-In)
   - Enable Firestore Database
   - Enable Storage (if needed)

5. **Security Configuration**
   
   **IMPORTANT**: Never commit sensitive files to version control!
   
   **AdMob Setup:**
   ```bash
   # Copy the template file
   cp lib/ads/ads_config.template.dart lib/ads/ads_config.dart
   # Edit lib/ads/ads_config.dart with your actual ad unit IDs
   ```
   
   **Weather API Setup:**
   - Get your OpenWeatherMap API key
   - Use environment variables or secure configuration
   - Never hardcode API keys in source code
   
   **For detailed security instructions, see [SECURITY.md](SECURITY.md)**

6. **Run the app**
   ```bash
   flutter run
   ```

### Build for Production

**Android APK:**
```bash
flutter build apk --release
```

**Android App Bundle:**
```bash
flutter build appbundle --release
```

**iOS:**
```bash
flutter build ios --release
```

## 🏗️ Project Structure

```
lib/
├── auth/                    # Authentication related files
│   └── auth_page.dart
├── screens/                 # Main app screens
│   ├── home_screen.dart     # Home screen with weather and location
│   ├── profile_screen.dart  # User profile management
│   ├── saved_locations_screen.dart  # Saved locations management
│   ├── location_permission_screen.dart  # Location permission handling
│   └── widgets/             # Screen-specific widgets
│       ├── greeting_section.dart
│       ├── location_card.dart
│       ├── quick_actions.dart
│       ├── saved_locations_section.dart
│       └── weather_card.dart
├── splash/                  # Splash screen
│   └── splash_screen.dart
├── widgets/                 # Reusable widgets
│   ├── consistent_app_bar.dart
│   └── navbar.dart
└── main.dart               # App entry point
```

## 🛠️ Dependencies

### Core Dependencies
- **flutter**: UI framework
- **firebase_core**: Firebase initialization
- **firebase_auth**: User authentication
- **cloud_firestore**: Database operations
- **firebase_storage**: File storage

### Location & Weather
- **geolocator**: Location services
- **geocoding**: Address geocoding
- **http**: API requests for weather data

### UI & UX
- **google_fonts**: Custom typography
- **lottie**: Animated assets
- **animated_notch_bottom_bar**: Bottom navigation
- **animated_text_kit**: Text animations

### Utilities
- **shared_preferences**: Local data storage
- **connectivity_plus**: Network connectivity
- **url_launcher**: External link handling
- **share_plus**: Content sharing
- **intl**: Internationalization

## 🔧 Configuration

### Firebase Configuration
1. Enable Google Sign-In in Firebase Console
2. Configure Firestore security rules
3. Set up Firebase Storage rules (if needed)

### Weather API
The app uses a weather API for current conditions. You'll need to:
1. Sign up for a weather API service
2. Add your API key to the configuration
3. Update the weather fetching logic in `weather_card.dart`

### Location Permissions
The app handles location permissions gracefully:
- Requests location permission on first launch
- Provides fallback for denied permissions
- Handles permission changes during runtime

## 🤝 Contributing

We welcome contributions! Please follow these steps:

1. **Fork the repository**
2. **Create a feature branch**
   ```bash
   git checkout -b feature/amazing-feature
   ```
3. **Make your changes**
4. **Add tests** (if applicable)
5. **Commit your changes**
   ```bash
   git commit -m 'Add amazing feature'
   ```
6. **Push to the branch**
   ```bash
   git push origin feature/amazing-feature
   ```
7. **Open a Pull Request**

### Development Guidelines

- Follow [Dart Style Guide](https://dart.dev/guides/language/effective-dart/style)
- Use meaningful commit messages
- Add comments for complex logic
- Write tests for new features
- Update documentation when needed

### Code Style
- Use `flutter_lints` for code quality
- Follow Material Design guidelines
- Maintain consistent naming conventions
- Use proper error handling

## 📱 Screenshots

[Add screenshots of your app here]

## 🚨 Security

### Important Security Notes
- **Never commit API keys or secrets** to version control
- **Use environment variables** for sensitive configuration
- **Follow Firebase security best practices**
- **Implement proper data validation**
- **Use HTTPS for all network requests**

### Firebase Security Rules
Ensure your Firestore security rules are properly configured:
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- [Flutter Team](https://flutter.dev/) for the amazing framework
- [Firebase](https://firebase.google.com/) for backend services
- [Material Design](https://material.io/) for design guidelines
- [Lottie](https://lottiefiles.com/) for animations
- All contributors and supporters

## 📞 Support

If you encounter any issues or have questions:

1. **Check existing issues** in the GitHub repository
2. **Create a new issue** with detailed information
3. **Join our community** discussions
4. **Read the documentation** thoroughly

## 🔄 Version History

- **v1.0.0** - Initial release with core features
  - Weather integration
  - Location services
  - User authentication
  - Basic UI/UX

## 📈 Roadmap

- [ ] Dark mode support
- [ ] Offline weather data caching
- [ ] Push notifications
- [ ] Weather alerts
- [ ] Location sharing
- [ ] Multiple language support
- [ ] Advanced weather forecasts
- [ ] Social features

---

**Made with ❤️ by the Locora Team**

For more information, visit our [website](https://locora.app) or follow us on [Twitter](https://twitter.com/locora_app).
