# AI Image Editor - Flutter Web Application

AI image editing web application built with Flutter Web. Upload images and edit them using AI-powered transformations.

## 🎯 Features

### Core Features
- ✅ **Image Upload**: Drag & drop or click to upload images (JPG, PNG, WEBP, GIF)
- ✅ **AI Image Editing**: Real-time AI-powered image editing with custom prompts
- ✅ **Job Management**: Create, view, and manage image editing jobs
- ✅ **Status Tracking**: Real-time polling for job status updates
- ✅ **Job History**: View all past jobs with pagination and filtering
- ✅ **Download**: Save edited images to your device

### Additional Features
- 🎨 **Before/After Comparison**: Interactive slider for comparing original and edited images
- 📊 **Statistics Dashboard**: Visual stats showing job counts by status
- 🔄 **Auto-Polling**: Automatic status updates every 5 seconds
- 🎯 **Filtering**: Filter jobs by status (pending, processing, completed, failed)
- 📱 **Responsive Design**: Works seamlessly on desktop and mobile
- ⚡ **Loading States**: Loading animations and progress indicators
- 🚨 **Error Handling**: Error handling with user-friendly messages
- 🌐 **Multi-Language**: English and Turkish language support with easy switching
- 📝 **Widget Organization**: Widget structure with screen-specific widgets

## 🏗️ Architecture

Uses **MVVM (Model-View-ViewModel)** architecture with **Clean Architecture** principles:

```
lib/
├── core/
│   ├── config/          # App configuration (base URLs, timeouts, etc.)
│   ├── constants/       # API endpoints and constants
│   ├── error/          # Exception and failure handling
│   ├── network/        # Dio client and interceptors
│   ├── theme/          # App theme and styling
│   ├── utils/          # Utility classes (validators, formatters, etc.)
│   └── di/             # Dependency injection
├── data/
│   ├── models/         # Data models with copyWith and JSON serialization
│   ├── datasources/    # Remote data sources (API calls)
│   └── repositories/   # Repository implementations
├── domain/
│   └── repositories/   # Repository interfaces
└── presentation/
    ├── bloc/           # BLoC/Cubit for state management
    ├── screens/        # UI screens
    └── widgets/        # Reusable widgets
```

### Key Design Patterns
- **Repository Pattern**: Abstracts data sources
- **BLoC Pattern**: State management with Cubit
- **Dependency Injection**: Simple DI container
- **Either Pattern**: Functional error handling (dartz)

## 🛠️ Tech Stack

- **Flutter Web**: Cross-platform UI framework
- **flutter_bloc**: State management
- **dio**: HTTP client with interceptors
- **dartz**: Functional programming (Either type)
- **json_serializable**: JSON serialization
- **equatable**: Value equality
- **cached_network_image**: Image caching
- **file_picker**: File upload
- **intl**: Date formatting
- **easy_localization**: Multi-language support with code generation
- **shared_preferences**: Local storage for preferences
- **get_it**: Dependency injection container
- **before_after**: Before/after image comparison slider

## 🚀 Quick Start (5 Minutes)

### Prerequisites
- Flutter SDK 3.0+ installed
- Chrome browser

### 4 Steps to Run

**1. Install Dependencies**
```bash
flutter pub get
```

**2. Create `.env` file**
```bash
cp .env.example .env
# Edit .env and set BASE_URL=http://localhost:8000
```

**3. Generate Code**
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

**4. Run the App**
```bash
flutter run -d chrome
```

**That's it!** The app will open in Chrome.

### Using Scripts
```bash
# Make executable (first time only)
chmod +x run_dev.sh

# Run development
./run_dev.sh

# Build for production
./build.sh
```

### Quick Test
1. Upload an image (click or drag & drop)
2. Enter a prompt (e.g., "make the sky purple")
3. Click "Generate Edited Image"
4. Wait 30-180 seconds for AI processing
5. View before/after comparison
6. Download the edited image

## 🔧 Installation & Setup

### Detailed Installation

1. **Install Dependencies**
```bash
flutter pub get
```

2. **Generate Model Files**

The app uses code generation for models and localization:
```bash
# Generate models and LocaleKeys
flutter pub run build_runner build --delete-conflicting-outputs
```

This generates:
- Model files: `*.g.dart` (JobModel, JobStatsModel, etc.)
- Localization: `locale_keys.g.dart` (type-safe translation keys)

