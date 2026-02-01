# NIRA System - Flutter Mobile Client

A Flutter mobile application for the NIRA (National Identification Registration Authority) System, connecting to the Node.js backend server.

## Features

- 🔐 User authentication (Login/Logout)
- 👥 Citizen management (View, Search, Details)
- 📊 Dashboard with quick actions
- 👤 User profile
- 📱 Mobile-optimized UI
- 🔄 Pull-to-refresh
- ♾️ Infinite scroll pagination

## Setup Instructions

### 1. Install Dependencies

```bash
cd client
flutter pub get
```

### 2. Configure API Base URL

Edit `lib/config/api_config.dart` and update the `baseUrl`:

```dart
static const String baseUrl = 'http://YOUR_SERVER_IP:3000';
```

**Important Notes:**
- **Android Emulator**: Use `http://10.0.2.2:3000`
- **iOS Simulator**: Use `http://localhost:3000`
- **Physical Device**: Use your computer's IP address (e.g., `http://192.168.1.100:3000`)

To find your IP address:
- **Windows**: Run `ipconfig` in CMD
- **Mac/Linux**: Run `ifconfig` or `ip addr`

### 3. Run the App

```bash
flutter run
```

## Project Structure

```
lib/
├── config/
│   └── api_config.dart          # API configuration
├── models/
│   ├── user_model.dart          # User data model
│   └── citizen_model.dart        # Citizen data model
├── services/
│   ├── auth_service.dart         # Authentication API calls
│   └── citizen_service.dart      # Citizen API calls
├── providers/
│   └── auth_provider.dart        # State management for auth
├── screens/
│   ├── login_screen.dart         # Login screen
│   ├── home_screen.dart          # Main dashboard/home
│   ├── citizens_list_screen.dart # List of citizens
│   └── citizen_details_screen.dart # Citizen details
└── main.dart                     # App entry point
```

## API Endpoints Used

- `POST /api/auth/login` - User login
- `GET /api/auth/me` - Get current user
- `POST /api/auth/logout` - User logout
- `GET /api/citizens` - List citizens (paginated)
- `GET /api/citizens/:nationalId` - Get citizen details
- `GET /api/citizens/search` - Search citizens
- `GET /api/citizens/trash` - Get deleted citizens
- `POST /api/citizens/trash/:nationalId/restore` - Restore citizen
- `DELETE /api/citizens/trash/:nationalId` - Permanently delete

## Dependencies

- `http` - HTTP client for API calls
- `shared_preferences` - Local storage for tokens
- `provider` - State management
- `cached_network_image` - Image caching
- `image_picker` - Image selection
- `flutter_form_builder` - Form handling
- `intl` - Date formatting
- `flutter_spinkit` - Loading indicators

## Features to Add

- [ ] Add citizen form (Create/Edit)
- [ ] Image upload functionality
- [ ] Reports screen
- [ ] Notices screen
- [ ] Activities log
- [ ] Trash management screen
- [ ] Offline support
- [ ] Push notifications

## Troubleshooting

### Connection Issues

1. **Cannot connect to server**
   - Ensure the Node.js server is running
   - Check the base URL in `api_config.dart`
   - For physical devices, ensure phone and computer are on the same network
   - Check firewall settings

2. **CORS Errors**
   - Ensure the Node.js server has CORS enabled for your app's origin
   - Check `server.js` CORS configuration

3. **Authentication Issues**
   - Clear app data and try logging in again
   - Check if tokens are being saved correctly

## Development

### Running in Debug Mode

```bash
flutter run --debug
```

### Building for Release

**Android:**
```bash
flutter build apk --release
```

**iOS:**
```bash
flutter build ios --release
```

## License

This project is part of the NIRA System.
