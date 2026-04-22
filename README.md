# remote_icu_monitor

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Features

### 🏥 Central Dashboard
- **Real-time Patient Monitoring**: View all patients' vital signs on a single dashboard without physically checking individual ICU bed monitors
- **Patient Status Indicators**: Color-coded status (Green=Normal, Orange=Warning, Red=Critical)
- **Quick Vital Signs View**: Display heart rate, blood pressure, SpO₂, and temperature for each patient
- **Patient Cards**: Comprehensive patient information including bed number, admission date, and active status

### 🚨 Automatic Alert System

**🎯 Arduino-Sensor Driven Alerts Only**:
- Real-time monitoring of vital signs
- Instant alerts for critical thresholds
- Hardware alarms on Arduino devices
- No manual alerts - purely automated system

**Critical Thresholds** (🚨 Immediate action needed):
- Heart Rate: <50 or >150 BPM
- Temperature: >39°C
- SpO2: <90%
- Blood Pressure: >180/120 mmHg

**Warning Thresholds** (⚠️ Monitor closely):
- Heart Rate: <60 or >120 BPM
- Temperature: >38°C
- SpO2: <95%
- Blood Pressure: >160/100 mmHg

**Alert Management**: Acknowledge and resolve alerts with timestamps
**Push Notifications**: Local mobile notifications with distinct sounds for critical alerts
**SMS Alerts**: Automated SMS notifications to doctors on duty (via Twilio)
**Alert History**: Track all alerts with severity levels and resolution status

### 📊 Patient & Vitals Management
- **Patient Profiles**: Complete patient information including medical history and emergency contacts
- **Vital Signs Tracking**: Heart rate and temperature monitoring (primary focus)
- **Interactive Charts**: Real-time line graphs showing vital signs trends over time
- **Historical Data**: Store and visualize historical vital signs data with trend analysis
- **Real-time Updates**: Firebase Firestore real-time streaming for instant data synchronization

### 📋 Patient History
- **Event Logging**: Track admission, discharge, procedures, medications, and lab tests
- **Timeline View**: Chronological patient history with event descriptions
- **Notes System**: Add detailed notes to patient records

### 🔌 Arduino Integration
- **Hardware Communication**: Connect to Arduino sensors via HTTP REST API or Serial connection
- **Automated Data Collection**: Periodic vital signs data collection from hardware
- **Bed Management**: Support for multiple ICU beds with dedicated sensors

### 🔔 Notification System
- **Multi-Channel Alerts**: Local notifications and SMS
- **Smart Notifications**: Prioritize critical alerts
- **Do Not Disturb**: Acknowledge alerts to manage notification frequency

## Project Structure

```
lib/
├── models/               # Data models (Patient, Vitals, Alert, History)
├── services/             # Business logic
│   ├── patient_database_service.dart     # Firebase operations
│   ├── hardware_service.dart             # Arduino communication
│   ├── notification_service.dart         # Local notifications
│   └── sms_service.dart                  # Twilio SMS integration
├── providers/            # State management (Provider pattern)
│   ├── patient_provider.dart             # Patient state
│   ├── vitals_provider.dart              # Vitals data state
│   └── alert_provider.dart               # Alert management
├── screens/              # UI screens
│   └── dashboard_screen.dart             # Main monitoring dashboard
├── widgets/              # Reusable UI components
│   ├── patient_card_widget.dart          # Patient display card
│   └── alert_banner_widget.dart          # Alert notification widget
├── config/               # Configuration files
│   ├── firebase_config.dart              # Firebase initialization
│   ├── app_theme.dart                    # App styling
│   └── firebase_options.dart             # Firebase credentials
└── main.dart             # App entry point
```

## Technology Stack

- **Flutter**: Cross-platform mobile development
- **Firebase Firestore**: Real-time cloud database
- **Firebase Auth**: User authentication (optional)
- **Provider**: State management
- **Twilio**: SMS notifications
- **Flutter Local Notifications**: Push notifications
- **HTTP/Dio**: API communication

## Getting Started

### Prerequisites
- Flutter 3.7.2+
- Firebase project
- Twilio account (for SMS alerts - optional)
- Arduino with sensor setup

