# QR Access Scanner

A Flutter application that scans QR codes to provide access control for secured areas and facilities. The app validates QR codes against a simulated database and displays access results with user information and permitted areas.

## Features

- **QR Code Scanning**: Real-time QR code detection using the device camera
- **Access Control**: Validates scanned codes against a database of authorized users
- **User Information Display**: Shows detailed information about the scanned user
- **Access Level Management**: Different access levels (Admin, Manager, Employee, Contractor, Visitor)
- **Accessible Areas**: Displays areas that users can access based on their level
- **Permission Handling**: Proper camera permission management for Android and iOS
- **Modern UI**: Clean, Material Design 3 interface

## Screenshots

*Note: Add screenshots of your app here when available*

## Setup Instructions

### Prerequisites
- Flutter SDK (latest stable version)
- Android Studio or VS Code with Flutter extensions
- An Android device/emulator or iOS device/simulator

### Installation

1. **Clone or download the project**
   ```bash
   cd qr_access_scanner
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

### Platform-specific Setup

#### Android
- Camera permission is automatically configured in `android/app/src/main/AndroidManifest.xml`
- Minimum SDK version: 21 (Android 5.0)

#### iOS
- Camera permission is configured in `ios/Runner/Info.plist`
- Minimum iOS version: 11.0

## Usage

1. **Home Screen**: Tap "Start Scanning" to begin QR code scanning
2. **Scanner Screen**: Point your camera at a QR code. The app will automatically detect and process it
3. **Result Screen**: View the access result, user information, and accessible areas
4. **Navigation**: Use the action buttons to scan another code or return home

## Test QR Codes

You can test the app with these predefined access codes. Create QR codes with these values:

### Valid Access Codes

| QR Code | Name | Role | Access Level | Department | Valid Until |
|---------|------|------|--------------|------------|-------------|
| `EMP001` | John Doe | Employee | Employee | Engineering | 30 days from now |
| `EMP002` | Jane Smith | Manager | Manager | Operations | 30 days from now |
| `ADMIN001` | Admin User | Administrator | Admin | IT | 365 days from now |
| `VIS001` | Visitor Guest | Visitor | Visitor | Guest | 8 hours from now |
| `CON001` | Contract Worker | Contractor | Contractor | Maintenance | 7 days from now |

### Expired Code (for testing)
| QR Code | Name | Role | Access Level | Department | Status |
|---------|------|------|--------------|------------|--------|
| `EXP001` | Expired User | Former Employee | Employee | HR | Expired |

### Invalid Code
Any other QR code value will show as "Invalid access code"

## Access Levels and Areas

### Administrator (Admin)
- **Areas**: All Areas, Server Room, Executive Offices, Security Center, Building Management
- **Access Hours**: 24/7

### Manager
- **Areas**: Office Areas, Meeting Rooms, Department Offices, Break Rooms, Parking Garage
- **Access Hours**: 6 AM to 10 PM

### Employee
- **Areas**: General Office Areas, Meeting Rooms, Break Rooms, Parking Areas
- **Access Hours**: 7 AM to 7 PM

### Contractor
- **Areas**: Designated Work Areas, Service Corridors, Loading Dock
- **Access Hours**: 8 AM to 5 PM

### Visitor
- **Areas**: Reception Area, Public Meeting Rooms, Cafeteria
- **Access Hours**: 9 AM to 5 PM
- **Note**: Escort required

## Architecture

The app is structured with the following components:

- **Models**: Data classes for access results and user information
- **Services**: Access control logic and validation
- **Screens**: UI screens for home, scanner, and results
- **Permissions**: Camera permission handling

### Key Files

- `lib/main.dart` - App entry point and configuration
- `lib/screens/home_screen.dart` - Welcome screen with app information
- `lib/screens/qr_scanner_screen.dart` - QR code scanning interface
- `lib/screens/result_screen.dart` - Access result display
- `lib/models/access_result.dart` - Data models for access information
- `lib/services/access_control_service.dart` - Access validation logic

## Security Considerations

**Important**: This is a demonstration app with simulated data. For production use:

1. **Replace simulated database**: Connect to a real backend service
2. **Implement proper authentication**: Add user authentication and session management
3. **Encrypt communications**: Use HTTPS and encrypt sensitive data
4. **Add audit logging**: Log all access attempts for security monitoring
5. **Implement rate limiting**: Prevent abuse through scanning limits
6. **Add offline capability**: Handle network connectivity issues
7. **Use secure storage**: Store sensitive data securely on the device

## Dependencies

- `flutter`: Flutter framework
- `qr_code_scanner`: QR code scanning functionality
- `permission_handler`: Camera permission management

---

**Note**: This app requires camera access to function properly. Make sure to grant camera permissions when prompted.
