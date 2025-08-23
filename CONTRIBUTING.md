# Contributing to Locora

Thank you for your interest in contributing to Locora! This document provides guidelines and information for contributors.

## 🤝 How to Contribute

### Types of Contributions

We welcome various types of contributions:

- **🐛 Bug Reports**: Report bugs and issues
- **✨ Feature Requests**: Suggest new features
- **📝 Documentation**: Improve documentation
- **💻 Code Contributions**: Submit code changes
- **🎨 UI/UX Improvements**: Design and user experience enhancements
- **🧪 Testing**: Write tests or improve test coverage
- **🌐 Translations**: Add or improve translations

### Before You Start

1. **Check existing issues** to avoid duplicates
2. **Read the documentation** thoroughly
3. **Set up your development environment**
4. **Familiarize yourself with the codebase**

## 🚀 Development Setup

### Prerequisites

- Flutter 3.5.3 or higher
- Dart 3.5.3 or higher
- Git
- IDE (VS Code, Android Studio, or IntelliJ)

### Local Development

1. **Fork the repository**
   ```bash
   git clone https://github.com/TrinetraGuard/locora.git
   cd locora
   ```

2. **Set up your development environment**
   ```bash
   flutter doctor
   flutter pub get
   ```

3. **Create a feature branch**
   ```bash
   git checkout -b feature/your-feature-name
   ```

4. **Make your changes**

5. **Test your changes**
   ```bash
   flutter test
   flutter analyze
   ```

6. **Commit your changes**
   ```bash
   git add .
   git commit -m "feat: add your feature description"
   ```

7. **Push to your fork**
   ```bash
   git push origin feature/your-feature-name
   ```

8. **Create a Pull Request**

## 📋 Pull Request Guidelines

### Before Submitting

- [ ] Code follows the project's style guidelines
- [ ] All tests pass
- [ ] Documentation is updated
- [ ] No linting errors
- [ ] Code is properly formatted

### Pull Request Template

Use this template when creating a PR:

```markdown
## Description
Brief description of the changes

## Type of Change
- [ ] Bug fix
- [ ] New feature
- [ ] Documentation update
- [ ] UI/UX improvement
- [ ] Performance improvement
- [ ] Refactoring

## Testing
- [ ] Unit tests added/updated
- [ ] Integration tests added/updated
- [ ] Manual testing completed

## Screenshots (if applicable)
Add screenshots for UI changes

## Checklist
- [ ] My code follows the style guidelines
- [ ] I have performed a self-review
- [ ] I have commented my code where necessary
- [ ] I have made corresponding changes to documentation
- [ ] My changes generate no new warnings
- [ ] I have added tests that prove my fix is effective
- [ ] New and existing unit tests pass locally
```

## 🎨 Code Style Guidelines

### Dart/Flutter Style

