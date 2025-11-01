# Grievance Management Flutter App

A role-aware Flutter mobile application for students and staff to submit, track, and review grievance tickets with attachments, notifications, AI-assisted classification, duplicate detection, and admin workflows.

## 🚀 Features

### Core Features
- **OAuth2/SSO Authentication** - Secure login with college SSO integration
- **Multi-step Grievance Submission** - Intuitive form with category suggestions
- **AI-powered Categorization** - Automatic ticket classification and priority assignment
- **Duplicate Detection** - AI-assisted duplicate ticket detection
- **Role-based Dashboards** - Different interfaces for students, staff, and administrators
- **Real-time Notifications** - Push notifications and in-app alerts
- **Attachment Support** - Photos, documents, and file uploads
- **SLA Tracking** - Service level agreement monitoring and alerts
- **Offline Draft Support** - Save drafts when offline

### User Roles
- **Student** - Submit and track grievances
- **Staff/Officer** - Review, assign, and resolve tickets
- **Admin** - Full system management and analytics

## 🏗️ Architecture

### Clean MVVM Pattern
- **Models** - Data structures and business logic
- **Views** - UI components and screens
- **Providers** - State management with Riverpod

### Folder Structure
```
lib/
├── main.dart                 # App entry point
├── app.dart                  # App configuration and routing
├── core/                     # Core functionality
│   ├── models/              # Data models
│   ├── network/             # API client and networking
│   ├── repositories/        # Data repositories
│   ├── utils/               # Utilities and helpers
│   └── widgets/             # Reusable widgets
├── features/                # Feature modules
│   ├── auth/               # Authentication
│   ├── tickets/            # Ticket management
│   ├── admin/              # Admin functionality
│   └── notifications/      # Notifications
└── l10n/                   # Internationalization
```

## 🛠️ Technology Stack

### Core Framework
- **Flutter** - Cross-platform mobile development
- **Dart** - Programming language

### State Management
- **Riverpod** - Reactive state management

### Networking & Storage
- **Dio** - HTTP client with interceptors
- **Hive** - Local storage for offline support
- **Flutter Secure Storage** - Secure token storage

### UI/UX
- **Material Design 3** - Modern UI components
- **Custom Theme** - Branded color scheme and typography
- **Responsive Design** - Adaptive layouts

### File Handling
- **Image Picker** - Camera and gallery access
- **File Picker** - Document selection
- **Photo View** - Image preview and zoom

### Authentication
- **Flutter AppAuth** - OAuth2/SSO integration
- **JWT** - Token-based authentication

### Additional Features
- **Speech to Text** - Voice input for descriptions
- **Geolocator** - Location services
- **Firebase Messaging** - Push notifications
- **Flutter Local Notifications** - Local alerts

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (3.9.2 or higher)
- Dart SDK
- Android Studio / VS Code
- Android device or emulator

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd grievance_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure environment**
   - Copy `.env.example` to `.env`
   - Update the configuration values:
   ```env
   API_BASE_URL=https://your-api-base-url.com/api
   FIREBASE_API_KEY=your_firebase_api_key
   OAUTH_CLIENT_ID=your_oauth_client_id
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

### VS Code Tasks

The project includes pre-configured VS Code tasks accessible via `Ctrl+Shift+P > Tasks: Run Task`:

- **Flutter: Run Debug** - Run app in debug mode
- **Flutter: Run Release** - Run app in release mode
- **Flutter: Build APK** - Build Android APK
- **Flutter: Clean** - Clean build files
- **Flutter: Get Dependencies** - Install dependencies
- **Flutter: Run Tests** - Execute tests
- **Dart: Analyze** - Run static analysis

## 🔧 Development

### Demo Credentials

For testing purposes, use these demo credentials:

- **Student Account**
  - Email: `student@college.edu`
  - Password: `password123`

- **Admin Account**
  - Email: `admin@college.edu`
  - Password: `password123`

### Environment Configuration

Create a `.env` file in the root directory with your API and service configurations.

### Running the App

1. **Debug Mode** (recommended for development):
   ```bash
   flutter run
   ```

2. **Using VS Code**: Press `F5` or use the Run and Debug panel

3. **Using VS Code Tasks**: `Ctrl+Shift+P` → "Tasks: Run Task" → "Flutter: Run Debug"

## 📱 Current Implementation Status

### ✅ Completed Features
- Project structure and dependencies
- Authentication system with login/logout
- Clean MVVM architecture with Riverpod
- Material Design 3 theming
- Basic navigation and routing
- Dashboard with user profile
- Placeholder screens for all major features

### 🔄 In Progress / Coming Soon
- New ticket submission form
- Ticket list and detail views
- Admin dashboard functionality
- Real-time notifications
- AI-powered features
- File upload and attachments

## 🧪 Testing

```bash
# Run all tests
flutter test

# Run with coverage
flutter test --coverage

# Analyze code
dart analyze
```

## 📋 Development Roadmap

### Phase 1 (Current) ✅
- Basic project setup and architecture
- Authentication system
- Core navigation and theming
- Dashboard interface

### Phase 2 (Next)
- Complete ticket management functionality
- File upload and attachment handling
- Notification system
- Admin panel features

### Phase 3 (Future)
- AI integration for categorization
- Advanced analytics
- Offline support
- Performance optimizations

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License.

---

**Built with ❤️ using Flutter and modern development practices**
