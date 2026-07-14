# Trackwise Driver

Flutter client for drivers, couriers, and field employees. Authentication and
explicit foreground shift tracking are implemented.

## Backend contract

- Base URL: Spring Boot on port `8090`
- Login: `POST /api/v1/auth/login`
- Request: `{"username":"...","password":"..."}`
- Token field: `accessToken` (JWT Bearer)
- Current user: `GET /api/v1/auth/me`
- Roles: `ROLE_ADMIN`, `ROLE_PARTNER`, `ROLE_USER`
- Refresh token: not supported by the current backend
- Start shift: `POST /api/v1/tracking/sessions/start`
- Stop shift: `POST /api/v1/tracking/sessions/{id}/stop`
- Send position: `POST /api/v1/tracking/locations`
- Restore tracking status: `GET /api/v1/tracking/status`

The app stores only the JWT in iOS Keychain / Android encrypted secure storage.
Passwords are never persisted. A protected request returning `401` clears the
session.

## Run locally

Start the Spring Boot backend on port 8090, then from this directory run:

```bash
flutter pub get
flutter run
```

Without configuration, Android Emulator uses `http://10.0.2.2:8090` and iOS
Simulator uses `http://localhost:8090`.

For a physical device, use the computer's LAN address:

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8090
```

The phone and computer must be on the same network. Production builds must use
an HTTPS API URL.

Tracking starts only after the user presses **Start shift**. While the app is
open, accurate points are sent approximately every 10 seconds and after at
least 10 meters of movement. Background tracking is not enabled yet.
