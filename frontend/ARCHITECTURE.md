# Architecture Documentation

## 🏗️ Overall Architecture

This application follows **Clean Architecture** principles with **MVVM pattern**.

```
┌─────────────────────────────────────────────────────────────┐
│                      PRESENTATION LAYER                      │
│                                                              │
│  ┌──────────────┐    ┌──────────────┐    ┌──────────────┐ │
│  │   Screens    │───▶│     BLoC     │───▶│    State     │ │
│  │   (Views)    │    │  (ViewModel) │    │   (Model)    │ │
│  └──────────────┘    └──────────────┘    └──────────────┘ │
│         │                    │                              │
│         │                    │ uses                         │
│         │                    ▼                              │
└─────────┼────────────────────────────────────────────────────┘
          │             ┌──────────────┐
          │             │  Repository  │
          │             │  Interface   │
          │             └──────────────┘
          │                    │
┌─────────┼────────────────────┼────────────────────────────────┐
│         │         DOMAIN LAYER│                               │
│         │                    │ implements                    │
│         │                    ▼                               │
└─────────┼────────────────────────────────────────────────────┘
          │             ┌──────────────┐
          │             │  Repository  │
          │             │     Impl     │
          │             └──────────────┘
          │                    │
┌─────────┼────────────────────┼────────────────────────────────┐
│         │          DATA LAYER│                               │
│         │                    │ uses                          │
│         │                    ▼                               │
│         │             ┌──────────────┐                       │
│         └────────────▶│  DataSource  │                       │
│                       │   (Remote)   │                       │
│                       └──────────────┘                       │
│                              │                               │
│                              │ uses                          │
│                              ▼                               │
│                       ┌──────────────┐                       │
│                       │ Dio Client   │                       │
│                       │ (HTTP)       │                       │
│                       └──────────────┘                       │
│                              │                               │
└──────────────────────────────┼───────────────────────────────┘
                               │
                               ▼
                        [ Backend API ]
```

## 📂 Layer Breakdown

### 1. Presentation Layer (`lib/presentation/`)

**Responsibility**: UI and user interaction

#### Components:
- **Screens**: Full-page views
  - `HomeScreen`: Image upload and editing
  - `HistoryScreen`: Job list with filters
  - `JobDetailScreen`: Individual job details

- **Screen-specific Widgets**: Each screen has its own widgets folder
  - `home/widgets/`:
    - `HomeCreationForm`: Form for image upload and prompt input
    - `HomeProcessingCard`: Card showing processing status
    - `HomeResultView`: Result view with before/after images
  - `history/widgets/`:
    - `HistoryHeader`: Header container with stats and filters
    - `HistoryStats`: Statistics row widget
    - `HistoryStatCard`: Individual stat card component
    - `HistoryFilter`: Filter chips container
    - `HistoryFilterChip`: Individual filter chip component
  - `job_detail/widgets/`:
    - `JobDetailInfoRow`: Info row widget for job details

- **Shared Widgets**: Reusable UI components across screens
  - `common/`: Loading, Error, Empty states, Language selector
  - `image/`: Upload area, Before/After slider
  - `job/`: Job card, Status badge

- **BLoC/Cubit**: State management
  - `JobCreationCubit`: Manages job creation and polling
  - `JobListCubit`: Manages job list and pagination

```
Screen → BLoC → State → UI Update
  ↓       ↓
Trigger  Repository
Event    Call
```

### 2. Domain Layer (`lib/domain/`)

**Responsibility**: Business logic interfaces

#### Components:
- **Repository Interfaces**: Define data operations
  ```dart
  abstract class JobRepository {
    Future<Either<Failure, JobModel>> createJob(...);
    Future<Either<Failure, JobModel>> getJob(String id);
    // ...
  }
  ```

**Key Pattern**: Either<Failure, Success>
- Left: Error (Failure)
- Right: Success (Data)

### 3. Data Layer (`lib/data/`)

**Responsibility**: Data fetching and storage

#### Components:

**Models** (`lib/data/models/`)
- Data classes with JSON serialization
- Immutable with `copyWith` methods
- Equatable for value comparison

**DataSources** (`lib/data/datasources/`)
- Remote: API calls using Dio
- Handles HTTP requests/responses

