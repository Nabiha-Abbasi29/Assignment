# Assignment – Course Management App (Flutter)

## Branch
`feature/course-api-integration`

## API Used
[JSONPlaceholder](https://jsonplaceholder.typicode.com/) — `/posts` endpoint  
Posts map to **Courses**: `title` → course title, `body` → description, `id` → course ID.

## Documentation Referenced
- [Flutter HTTP package docs](https://pub.dev/packages/http)
- [JSONPlaceholder guide](https://jsonplaceholder.typicode.com/guide/)
- [Flutter State Management (setState)](https://docs.flutter.dev/data-and-backend/state-mgmt/ephemeral-vs-app)

## Features Implemented
| Operation | HTTP Method | Endpoint |
|-----------|-------------|----------|
| Fetch Courses | GET | `/posts?_limit=10` |
| Add Course | POST | `/posts` |
| Update Course | PUT | `/posts/{id}` |
| Delete Course | DELETE | `/posts/{id}` |

## Architecture
```
lib/
├── models/
│   └── course.dart          # Course data model
├── services/
│   └── course_service.dart  # All API calls (service layer)
├── Screens/
│   ├── courses_screen.dart  # CRUD UI screen
│   ├── dashboard.dart       # Updated dashboard
│   ├── login.dart
│   └── register.dart
├── validator.dart
└── main.dart
```

## State Handling
- **Loading state**: `CircularProgressIndicator` shown during all API calls
- **Success state**: List updates immediately after each CRUD operation
- **Error state**: Red error card with Retry button on fetch failure; SnackBar for operation errors

## Screenshots
_(Add screenshots after running the app)_

## Getting Started

```bash
git clone https://github.com/Nabiha-Abbasi29/Assignment
cd Assignment
git checkout feature/course-api-integration
flutter pub get
flutter run
```