### Setup Instructions

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd remote_icu_monitor
   ```

2. **Firebase Setup**
   - Follow the detailed instructions in [FIREBASE_SETUP.md](FIREBASE_SETUP.md)
   - Configure `lib/config/firebase_options.dart` with your credentials

3. **Install Dependencies**
   ```bash
   flutter pub get
   ```

4. **Configure Hardware (Optional)**
   - Update hardware server URL in the app settings
   - Arduino should provide a REST API endpoint

5. **Configure SMS Alerts (Optional)**
   - Set up Twilio account and credentials
   - Initialize in `main.dart`

6. **Run the Application**
   ```bash
   flutter run
   ```

## Environment Setup

### Android Setup
1. Place `google-services.json` in `android/app/`
2. Update `android/build.gradle` if needed
3. Ensure Android SDK 21+ is installed

### iOS Setup
1. Place `GoogleService-Info.plist` in Xcode project
2. Run `pod install` in `ios/` directory
3. Open `ios/Runner.xcworkspace` in Xcode

## Usage

### Adding Patients
1. Tap the **+** button on the dashboard
2. Fill in patient information
3. Assign bed number
4. Patient is automatically added to real-time monitoring

### Monitoring Vitals
- Vitals automatically sync from hardware
- Status indicators show patient condition
- Tap a patient card for detailed view

### Responding to Alerts
1. Tap the notification bell icon
2. Review active alerts
3. Acknowledge or resolve each alert
4. SMS sent automatically for critical alerts

### Patient History
- Access from patient detail screen
- View timeline of medical events
- Add notes and procedures

## Firebase Firestore Schema

```
patients/{patientId}
├── Personal Information
├── vitals (subcollection)
│   └── {vitalId}
│       ├── Heart Rate
│       ├── Blood Pressure
│       ├── SpO₂ & Temperature
│       └── Timestamp
└── patient_history (subcollection)
    └── {eventId}
        ├── Event Type
        ├── Description
        └── Timestamp
```

## 🔌 Arduino Integration

Your Flutter app is **fully ready** for Arduino ICU monitoring! Here's the complete setup:

### System Architecture

```
Arduino Sensors → ESP32 WiFi → REST API → Flutter App → Firebase → Doctor Alerts
```

### Arduino Setup

1. **Upload the Arduino code** (`arduino_code.ino`) to your ESP32/ESP8266
2. **Configure WiFi** in the Arduino code:
   ```cpp
   const char* ssid = "YOUR_WIFI_SSID";
   const char* password = "YOUR_WIFI_PASSWORD";
   ```
3. **Connect sensors** to the appropriate pins
4. **Power on** the Arduino - it will show its IP address in Serial Monitor

### Flutter App Configuration

1. **Install dependencies**:
   ```bash
   flutter pub get
   ```

2. **Configure Arduino Server URL**:
   - Go to Settings → Arduino Server URL
   - Enter your Arduino's IP: `http://192.168.1.100:80`

### Arduino REST API Endpoints

The Arduino exposes these endpoints:

- **GET** `/health` - Connection check
- **GET** `/beds` - List available bed numbers
- **GET** `/vitals/{bedNumber}` - Get latest vitals for a bed
- **POST** `/alarm` - Trigger bed alarm
- **POST** `/alarm/clear` - Clear bed alarm

### Real-Time Monitoring Flow

1. **Arduino collects sensor data** every 30 seconds
2. **Flutter app polls Arduino** via HTTP requests
3. **Vitals saved to Firebase** with automatic alerts
4. **Doctors receive notifications** for critical conditions
5. **Hardware alarms trigger** on Arduino when needed

### Alert System

**Critical Alerts** (🚨 Immediate action needed):
- Heart Rate: < 50 or > 150 BPM
- Temperature: > 39°C
- SpO2: < 90%
- Blood Pressure: > 180/120 mmHg

**Warning Alerts** (⚠️ Monitor closely):
- Heart Rate: < 60 or > 120 BPM
- Temperature: > 38°C
- SpO2: < 95%
- Blood Pressure: > 160/100 mmHg

### Testing the Integration