3. **Verify Installation**
```bash
flutter doctor -v
flutter analyze
```

## 🔧 Configuration

### Base URL Configuration

The base URL is configured via `.env` file:

**1. Create `.env` file**

Copy the example file and edit:
```bash
cp .env.example .env
```

**2. Edit `.env` file**

```env
# Base URL for the API server
BASE_URL=http://localhost:8000

# Environment (optional, defaults to 'development')
ENV=development
```

**Required Configuration**

`BASE_URL` in `.env` file is required. The app will not start without it.

**Note**: `.env` file is already in `.gitignore` and will not be committed to version control.

### App Configuration

Additional settings in `lib/core/config/app_config.dart`:

```dart
class AppConfig {
  // Timeouts
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 300);
  
  // Upload limits
  static const int maxImageSizeBytes = 10 * 1024 * 1024; // 10 MB
  
  // Polling
  static const Duration pollingInterval = Duration(seconds: 5);
  static const Duration maxPollingDuration = Duration(minutes: 5);
}
```

## 🎨 State Management

The app uses **BLoC/Cubit** pattern for state management:

### JobCreationCubit
Manages job creation and polling:
- Upload progress tracking
- Automatic status polling
- Error handling

### JobListCubit
Manages job list:
- Pagination
- Filtering by status
- Statistics loading
- Job deletion

All states use **copyWith** pattern for immutable updates:

```dart
emit(state.copyWith(
  status: JobCreationStatus.processing,
  currentJob: job,
));
```

## 🧪 Code Quality

### Linting
The project uses `flutter_lints` with custom rules defined in `analysis_options.yaml`.

Run linter:
```bash
flutter analyze
```

## 📱 Responsive Design

The application is responsive and works on:
- Desktop (1200px+ optimal)
- Tablet (768px - 1200px)
- Mobile (< 768px)

Responsive breakpoints are handled using:
- `LayoutBuilder`
- `MediaQuery`
- Flexible widgets (`Expanded`, `Flexible`)

## 🌐 Internationalization

The app supports multiple languages with easy switching:
- **English** (default)
- **Turkish**

Translation keys are code-generated using `easy_localization`:
- JSON-based translation files in `assets/translations/`
- Type-safe `LocaleKeys` class for translations
- Runtime language switching via `LocaleCubit`
- Persistent language preference storage

## 📦 Widget Organization

Each screen has its own widgets folder for better organization:
```
lib/presentation/screens/
├── home/
│   ├── home_screen.dart
│   └── widgets/          # Screen-specific widgets
│       ├── home_creation_form.dart
│       ├── home_processing_card.dart
│       └── home_result_view.dart
├── history/
│   ├── history_screen.dart
│   └── widgets/
│       ├── history_header.dart
│       ├── history_stats.dart
│       └── ...
└── job_detail/
    ├── job_detail_screen.dart
    └── widgets/
        └── job_detail_info_row.dart
```

Shared widgets remain in `lib/presentation/widgets/` (common, image, job).

## 🎯 Code Patterns

### Models with CopyWith

All models implement the `copyWith` pattern for immutable updates:

```dart
class JobModel extends Equatable {
  const JobModel({
    required this.id,
    required this.status,
    // ... other fields
  });

  JobModel copyWith({
    String? id,
    JobStatus? status,
    // ... other fields
  }) {
    return JobModel(
      id: id ?? this.id,
      status: status ?? this.status,
      // ... other fields
    );
  }
}
```

### State Updates with CopyWith

All BLoC states also use `copyWith`:

```dart
// BEFORE
final oldState = JobCreationState(
  status: JobCreationStatus.initial,
  currentJob: null,
  uploadProgress: 0,
);

// UPDATE
emit(state.copyWith(
  status: JobCreationStatus.processing,
  uploadProgress: 0.5,
));

// RESULT: Only specified fields change, others remain unchanged
```

### Localization Pattern

Use type-safe `LocaleKeys` instead of string literals:

```dart
// ❌ Bad
Text('appName'.tr())

// ✅ Good
Text(LocaleKeys.common_appName.tr())
```

### Widget Organization Pattern

- **Screen-specific widgets**: In `screens/{screen_name}/widgets/`
- **Shared widgets**: In `widgets/{category}/` (common, image, job)

