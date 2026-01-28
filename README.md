# intruder_alert

A Flutter application for home security monitoring.

## Getting Started

### Prerequisites

- Flutter SDK (3.6.1 or higher)
- Dart SDK
- Android Studio / Xcode (for mobile development)

### Environment Setup

This project uses environment variables to protect sensitive information like API URLs.

1. **Copy the example environment file:**

   ```bash
   cp .env.example .env
   ```

2. **Edit the `.env` file with your actual API URL:**

   ```env
   API_BASE_URL=https://your-api-url.com/api
   ```

3. **IMPORTANT:** Never commit the `.env` file to version control. It's already included in `.gitignore`.

### Installation

1. Clone the repository
2. Run `flutter pub get` to install dependencies
3. Set up your `.env` file as described above
4. Run the app with `flutter run`

## Configuration Files

- **`.env`** - Contains sensitive configuration (NOT committed to git)
- **`.env.example`** - Template for environment variables (committed to git)

## Resources

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)
- [Flutter documentation](https://docs.flutter.dev/)