**Repositories** (`lib/data/repositories/`)
- Implements domain interfaces
- Converts exceptions to failures
- Manages data sources

```
Repository → DataSource → DioClient → API
    ↓           ↓           ↓          ↓
  Convert    Make HTTP    Handle    Return
  to Either  Request      Network   JSON
```

### 4. Core Layer (`lib/core/`)

**Responsibility**: Shared utilities and configuration

#### Components:

**Config** (`lib/core/config/`)
- App-wide configuration
- Base URLs, timeouts, limits

**Network** (`lib/core/network/`)
- Dio client setup
- Interceptors (logging, error handling)

**Error** (`lib/core/error/`)
- Exception classes (thrown by data layer)
- Failure classes (returned to presentation)

**Utils** (`lib/core/utils/`)
- Validators
- Formatters
- Helpers

**DI** (`lib/core/di/`)
- Dependency injection container

**Localization** (`lib/core/localization/`)
- `easy_localization` package integration
- JSON-based translation files (`assets/translations/`)
- Code-generated `LocaleKeys` class for type-safe translations
- Multi-language support (English, Turkish)
- `AppLocale` enum for language management

## 🔄 Data Flow

### Creating a Job

```
┌──────────┐
│   User   │
│  Action  │
└────┬─────┘
     │
     ▼
┌──────────────────────┐
│    HomeScreen        │
│  (View)              │
└────┬─────────────────┘
     │ onPressed
     ▼
┌──────────────────────┐
│ JobCreationCubit     │
│ (ViewModel)          │
│  • emit(uploading)   │
└────┬─────────────────┘
     │ createJob()
     ▼
┌──────────────────────┐
│ JobRepository        │
│ (Domain Interface)   │
└────┬─────────────────┘
     │ createJob()
     ▼
┌──────────────────────┐
│ JobRepositoryImpl    │
│ (Data Layer)         │
│  • try/catch         │
│  • map exceptions    │
└────┬─────────────────┘
     │
     ▼
┌──────────────────────┐
│ JobRemoteDataSource  │
│  • prepare multipart │
│  • track progress    │
└────┬─────────────────┘
     │
     ▼
┌──────────────────────┐
│    DioClient         │
│  • add interceptors  │
│  • make request      │
└────┬─────────────────┘
     │ POST /api/jobs
     ▼
┌──────────────────────┐
│   Backend API        │
└────┬─────────────────┘
     │ Response: JobModel JSON
     ▼
┌──────────────────────┐
│   JobModel.fromJson  │
│  (Deserialization)   │
└────┬─────────────────┘
     │
     ▼
┌──────────────────────┐
│  Either<Failure,     │
│         JobModel>    │
└────┬─────────────────┘
     │
     ├─ Left → emit(error)
     │
     └─ Right → emit(processing)
                └─ Start polling
```

### Job Status Polling

```
┌──────────────────────┐
│  JobCreationCubit    │
│                      │
│  Timer.periodic(5s)  │
└────┬─────────────────┘
     │ Every 5 seconds
     ▼
┌──────────────────────┐
│  _pollJobStatus()    │
│                      │
│  GET /api/jobs/{id}  │
└────┬─────────────────┘
     │
     ├─ pending → continue polling
     │
     ├─ processing → continue polling
     │
     ├─ completed → stop, emit(completed)
     │
     └─ failed → stop, emit(error)
```

## 🎯 State Management (BLoC Pattern)

### State Flow

```
Event/Method Call
      │
      ▼
┌──────────────┐
│    Cubit     │
│              │
│  • Business  │
│    Logic     │
│  • API calls │
│  • emit()    │
└──────┬───────┘
       │ emit(newState)
       ▼
┌──────────────┐
│    State     │
│              │
│  • status    │
│  • data      │
│  • error     │
└──────┬───────┘
       │
       ▼
┌──────────────┐
│  BlocBuilder │
│              │
│  rebuilds UI │
└──────────────┘
```

### State Update Pattern

