# Pet Tracker App

A Flutter mobile application for tracking and managing pets' health, appointments, feeding, and activities.

## Features

- **Home Screen**: Overview of pets, latest activity, and quick actions
- **Pet Profiles**: Store basic pet information (name, age, breed, weight, photo)
- **Appointments**: Add/edit vet appointments with reminders
- **Feeding Tracker**: Log feeding times and portions
- **Activity Log**: Track walking/playtime durations
- **Notifications**: Daily reminders for feeding and appointments
- **Theme Support**: Light and dark mode

## Screenshots

*Screenshots will be added after the first build*

## Getting Started

### Prerequisites

- Flutter SDK (null safety enabled)
- Dart SDK
- Android Studio / Xcode for emulators

### Installation

1. Clone the repository
   ```
   git clone https://github.com/yourusername/pet_tracker.git
   ```

2. Navigate to the project directory
   ```
   cd pet_tracker
   ```

3. Install dependencies
   ```
   flutter pub get
   ```

4. Run the app
   ```
   flutter run
   ```

## Project Structure

```
lib/
├── main.dart                  # App entry point
├── models/                    # Data models
│   ├── pet.dart
│   ├── appointment.dart
│   ├── feeding.dart
│   └── activity.dart
├── providers/                 # State management
│   └── pet_provider.dart
├── screens/                   # UI screens
│   ├── home_screen.dart
│   ├── pet_profile_screen.dart
│   ├── add_pet_screen.dart
│   ├── add_appointment_screen.dart
│   ├── add_feeding_screen.dart
│   ├── add_activity_screen.dart
│   ├── appointments_screen.dart
│   ├── feedings_screen.dart
│   ├── activities_screen.dart
│   └── settings_screen.dart
├── services/                  # Business logic
│   ├── database_service.dart
│   ├── notification_service.dart
│   ├── theme_service.dart
│   └── dummy_data_service.dart
└── widgets/                   # Reusable UI components
    ├── pet_avatar.dart
    ├── pet_card.dart
    ├── appointment_card.dart
    ├── feeding_card.dart
    ├── activity_card.dart
    └── empty_state.dart
```

## Tech Stack

- **Frontend**: Flutter with Material Design 3
- **State Management**: Provider
- **Local Storage**: SQLite
- **Notifications**: flutter_local_notifications

## Future Enhancements

- Cloud synchronization
- Medication tracking
- Weight history charts
- Photo gallery
- Multiple user profiles
- Export data functionality

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Acknowledgments

- Flutter team for the amazing framework
- All the package authors used in this project
