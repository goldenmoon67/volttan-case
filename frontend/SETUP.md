# Setup Guide - AI Image Editor (Flutter Web)

## Quick Start (5 Minutes)

### Step 1: Install Dependencies
```bash
flutter pub get
```

### Step 2: Generate Code
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### Step 3: Run the App
```bash
flutter run -d chrome
```

That's it! The app should open in Chrome.

## Detailed Setup

### Prerequisites
- Flutter SDK 3.0+ installed
- Chrome browser

### Installation Steps

1. **Install Dependencies**
```bash
flutter pub get
```

2. **Generate Model Files**

The app uses `json_serializable` for models. Generate the `.g.dart` files:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

This will generate:
- `lib/data/models/job_model.g.dart`
- `lib/data/models/job_list_response_model.g.dart`
- `lib/data/models/job_stats_model.g.dart`
- `lib/data/models/health_response_model.g.dart`

4. **Verify Installation**
```bash
flutter doctor -v
flutter analyze
```

### Running the Application

#### Development Mode
```bash
# Option 1: Using script
chmod +x run_dev.sh
./run_dev.sh

# Option 2: Manual
flutter run -d chrome
```

The app will open at `http://localhost:xxxx` (port is assigned automatically).

#### Production Build
```bash
# Option 1: Using script
chmod +x build.sh
./build.sh

# Option 2: Manual
flutter build web --release
```

Output will be in `build/web/`.

### Configuration

#### Change Base URL

**For Development:**

Edit `lib/core/config/app_config.dart`:

```dart
static String get baseUrl {
  switch (environment) {
    case 'production':
      return 'https://your-app.onrender.com';  // Change this
    case 'development':
    default:
      return 'http://localhost:8000';  // Change this
  }
}
```

**Using Environment Variable:**

```bash
# Development
flutter run -d chrome --dart-define=ENV=development

# Production
flutter run -d chrome --dart-define=ENV=production
```

### Common Issues

#### Issue: "Waiting for connection from debug service"
**Solution**: Wait a few seconds or restart. Chrome may take time to launch.

#### Issue: Code generation errors
**Solution**: 
```bash
flutter pub run build_runner clean
flutter pub run build_runner build --delete-conflicting-outputs
```

#### Issue: "Target of URI doesn't exist"
**Solution**: Make sure you ran `build_runner` to generate `.g.dart` files.

#### Issue: CORS errors in browser console
**Solution**: Ensure CORS is properly configured on the API server.

#### Issue: Images not loading
**Solution**: 
- Verify base URL in `app_config.dart`
- Check browser console for detailed errors
- Verify network connectivity

### Project Structure

```
frontend/
├── lib/
│   ├── core/                    # Core functionality
│   │   ├── config/             # App configuration
│   │   ├── constants/          # Constants
│   │   ├── di/                 # Dependency injection
│   │   ├── error/              # Error handling
│   │   ├── network/            # HTTP client
│   │   ├── theme/              # Styling
│   │   └── utils/              # Utilities
│   ├── data/                    # Data layer
│   │   ├── datasources/        # API calls
│   │   ├── models/             # Data models
│   │   └── repositories/       # Repository implementations
│   ├── domain/                  # Domain layer
│   │   └── repositories/       # Repository interfaces
│   ├── presentation/            # UI layer
│   │   ├── bloc/               # State management
│   │   ├── screens/            # Screens
│   │   └── widgets/            # Widgets
│   ├── app.dart                # App widget
│   └── main.dart               # Entry point
├── web/                         # Web-specific files
├── build.sh                     # Build script
├── run_dev.sh                  # Dev script
├── pubspec.yaml                # Dependencies
└── README.md                   # Documentation
```

### Development Workflow

1. **Start Frontend**
```bash
flutter run -d chrome
```

2. **Make Changes**
- Edit files
- Hot reload: Press `r` in terminal
- Hot restart: Press `R` in terminal

3. **If Models Changed**
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### Testing the Integration

1. **Health Check**: Open browser console and check network tab for `/api/health`
2. **Upload Image**: Try uploading a small test image
3. **Check Polling**: Monitor network tab for repeated `/api/jobs/{id}` calls
4. **View History**: Navigate to history page and verify job list loads

### Building for Production

```bash
# Build
flutter build web --release

# Output location
ls -la build/web/

# Test locally
python3 -m http.server 8080 --directory build/web
# Open http://localhost:8080
```

### Deployment

#### Firebase Hosting
```bash
firebase login
firebase init hosting  # Select build/web as public directory
flutter build web --release
firebase deploy --only hosting
```

#### Vercel
```bash
npm install -g vercel
flutter build web --release
cd build/web
vercel --prod
```

### Performance Tips

1. **Build with web renderer**:
```bash
flutter build web --web-renderer canvaskit  # Better performance
flutter build web --web-renderer html        # Smaller size
```

2. **Enable caching**: Already configured in `firebase.json` and `vercel.json`

3. **Optimize images**: Use WEBP format when possible

### Next Steps

1. ✅ Run the app in development mode
2. ✅ Test image upload and editing
3. ✅ Check job history and statistics
4. ✅ Try the before/after slider
5. ✅ Build for production
6. ✅ Deploy to Firebase or Vercel

### Support

For issues:
1. Check browser console for errors
2. Run `flutter doctor -v`
3. Verify API server is running and accessible
4. Check CORS configuration

### Additional Resources

- [Flutter Web Documentation](https://flutter.dev/web)
- [BLoC Pattern Guide](https://bloclibrary.dev)
- [Dio Documentation](https://pub.dev/packages/dio)