- Follow the [Dart Style Guide](https://dart.dev/guides/language/effective-dart/style)
- Use `flutter_lints` for code quality
- Maximum line length: 80 characters
- Use meaningful variable and function names
- Add comments for complex logic

### File Organization

```
lib/
├── auth/           # Authentication
├── screens/        # UI screens
├── widgets/        # Reusable widgets
├── models/         # Data models
├── services/       # Business logic
├── utils/          # Utility functions
└── constants/      # App constants
```

### Naming Conventions

- **Files**: Use snake_case (e.g., `user_profile.dart`)
- **Classes**: Use PascalCase (e.g., `UserProfile`)
- **Variables**: Use camelCase (e.g., `userName`)
- **Constants**: Use SCREAMING_SNAKE_CASE (e.g., `API_BASE_URL`)

### Code Examples

```dart
// Good
class UserService {
  static const String _baseUrl = 'https://api.example.com';
  
  Future<User> getUser(String userId) async {
    try {
      final response = await http.get('$_baseUrl/users/$userId');
      return User.fromJson(jsonDecode(response.body));
    } catch (e) {
      throw UserException('Failed to fetch user: $e');
    }
  }
}

// Bad
class userService {
  static const String baseUrl = 'https://api.example.com';
  
  Future getUser(String user_id) async {
    var response = await http.get('$baseUrl/users/$user_id');
    return User.fromJson(jsonDecode(response.body));
  }
}
```

## 🧪 Testing Guidelines

### Writing Tests

- Write unit tests for business logic
- Write widget tests for UI components
- Write integration tests for user flows
- Aim for at least 80% code coverage

### Test Structure

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:locora/services/user_service.dart';

void main() {
  group('UserService', () {
    late UserService userService;

    setUp(() {
      userService = UserService();
    });

    test('should return user when valid ID provided', () async {
      // Arrange
      const userId = '123';
      
      // Act
      final result = await userService.getUser(userId);
      
      // Assert
      expect(result, isA<User>());
      expect(result.id, equals(userId));
    });
  });
}
```

## 📝 Documentation Guidelines

### Code Documentation

- Add documentation comments for public APIs
- Use clear and concise language
- Include examples where helpful

```dart
/// Fetches user data from the API.
///
/// Returns a [User] object containing the user's information.
/// Throws a [UserException] if the user is not found or network error occurs.
///
/// Example:
/// ```dart
/// final user = await userService.getUser('123');
/// print(user.name);
/// ```
Future<User> getUser(String userId) async {
  // Implementation
}
```

### README Updates

- Update README.md when adding new features
- Include setup instructions for new dependencies
- Add screenshots for UI changes
- Update version information

## 🐛 Bug Reports

### Before Reporting

1. Check if the issue has already been reported
2. Try to reproduce the issue
3. Check if it's a configuration issue

### Bug Report Template

```markdown
## Bug Description
Clear description of the bug

## Steps to Reproduce
1. Go to '...'
2. Click on '...'
3. Scroll down to '...'
4. See error

## Expected Behavior
What you expected to happen

## Actual Behavior
What actually happened

## Environment
- OS: [e.g. iOS, Android, Windows]
- Flutter Version: [e.g. 3.5.3]
- Device: [e.g. iPhone 14, Samsung Galaxy S21]

## Additional Information
Screenshots, logs, or other relevant information
```

## ✨ Feature Requests

### Before Requesting

1. Check if the feature already exists
2. Consider if it aligns with the project's goals
3. Think about implementation complexity

### Feature Request Template

```markdown
## Feature Description
Clear description of the feature

## Use Case
Why this feature would be useful

## Proposed Implementation
How you think it could be implemented

## Alternatives Considered
Other approaches you considered

## Additional Information
Any other relevant information
```

## 🔒 Security

### Security Guidelines

- Never commit sensitive information (API keys, passwords)
- Use environment variables for configuration
- Follow secure coding practices
- Report security vulnerabilities privately

### Reporting Security Issues

If you discover a security vulnerability, please:

1. **Do not** create a public issue
2. Email the maintainers privately
3. Provide detailed information about the vulnerability
4. Allow time for the issue to be addressed

## 🏷️ Issue Labels

We use the following labels to categorize issues:

- `bug`: Something isn't working
- `enhancement`: New feature or request
- `documentation`: Improvements to documentation
- `good first issue`: Good for newcomers
- `help wanted`: Extra attention is needed
- `question`: Further information is requested
- `wontfix`: This will not be worked on

## 📞 Getting Help

### Communication Channels

- **GitHub Issues**: For bug reports and feature requests
- **GitHub Discussions**: For questions and general discussion
- **Email**: For security issues or private matters

### Before Asking for Help

1. Check the documentation
2. Search existing issues
3. Try to reproduce the problem
4. Provide detailed information

## 🎉 Recognition

### Contributors

All contributors will be:

- Listed in the README.md file
- Mentioned in release notes
- Given credit in the project documentation

### Contribution Levels

- **Contributor**: Any contribution
- **Maintainer**: Regular contributions and code reviews
- **Core Team**: Project leadership and major decisions

## 📄 License

By contributing to Locora, you agree that your contributions will be licensed under the MIT License.

---

Thank you for contributing to Locora! Your contributions help make this project better for everyone. 🚀