```dart
// BEFORE
final oldState = JobCreationState(
  status: JobCreationStatus.initial,
  currentJob: null,
  uploadProgress: 0,
);

// UPDATE (using copyWith)
final newState = oldState.copyWith(
  status: JobCreationStatus.uploading,
  uploadProgress: 0.5,
);

// RESULT
// status: uploading (CHANGED)
// currentJob: null (UNCHANGED - kept from oldState)
// uploadProgress: 0.5 (CHANGED)
```

## 🔌 Dependency Injection

```
main()
  │
  ▼
Injection.init()
  │
  ├─ Create DioClient
  │
  ├─ Create DataSources
  │    └─ JobRemoteDataSource(dioClient)
  │
  └─ Create Repositories
       └─ JobRepositoryImpl(remoteDataSource)

App
  │
  └─ BlocProviders
       ├─ JobCreationCubit(repository)
       └─ JobListCubit(repository)
```

## 🎨 UI Component Hierarchy

```
MaterialApp
  │
  ├─ HomeScreen
  │    │
  │    ├─ HomeCreationForm (widgets/)
  │    │    ├─ ImageUploadArea (shared)
  │    │    ├─ TextField (prompt)
  │    │    └─ ElevatedButton
  │    │
  │    ├─ HomeProcessingCard (widgets/)
  │    │    └─ CircularProgressIndicator
  │    │
  │    └─ HomeResultView (widgets/)
  │         ├─ BeforeAfterSlider (shared)
  │         └─ Action Buttons (download, reset, history)
  │
  ├─ HistoryScreen
  │    │
  │    ├─ HistoryHeader (widgets/)
  │    │    ├─ HistoryStats (widgets/)
  │    │    │    └─ HistoryStatCard x4 (widgets/)
  │    │    └─ HistoryFilter (widgets/)
  │    │         └─ HistoryFilterChip x5 (widgets/)
  │    │
  │    └─ ListView
  │         └─ JobCard (shared)
  │              ├─ CachedNetworkImage
  │              ├─ JobStatusBadge (shared)
  │              └─ IconButton (delete)
  │
  └─ JobDetailScreen
       │
       ├─ Job Info Card
       │    ├─ JobStatusBadge (shared)
       │    └─ JobDetailInfoRow xN (widgets/)
       │
       └─ BeforeAfterSlider (shared)
            └─ CachedNetworkImage
```

## 🔐 Error Handling Flow

```
API Error
  │
  ▼
DioException
  │
  ▼
ErrorInterceptor
  │
  ├─ 400 → BadRequestException
  ├─ 404 → NotFoundException
  ├─ 422 → ValidationException
  ├─ 500 → ServerException
  └─ timeout → NetworkException
  │
  ▼
Repository
  │
  ├─ catch AppException
  │   └─ map to Failure
  │
  └─ return Either<Failure, Data>
  │
  ▼
Cubit
  │
  ├─ fold(
  │   onLeft: (failure) → emit(error)
  │   onRight: (data) → emit(success)
  │ )
  │
  ▼
UI
  │
  └─ BlocListener
      └─ Show SnackBar / ErrorView
```

## 📦 Model Structure

### JobModel
```dart
JobModel {
  - id: String
  - status: JobStatus (enum)
  - prompt: String
  - originalImagePath: String
  - resultImageUrl: String?
  - errorMessage: String?
  - falRequestId: String?
  - createdAt: DateTime
  - updatedAt: DateTime?
  
  + fromJson(json) → JobModel
  + toJson() → Map<String, dynamic>
  + copyWith(...) → JobModel
  + isInProgress: bool
  + isCompleted: bool
  + isFailed: bool
}
```

## 🔄 Polling Mechanism

```
Job Created (status: pending)
       │
       ▼
  Start Timer
  (every 5 seconds)
       │
       ▼
┌──────────────────┐
│  Poll API        │
│  GET /jobs/{id}  │
└────┬─────────────┘
     │
     ├─ Status: pending/processing
     │   └─→ Continue polling
     │
     ├─ Status: completed/failed
     │   └─→ Stop polling
     │
     └─ Timeout (5 min)
         └─→ Stop with error
```

## 🎯 Key Design Decisions

### 1. Widget Organization Strategy
- ✅ Each screen has dedicated widgets folder
- ✅ Screen-specific widgets are co-located with screens
- ✅ Shared widgets remain in common folders
- ✅ Better code organization and discoverability
- ✅ Easier maintenance and refactoring