## 🚨 Error Handling

The app has comprehensive error handling:

1. **Network Errors**: Connection timeouts, no internet
2. **Server Errors**: 4xx, 5xx status codes
3. **Validation Errors**: Form validation, file validation
4. **User-Friendly Messages**: Clear error messages in UI

Error flow:
```
API Call → Exception → Failure → BLoC → UI (SnackBar/ErrorView)
```

## 🎨 UI/UX Features

### Theming

The app uses a custom Material 3 theme defined in `lib/core/theme/app_theme.dart`:

- **Primary Color**: `#6366F1` (Indigo)
- **Success**: `#10B981` (Green)
- **Error**: `#EF4444` (Red)
- **Warning**: `#F59E0B` (Amber)

### Loading States
- Upload progress with percentage
- Processing indicators with messages
- List loading with shimmer effects
- Circular progress indicators

### Empty States
- No jobs message with helpful icon
- Action buttons to guide users
- Clear visual hierarchy

### Error States
- User-friendly error messages
- Retry buttons for recovery
- Clear error descriptions
- Visual error indicators

## 📦 Building & Deployment

### Build for Production

```bash
# Standard build
flutter build web --release

# With specific renderer
flutter build web --release --web-renderer canvaskit  # Better performance
flutter build web --release --web-renderer html        # Smaller size
```

Output: `build/web/`

### Test Build Locally

```bash
# Build first
flutter build web --release

# Serve locally
python3 -m http.server 8080 --directory build/web
# Open http://localhost:8080
```

### Firebase Hosting

1. **Install Firebase CLI**
```bash
npm install -g firebase-tools
```

2. **Login and Initialize**
```bash
firebase login
firebase init hosting
# Select build/web as public directory
```

3. **Build and Deploy**
```bash
flutter build web --release
firebase deploy --only hosting
```

### Vercel

1. **Install Vercel CLI**
```bash
npm install -g vercel
```

2. **Build**
```bash
flutter build web --release
```

3. **Deploy**
```bash
cd build/web
vercel --prod
```

### Performance Tips

1. **Use CanvasKit renderer** for better performance: `--web-renderer canvaskit`
2. **Enable caching** (already configured in `firebase.json` and `vercel.json`)
3. **Optimize images**: Use WEBP format when possible
4. **Minimize bundle size**: Use HTML renderer for smaller builds

## 🐛 Troubleshooting

### Common Issues

**"Target of URI doesn't exist"**
- **Fix**: You forgot code generation step
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

**"Connection refused" or "Network error"**
- **Fix**: 
  - Verify base URL in `app_config.dart`
  - Check that the API server is running
  - Check browser console for detailed errors

**CORS errors in browser console**
- **Fix**: Ensure CORS is properly configured on the API server

**Images not loading**
- **Fix**: 
  - Verify base URL in `app_config.dart`
  - Check browser console for detailed errors
  - Verify network connectivity

**Code generation errors**
- **Fix**: 
```bash
flutter pub run build_runner clean
flutter pub run build_runner build --delete-conflicting-outputs
```

**Polling not working**
- **Fix**: 
  - Check browser console for errors
  - Check network tab for API requests
  - Verify base URL configuration

**"Waiting for connection from debug service"**
- **Fix**: Wait a few seconds or restart. Chrome may take time to launch.

**LocaleKeys errors**
- **Fix**: Regenerate localization files
```bash
flutter pub run easy_localization:generate -S assets/translations -O lib/core/localization -o locale_keys.g.dart -f keys
```

## 📝 Development Workflow

### Daily Development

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

4. **Watch Mode** (auto-regenerate on changes):
```bash
flutter pub run build_runner watch --delete-conflicting-outputs
```

### Code Generation Commands

```bash
# Generate models and localization
flutter pub run build_runner build --delete-conflicting-outputs

# Clean and regenerate
flutter pub run build_runner clean
flutter pub run build_runner build --delete-conflicting-outputs

# Generate only localization keys
flutter pub run easy_localization:generate -S assets/translations -O lib/core/localization -o locale_keys.g.dart -f keys

# Watch mode (auto-regenerate on changes)
flutter pub run build_runner watch --delete-conflicting-outputs
```


## 🏗️ Architecture Details

### Clean Architecture Layers

