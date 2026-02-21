# Zyguard - Safety First

A comprehensive safety and emergency response Flutter application.

## Features

### 🚨 SOS Emergency System
- **Long Press SOS Button**: Send emergency alerts to all guardians
- **Dual Messaging Options**: Choose between WhatsApp or SMS for emergency alerts
- **WhatsApp Integration**: Send emergency message via WhatsApp
- **SMS Integration**: Send emergency message via SMS app
- **Live Location Sharing**: Includes Google Maps link with current location
- **Real-time Tracking**: Continuous location updates when enabled
- **Guardian Management**: Add/remove trusted contacts

### 🌍 Real-time Location Sharing
- **Continuous Tracking**: Location updates every 10 meters or 30 seconds
- **Guardian Access**: Trusted contacts can view live location
- **Privacy Controls**: Enable/disable tracking as needed
- **Battery Optimized**: Smart updates to preserve battery life
- **High Accuracy GPS**: Precise location tracking for safety

### 📍 Location Services
- **Real-time Location Sharing**: Continuous live location tracking
- **Guardian Location Access**: Guardians can track users in real-time
- **Smart Location Updates**: Updates every 10 meters or 30 seconds
- **Location History**: Track and view location history
- **Google Maps Integration**: Direct links to current location

### 🔐 User Authentication
- Firebase Authentication
- User profile management
- Secure data storage

## How SOS Works

1. **Add Guardians**: First add trusted contacts in the Guardians section
2. **Enable Location**: Allow location permissions for accurate positioning
3. **Optional Live Tracking**: Enable real-time location sharing for continuous tracking
4. **Emergency Alert**: Long press the SOS button to choose messaging option
5. **Select Method**: Choose between WhatsApp or SMS for sending alerts
6. **Message Delivery**: All guardians receive message with:
   - Emergency alert notification
   - Your current location coordinates
   - Google Maps link for navigation
   - Live tracking status (if enabled)
   - Request for immediate help

## SOS Message Format

When SOS is triggered, guardians receive (via WhatsApp or SMS):

```
🚨 EMERGENCY ALERT 🚨

I am in DANGER and need immediate help!

Location: [Latitude], [Longitude]
Location Link: https://maps.google.com/?q=[coordinates]
🔴 LIVE TRACKING ACTIVE - I can be tracked in real-time

Please contact me immediately or call emergency services.

- Sent from Zyguard Safety App
```

*Note: Live tracking status only appears if real-time location sharing is enabled*

## Setup Instructions

1. Clone the repository
2. Run `flutter pub get` to install dependencies
3. Configure Firebase (add google-services.json)
4. Run the app with `flutter run`

## Required Permissions

- Location (Fine & Coarse)
- Internet access
- WhatsApp app installed for WhatsApp messaging
- SMS app available for SMS messaging

## Dependencies

- Firebase (Auth, Firestore, Storage)
- Geolocator (Location services)
- URL Launcher (WhatsApp & SMS integration)
- Google Fonts (UI styling)

## Getting Started

This project uses Flutter and Firebase for a complete safety solution.

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/).