# Security Guide for Locora

This document outlines security best practices and files that should never be committed to version control.

## 🚨 Critical Security Files (NEVER COMMIT)

### Firebase Configuration Files
- `android/app/google-services.json` - Contains Firebase project credentials
- `ios/Runner/GoogleService-Info.plist` - iOS Firebase configuration
- `lib/firebase_options.dart` - Generated Firebase options

### API Keys and Secrets
- `lib/ads/ads_config.dart` - Contains production AdMob ad unit IDs
- `lib/config/app_config.dart` - Contains API keys and sensitive configuration
- Any file with hardcoded API keys or secrets

### Android Signing Files
- `android/app/locora-key.jks` - App signing keystore
- `android/key.properties` - Keystore configuration
- `*.keystore` - Any keystore files

### Environment Files
- `.env` - Environment variables
- `secrets.json` - Secret configuration
- `credentials.json` - Service account credentials

## 🔧 Secure Configuration Setup

### 1. Firebase Setup
1. Download `google-services.json` from Firebase Console
2. Place it in `android/app/` (already in .gitignore)
3. Download `GoogleService-Info.plist` for iOS
4. Place it in `ios/Runner/` (already in .gitignore)

### 2. AdMob Configuration
1. Copy `lib/ads/ads_config.template.dart` to `lib/ads/ads_config.dart`
2. Replace placeholder values with your actual ad unit IDs
3. Set `isTestMode = false` for production

### 3. Weather API Configuration
1. Get your OpenWeatherMap API key
2. Use environment variables or secure configuration
3. Never hardcode API keys in source code

### 4. Android Signing
1. Generate a keystore file for app signing
2. Create `android/key.properties` with keystore details
3. Both files are already in .gitignore

## 🛡️ Security Best Practices

### Environment Variables
Use environment variables for sensitive data:
```bash
# For development
export WEATHER_API_KEY="your_api_key_here"
export AD_TEST_MODE="true"

# For production builds
flutter build apk --dart-define=WEATHER_API_KEY=your_key --dart-define=AD_TEST_MODE=false
```

### Code Review Checklist
- [ ] No hardcoded API keys
- [ ] No Firebase credentials in source
- [ ] No keystore files committed
- [ ] No production ad unit IDs in test mode
- [ ] All sensitive files in .gitignore

### Pre-commit Checks
Run these commands before committing:
```bash
# Check for hardcoded API keys
grep -r "AIzaSy" lib/ || echo "No hardcoded API keys found"
grep -r "ca-app-pub-" lib/ | grep -v "3940256099942544" || echo "No production ad IDs found"

# Check for sensitive files
git status --ignored
```

## 🔍 Monitoring and Alerts

### GitHub Security Features
- Enable Dependabot alerts
- Enable secret scanning
- Enable code scanning
- Regular security audits

### Continuous Integration
- Add security checks to CI/CD pipeline
- Scan for secrets in pull requests
- Validate .gitignore coverage

## 📞 Security Contacts

If you discover a security vulnerability:
1. **DO NOT** create a public issue
2. Contact the maintainers privately
3. Provide detailed reproduction steps
4. Allow time for investigation and fix

## 🔄 Regular Security Maintenance

### Monthly Tasks
- [ ] Review and rotate API keys
- [ ] Update dependencies for security patches
- [ ] Audit Firebase security rules
- [ ] Review access permissions

### Quarterly Tasks
- [ ] Security dependency audit
- [ ] Code security review
- [ ] Update security documentation
- [ ] Review and update .gitignore

## 📚 Additional Resources

- [Flutter Security Best Practices](https://flutter.dev/docs/deployment/security)
- [Firebase Security Rules](https://firebase.google.com/docs/rules)
- [AdMob Security Guidelines](https://support.google.com/admob/answer/6129563)
- [GitHub Security Features](https://docs.github.com/en/github/managing-security-vulnerabilities)

---

**Remember**: Security is everyone's responsibility. When in doubt, err on the side of caution and don't commit sensitive information.
