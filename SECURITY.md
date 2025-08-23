# Security Policy

## Supported Versions

We release patches for security vulnerabilities. Which versions are eligible for receiving such patches depends on the CVSS v3.0 Rating:

| Version | Supported          |
| ------- | ------------------ |
| 1.0.x   | :white_check_mark: |
| < 1.0   | :x:                |

## Reporting a Vulnerability

We take the security of Locora seriously. If you believe you have found a security vulnerability, please report it to us as described below.

**Please do not report security vulnerabilities through public GitHub issues.**

Instead, please report them via email to our security team:

- **Email**: nisargalokhande@gmail.com
- **Subject**: [SECURITY] Locora Vulnerability Report

You should receive a response within 48 hours. If for some reason you do not, please follow up via email to ensure we received your original message.

Please include the requested information listed below (as much as you can provide) to help us better understand the nature and scope of the possible issue:

- Type of issue (buffer overflow, SQL injection, cross-site scripting, etc.)
- Full paths of source file(s) related to the vulnerability
- The location of the affected source code (tag/branch/commit or direct URL)
- Any special configuration required to reproduce the issue
- Step-by-step instructions to reproduce the issue
- Proof-of-concept or exploit code (if possible)
- Impact of the issue, including how an attacker might exploit it

This information will help us triage your report more quickly.

## Preferred Languages

We prefer all communications to be in English.

## Disclosure Policy

When we receive a security bug report, we will assign it to a primary handler. This person will coordinate the fix and release process, involving the following steps:

1. Confirm the problem and determine the affected versions.
2. Audit code to find any similar problems.
3. Prepare fixes for all supported versions. These fixes will be released as new minor versions.

## Security Best Practices

### For Contributors

- Never commit sensitive information (API keys, passwords, private keys)
- Use environment variables for configuration
- Follow secure coding practices
- Validate all user inputs
- Use HTTPS for all network communications
- Keep dependencies updated
- Use proper authentication and authorization

### For Users

- Keep the app updated to the latest version
- Use strong, unique passwords
- Enable two-factor authentication when available
- Be cautious with location permissions
- Report suspicious activity immediately
- Use secure networks when possible

## Security Features

### Authentication & Authorization

- Google OAuth integration
- Firebase Authentication
- Secure token management
- Session handling

### Data Protection

- Encrypted data transmission (HTTPS)
- Secure local storage
- Privacy-focused design
- Minimal data collection

### Location Security

- Permission-based location access
- Secure location data handling
- User consent for location sharing
- Location data encryption

## Security Updates

Security updates will be released as:

- **Patch releases** (1.0.1, 1.0.2, etc.) for critical security fixes
- **Minor releases** (1.1.0, 1.2.0, etc.) for security improvements
- **Major releases** (2.0.0, 3.0.0, etc.) for significant security changes

## Security Checklist

### Before Release

- [ ] Security audit completed
- [ ] Dependencies updated and scanned
- [ ] API keys and secrets properly configured
- [ ] Firebase security rules reviewed
- [ ] Location permissions properly handled
- [ ] Data validation implemented
- [ ] Error handling secure
- [ ] Logging configured (no sensitive data)

### Ongoing Security

- [ ] Regular dependency updates
- [ ] Security monitoring
- [ ] Vulnerability scanning
- [ ] Code review for security issues
- [ ] User feedback monitoring
- [ ] Incident response plan ready

## Incident Response

In case of a security incident:

1. **Immediate Response**
   - Assess the severity and scope
   - Contain the issue if possible
   - Notify affected users if necessary

2. **Investigation**
   - Determine root cause
   - Identify affected systems and data
   - Document the incident

3. **Remediation**
   - Develop and test fixes
   - Deploy security patches
   - Monitor for recurrence

4. **Communication**
   - Update users on the situation
   - Provide guidance on protective measures
   - Document lessons learned

## Security Contacts

- **Security Team**: security@locora.app
- **Maintainers**: maintainers@locora.app
- **Emergency**: emergency@locora.app

## Acknowledgments

We would like to thank all security researchers and contributors who help us maintain the security of Locora by responsibly reporting vulnerabilities.

## Security Hall of Fame

We maintain a list of security researchers who have responsibly disclosed vulnerabilities to us:

- [To be populated as reports are received]

---

**Last updated**: December 2024

For general support questions, please use [GitHub Issues](https://github.com/TrinetraGuard/locora/issues) or [GitHub Discussions](https://github.com/TrinetraGuard/locora/discussions).