```
Presentation (BLoC/Cubit) 
    ↓ uses
Domain (Repository Interfaces)
    ↓ implements
Data (Repository Impl + DataSources)
    ↓ uses
Network (DioClient)
    ↓ calls
API Server
```

### MVVM Pattern Implementation

- **Model**: Data models (`JobModel`, `JobStatsModel`) with `copyWith` methods
- **View**: Flutter screens and widgets
- **ViewModel**: BLoC/Cubit (`JobCreationCubit`, `JobListCubit`) managing state

### State Management Flow

```
User Action
    ↓
Screen (View)
    ↓ calls method
Cubit (ViewModel)
    ↓ calls
Repository
    ↓ returns
Either<Failure, Data>
    ↓ fold
emit(newState)
    ↓
BlocBuilder rebuilds UI
```

### Key Design Patterns

1. **Repository Pattern**: Abstracts data sources for easy testing and swapping
2. **Dependency Injection**: GetIt container for managing dependencies
3. **Either Pattern**: Functional error handling using `dartz`
4. **Observer Pattern**: BLoC for reactive state management
5. **Immutable State**: All state updates use `copyWith` pattern

### Data Flow Example

**Creating a Job:**
```
User uploads image → HomeScreen → JobCreationCubit.createJob()
    ↓
JobRepository.createJob() → JobRemoteDataSource.uploadJob()
    ↓
DioClient.POST /api/jobs → API Server
    ↓
Response → JobModel.fromJson() → Either<Failure, JobModel>
    ↓
fold(
  Left: emit(error),
  Right: emit(processing) → Start polling
)
```



## 📈 Performance Optimizations

1. **Image Caching**: Using `cached_network_image` for efficient image loading
2. **Lazy Loading**: ListView.builder for on-demand rendering
3. **Pagination**: Server-side pagination to limit data transfer
4. **Debouncing**: Polling with fixed 5-second interval
5. **Minimal Rebuilds**: BLoC scoping ensures only necessary widgets rebuild
6. **Asset Optimization**: Web renderers optimized for performance

## 🧪 Code Quality & Standards

### Linting
- Uses `flutter_lints` with custom rules
- Run: `flutter analyze`

### Type Safety
- Strong typing throughout
- Type-safe translation keys (`LocaleKeys`)
- Compile-time error checking

### Code Generation
- `json_serializable` for models
- `easy_localization` for translation keys
- No manual JSON parsing

### Implementation Patterns
- Immutable state with `copyWith`
- Repository pattern for data abstraction
- Dependency injection for testability
- Either pattern for error handling
- Clean separation of concerns
- Comprehensive error handling

## 🤖 AI Development Tools

AI-powered development tools were used to enhance productivity.

### Tools Used

**ChatGPT-5** - Planning & Architecture
- Used for project planning and architectural discussions
- Consulted for MVVM architecture and Clean Architecture patterns
- Discussed state management approaches (BLoC vs other patterns)
- Explored localization strategies and widget organization patterns
- All architectural decisions and project structure were planned by the developer

**Cursor AI** - Code Implementation
- Primary IDE for implementing the codebase
- Used for code generation, refactoring, and boilerplate creation
- Assisted with model implementations using `copyWith` pattern
- Helped with widget extraction and organization
- Supported localization implementation and code generation

### Development Approach

**Planning Phase:**
All strategic decisions, architecture design, and feature planning:
- MVVM architecture with Clean Architecture principles
- BLoC pattern selection for state management
- Widget organization strategy (screen-specific widgets)
- Localization approach (easy_localization with JSON files)
- Dependency injection structure (GetIt)
- Error handling patterns (Either pattern with dartz)

**Implementation Phase:**
AI tools assisted with:
- Code scaffolding and boilerplate generation
- Implementing patterns according to the planned architecture
- Refactoring and code organization
- Writing type-safe code with proper null safety
- Generating model serialization code
- Creating reusable widget components

**Code Review & Quality:**
- All code was reviewed and validated
- Business logic and state management implementations were designed and verified
- UI/UX decisions were made by the developer

### Impact

The use of AI tools improved development efficiency by:
- Accelerating boilerplate code generation
- Assisting with complex pattern implementations
- Reducing time spent on repetitive tasks

All architectural decisions, feature planning, and strategic choices were made by the developer.

## 👤 Author

Miraç Altınay