1. **Start the app** and add a patient with a device ID
2. **Configure Arduino URL** in settings
3. **Monitor Serial output** on Arduino for connection status
4. **Check Firebase** for real-time vitals updates
5. **Test alerts** by adjusting sensor thresholds

### Hardware Requirements

- **ESP32 or ESP8266** microcontroller
- **Heart Rate Sensor** (MAX30102 recommended)
- **Temperature Sensor** (DS18B20)
- **SpO2 Sensor** (integrated with heart rate sensor)
- **Buzzer** for audible alarms
- **LED** for visual indicators
- **WiFi connection** in ICU environment

### Network Considerations

- Ensure Arduino and Flutter device are on the same WiFi network
- Consider using a dedicated IoT network for better security
- Monitor network latency for real-time requirements
- Implement reconnection logic for network interruptions

This system enables **remote ICU monitoring** where doctors can receive instant notifications about patient conditions even when not physically present at the bedside!

## API Integration

### Patient API
```dart
final patientProvider = context.read<PatientProvider>();
await patientProvider.addPatient(patient);
await patientProvider.updatePatient(patient);
```

### Vitals API
```dart
final vitalsProvider = context.read<VitalsProvider>();
vitalsProvider.listenToPatientVitals(patientId);
await vitalsProvider.saveVitals(vitals);
```

### Alert API
```dart
final alertProvider = context.read<AlertProvider>();
await alertProvider.createAlert(
  patientId: 'p1',
  patientName: 'John Doe',
  severity: AlertSeverity.critical,
  message: 'Oxygen saturation critically low',
);
```

## Vital Signs Thresholds

| Vital | Critical Low | Warning Low | Normal | Warning High | Critical High |
|-------|--------------|-------------|--------|--------------|---------------|
| Heart Rate (BPM) | <40 | <50 | 50-100 | >100 | >120 |
| SpO₂ (%) | <90 | <95 | ≥95 | - | - |
| Temperature (°C) | <35 | <36 | 36-37.5 | >38.5 | >39 |
| Systolic BP (mmHg) | <90 | <100 | 100-160 | >160 | >180 |
| Blood Glucose (mg/dL) | <70 | - | 70-400 | - | >400 |

## Configuration

### App Settings
Edit `lib/config/firebase_options.dart` to update:
- Firebase project credentials
- API keys
- Storage bucket

### Notification Settings
Modify in `lib/services/notification_service.dart`:
- Channel names and descriptions
- Sound preferences
- Vibration patterns

## Security Considerations

1. **Firebase Rules**: Restrict access to authenticated users only
2. **API Keys**: Never commit credentials to version control
3. **Data Privacy**: Comply with HIPAA/medical data regulations
4. **Authentication**: Implement login for doctors/staff
5. **Audit Logs**: Track who accessed/modified patient data

## Performance Optimization

- Real-time Firestore streaming for low latency
- Pagination for historical data
- Efficient Widget rebuilding with Provider
- Image optimization and lazy loading

## Troubleshooting

### Firebase Connection Issues
- Verify internet connection
- Check Firebase security rules
- Confirm project ID and API keys
- Review Firebase console logs

### Notifications Not Working
- Check notification permissions
- Verify Firebase Cloud Messaging setup
- Test with production APK on Android

### No Vitals Data
- Confirm Arduino server is running
- Check network connectivity
- Verify hardware service URL configuration

## Contributing

1. Create a feature branch
2. Make your changes
3. Test thoroughly
4. Submit a pull request

## License

This project is licensed under the MIT License - see LICENSE file for details.

## Support

For issues, questions, or feature requests:
- Create an issue in the repository
- Contact the development team
- Check documentation and FAQ

## Future Enhancements

- [ ] Multi-doctor support with role-based access
- [ ] Detailed vitals charts and trends
- [ ] Predictive alerts using ML
- [ ] Video integration with bed cameras
- [ ] Voice commands for hands-free operation
- [ ] Integration with hospital EHR systems
- [ ] Mobile app offline support
- [ ] Advanced reporting and analytics

---

**Last Updated**: March 2026  
**Version**: 1.0.0  
**Status**: Development