### 2. Why BLoC over Provider/Riverpod?
- ✅ Clear separation of business logic
- ✅ Testable without UI
- ✅ Predictable state changes
- ✅ Built-in stream handling

### 3. Why Repository Pattern?
- ✅ Abstracts data sources
- ✅ Easy to mock for testing
- ✅ Single source of truth
- ✅ Swappable implementations

### 4. Why Either<Failure, Data>?
- ✅ Forces error handling
- ✅ Type-safe errors
- ✅ No thrown exceptions in business logic
- ✅ Functional programming style

### 5. Why CopyWith everywhere?
- ✅ Immutability
- ✅ Predictable state updates
- ✅ Time-travel debugging possible
- ✅ No side effects

### 6. Why Dio over http?
- ✅ Interceptors for logging/error handling
- ✅ Better file upload support
- ✅ Built-in retry logic
- ✅ Request cancellation

## 📈 Scalability Considerations

### Adding New Features
1. Add model in `data/models/`
2. Add API calls in `datasources/`
3. Add repository method
4. Create Cubit with state
5. Build UI screen
6. Wire up in routing

### Adding New API Endpoint
1. Add constant in `api_constants.dart`
2. Add method in `JobRemoteDataSource`
3. Add method in `JobRepository`
4. Use in Cubit

### Adding New Screen
1. Create screen in `presentation/screens/{screen_name}/`
2. Create widgets folder: `presentation/screens/{screen_name}/widgets/`
3. Extract screen-specific widgets into separate files
4. Create Cubit if needed
5. Add route in `app.dart`
6. Add navigation call

### Widget Organization Pattern
```
lib/presentation/screens/
├── {screen_name}/
│   ├── {screen_name}_screen.dart  (Main screen file)
│   └── widgets/                    (Screen-specific widgets)
│       ├── {screen_name}_{widget_name}.dart
│       └── ...
```

## 🧪 Testing Strategy

### Unit Tests
- Models: JSON serialization
- Utils: Validators, formatters
- Cubits: State transitions

### Widget Tests
- Screens: Rendering
- Widgets: User interaction

### Integration Tests
- API calls: Mock responses
- Navigation: Route flow
- Polling: Timer behavior

## 📊 Performance Optimizations

1. **Image Caching**: `cached_network_image`
2. **Lazy Loading**: ListView.builder
3. **Pagination**: Server-side
4. **Debouncing**: Polling with fixed interval
5. **Minimal Rebuilds**: BLoC scoping
6. **Asset Optimization**: Web renderers

---

## 📁 File Structure

```
lib/
├── core/
│   ├── config/           # App configuration
│   ├── di/              # Dependency injection
│   ├── error/           # Error handling
│   ├── localization/    # Localization (easy_localization)
│   ├── network/         # Dio client setup
│   ├── theme/           # App theming
│   └── utils/           # Utilities
├── data/
│   ├── datasources/     # Remote data sources
│   ├── models/          # Data models with JSON serialization
│   └── repositories/    # Repository implementations
├── domain/
│   └── repositories/    # Repository interfaces
└── presentation/
    ├── bloc/            # State management (BLoC/Cubit)
    ├── screens/         # Screen files
    │   ├── home/
    │   │   ├── home_screen.dart
    │   │   └── widgets/
    │   │       ├── home_creation_form.dart
    │   │       ├── home_processing_card.dart
    │   │       └── home_result_view.dart
    │   ├── history/
    │   │   ├── history_screen.dart
    │   │   └── widgets/
    │   │       ├── history_header.dart
    │   │       ├── history_stats.dart
    │   │       ├── history_stat_card.dart
    │   │       ├── history_filter.dart
    │   │       └── history_filter_chip.dart
    │   └── job_detail/
    │       ├── job_detail_screen.dart
    │       └── widgets/
    │           └── job_detail_info_row.dart
    └── widgets/         # Shared widgets
        ├── common/      # Common widgets (loading, error, etc.)
        ├── image/       # Image-related widgets
        └── job/         # Job-related widgets
```

**This architecture ensures:**
- Maintainability
- Testability
- Scalability
- Separation of Concerns
- Clean Code Organization
- Widget Modularity

