<div align="center">

<img src="mobile/assets/images/logo_with_border_hd.png" alt="GreenyApp logo" width="120" />

# GreenyApp

**Monitoring, alerts and disease detection for indoor farms.**

Live sensor data per room · Threshold alerts with push notifications · Remote actuators with manual and autopilot modes · Plant disease detection from a photo

![Flutter](https://img.shields.io/badge/Flutter-3.7-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3-0175C2?logo=dart&logoColor=white)
![Node.js](https://img.shields.io/badge/Node.js-Express%205-339933?logo=node.js&logoColor=white)
![MongoDB](https://img.shields.io/badge/MongoDB-Mongoose-47A248?logo=mongodb&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-Auth%20%7C%20RTDB%20%7C%20FCM-FFCA28?logo=firebase&logoColor=black)
![Python](https://img.shields.io/badge/Python-YOLO%20%7C%20Flask-3776AB?logo=python&logoColor=white)

[Demo](#demo) · [Features](#features) · [Architecture](#architecture) · [Getting started](#getting-started) · [Engineering notes](#engineering-notes)

</div>

---

## Demo

<a href="https://www.youtube.com/watch?v=O1gRHrm-moo">
  <img src="https://img.youtube.com/vi/O1gRHrm-moo/maxresdefault.jpg" alt="Watch the GreenyApp demo on YouTube" width="720" />
</a>

▶️ [Watch the full walkthrough on YouTube](https://www.youtube.com/watch?v=O1gRHrm-moo)

## Overview

GreenyApp is the product platform of **Greeny Solutions**, a company that builds hydroponic indoor farms. A farmer owns several **rooms**. Each room has **sensors** of different types (temperature, humidity, pH, water level and so on) and **actuators** (water flow, nutrient A and B dosing, pH down).

The platform turns raw sensor streams into decisions a farmer can act on:

1. **See**: live readings for every room, updated in real time.
2. **Get warned**: for each sensor, the farmer sets a warning range and a critical range. When a reading crosses one of them, the matching alert is raised (`warning` or `critical`) and pushed to the phone within seconds.
3. **Act**: turn actuators on or off remotely, or let the room run in **autopilot**.
4. **Diagnose**: take a photo of a plant, and a computer-vision model identifies the disease.

It ships as a mobile app for farmers, a web admin dashboard, a REST and realtime API, and a Python inference service.

> I built this during my internship at Greeny Solutions and kept working on it as a freelancer. It is published here as a portfolio project with the company's permission.

## Features

| Domain | What it does |
|---|---|
| **Authentication** | Email/password login, JWT access and refresh tokens with rotation, secure token storage on the device, password reset with a 6-digit email code, `user` and `admin` roles |
| **Rooms and monitoring** | Several rooms per farmer, live sensor values streamed from Firebase Realtime Database, per-room sensor dashboards |
| **Thresholds** | Separate warning and critical min/max values per sensor and per room |
| **Alerts** | Server-side detection with debounce and hysteresis, `warning` and `critical` severities, `pending → active → resolved` lifecycle, history per room (resolved alerts are removed after 30 days by a TTL index) |
| **Push notifications** | Firebase Cloud Messaging to every device of the user (Android high-priority channel, APNs on iOS), plus an in-app alerts screen |
| **Actuators** | Remote control of water flow, nutrient A/B and pH down; `manual` or `autopilot` mode per room |
| **Disease detection** | Plant photo upload → YOLO model chosen by plant (basil, lettuce, strawberry, tomato) → disease and confidence score |
| **Support chat** | Realtime chat between farmers and admins over Socket.IO, with unread tracking |
| **Admin dashboard** | Flutter web app: farm-wide summary, rooms overview, active alerts, user conversations |

## Architecture

```mermaid
flowchart LR
    subgraph Clients
        M["📱 Mobile app<br/>Flutter"]
        W["🖥️ Web admin<br/>Flutter Web"]
    end

    subgraph Backend["Node.js API (Express 5)"]
        API["REST API<br/>/api/*"]
        RT["Socket.IO gateway<br/>chat"]
        AL["Alert engine<br/>RTDB listeners"]
    end

    subgraph Data
        MDB[("MongoDB<br/>users · rooms · thresholds<br/>alerts · actions · chat")]
        RTDB[("Firebase RTDB<br/>live sensor readings")]
    end

    AI["🧠 AI service<br/>Flask + YOLO"]
    FCM["Firebase Cloud Messaging"]
    IOT["🌱 Farm sensors<br/>(simulator in dev)"]

    M & W -- "HTTPS + JWT" --> API
    M & W <-- "WebSocket" --> RT
    M -. "live values" .-> RTDB
    IOT --> RTDB
    RTDB --> AL
    AL --> MDB
    AL --> FCM --> M
    API --> MDB
    API -- "images" --> AI
```

**Alert flow, end to end:** a sensor writes a reading to RTDB → the backend listener compares it with the sensor's warning and critical thresholds → a breach that lasts longer than the debounce window becomes an alert in MongoDB → FCM pushes a notification to every registered device → the app shows it in the system tray and in the alerts screen → the alert resolves once the reading is back inside the safe range by the hysteresis margin.

### Mobile app: Clean Architecture + BLoC

Each feature is split into three layers, and dependencies only point inward:

```
features/<feature>/
├── data/          # datasources (Dio, Firebase, Socket.IO), models (DTOs), repository implementations
├── domain/        # entities, repository contracts, use cases (pure Dart, no Flutter)
└── presentation/  # BLoCs, pages, widgets
```

- **State management:** `flutter_bloc`, with one BLoC per feature screen
- **Dependency injection:** `get_it` service locator
- **Networking:** `dio` client with typed error mapping and `dio_cache_interceptor`; access and refresh tokens kept in `flutter_secure_storage`
- **Navigation:** `go_router`, with redirects based on authentication state
- **One codebase, two apps:** `apps/mobile_user` and `apps/web_admin` share the `shared/` core (auth, network, DI, error handling)

### Backend: layered Express

```
routes → middlewares (JWT auth, role checks) → controllers → services → models (Mongoose)
```

Controllers stay thin and the business logic lives in services, so each service can be tested without HTTP. Imports use Node subpath aliases (`#services/*`, `#models/*`, ...) to avoid deep relative paths.

## Tech stack

| Layer | Technologies |
|---|---|
| Mobile and web | Flutter 3.7, Dart 3, flutter_bloc, get_it, Dio, go_router, Firebase (Auth, RTDB, Messaging), flutter_local_notifications, Socket.IO client, flutter_secure_storage, camera/image_picker |
| API | Node.js, Express 5 (ES modules), Mongoose, Firebase Admin SDK, jsonwebtoken, bcrypt, Multer, Nodemailer, Socket.IO |
| AI service | Python 3.10, Flask, Ultralytics YOLO, PyTorch, OpenCV |
| Data | MongoDB, Firebase Realtime Database |
| Tooling | PlantUML (design diagrams), Caddy (local HTTPS reverse proxy), Python sensor simulator |

## Repository structure

```
greenyapp/
├── mobile/        # Flutter app: mobile (farmer) and web (admin) targets
├── backend/       # Express REST API, Socket.IO gateway, alert engine
├── ai-server/     # Flask service and YOLO detectors (greenypy package)
├── simulator/     # Pushes realistic sensor data to RTDB for local development
└── docs/          # UML diagrams (use case, class, sequence) and model notes
```

## API overview

All routes are under `/api` and require a Bearer access token, except the auth routes.

| Resource | Endpoints |
|---|---|
| `auth` | `POST /login` · `POST /refresh-token` · `POST /logout` · `POST /reset-password` · `POST /verify-reset-code` |
| `rooms` | `GET /` · `POST /` · `GET /:roomId` · `PATCH /:roomId/mode` |
| `monitoring` | `GET /:roomId/sensors` |
| `thresholds` | `GET` · `POST` · `DELETE /rooms/:roomId` |
| `alerts` | `GET /:roomId` · `GET /:roomId/history` |
| `actions` | `GET /:roomId` · `PUT /:roomId/:name` |
| `notifications` | `POST /register` · `DELETE /:token` |
| `green-ai` | `POST /upload-images` · `POST /select-plant` · `POST /detect` |
| `chat` | conversations, messages and read receipts (user and admin views) |
| `admin` | `GET /dashboard/summary` · `GET /dashboard/rooms` · `GET /dashboard/active-alerts` |

## Getting started

### Prerequisites

- Flutter SDK 3.7 or later, and an Android emulator or a device
- Node.js 20 or later
- Python 3.10 (Conda recommended) for the AI service and the simulator
- A Firebase project (Auth, Realtime Database, Cloud Messaging) and a MongoDB instance (local or Atlas)

> No credentials are committed. Each service has an `.env.example`, and Firebase files have `*.example.json` templates.

### 1. Backend

```bash
cd backend
cp .env.example .env
# Firebase Console → Project settings → Service accounts → Generate new private key
# save it as backend/firebase/serviceAccountKey.json
npm install
npm run dev          # http://localhost:3000
```

### 2. Mobile and web app

```bash
cd mobile
cp .env.example .env
dart pub global activate flutterfire_cli
flutterfire configure          # generates lib/firebase_options.dart and google-services.json
flutter pub get
flutter run                    # mobile (farmer app)
flutter run -d chrome          # web admin
```

The API base URL is in `lib/core/constants/constants.dart`. The default is `10.0.2.2:3000`, which is how the Android emulator reaches your machine.

### 3. AI service (optional)

```bash
cd ai-server
conda create -n greeny310 python=3.10 && conda activate greeny310
pip install -r requirements.txt
cp .env.example .env
cp core/config/users_config.example.json core/config/users_config.json
python core/core.py
```

Trained weights are not included. See [docs/models.md](docs/models.md).

### 4. Sensor simulator (optional)

```bash
cd simulator
pip install -r requirements.txt
cp .env.example .env    # RTDB URL, room ids, user id
python simulate_monitoring.py
```

### Environment variables (backend)

| Variable | Purpose |
|---|---|
| `PORT` | HTTP port (default `3000`) |
| `MONGO_URI` | MongoDB connection string |
| `FIREBASE_DATABASE_REALTIME_URL` | Realtime Database URL |
| `ACCESS_TOKEN_SECRET` / `REFRESH_TOKEN_SECRET` | JWT signing secrets |
| `ACCESS_TOKEN_EXPIRE` / `REFRESH_TOKEN_EXPIRE` | Token lifetimes (for example `15m`, `7d`) |
| `JWT_ISSUER` / `JWT_AUDIENCE` | JWT claims checked by the middleware |
| `BCRYPT_COST` | Password hashing cost (default `12`) |
| `YOLO_SERVER_URL` | URL of the AI service |
| `SMTP_*` | Mail server for password reset codes |

## Engineering notes

A few decisions worth explaining:

- **Alert debounce and hysteresis.** Sensor readings are noisy. A breach only becomes an alert if it lasts longer than a debounce window, and an alert only resolves once the reading is back inside the safe range by a 5% margin. This stops alerts from flapping on and off around the threshold. All resulting writes go into a single MongoDB `bulkWrite`.
- **Split storage.** High-frequency readings live in Firebase RTDB, which streams them cheaply to clients. Durable business data (users, thresholds, alerts, actions, chat) lives in MongoDB, where it can be queried and indexed. A compound index serves the per-sensor alert lookups, and a partial TTL index removes resolved alerts after 30 days, so the collection doesn't grow forever.
- **Push with no polling.** The backend listens to RTDB changes and calls FCM itself, so the phone gets alerts even when the app is closed, without a polling loop.
- **Token security.** Short-lived access tokens and rotated refresh tokens. Refresh tokens are stored server-side so they can be revoked: each refresh revokes the previous one, and logout revokes the current one. On the device, tokens are kept in secure storage.
- **Inference as a separate service.** The YOLO models need Python and a GPU-friendly environment, so they run behind their own Flask API, and the Node backend proxies requests to it. Each plant has its own model, picked by a detector factory.

## Design documents

The PlantUML sources for the use case, class and sequence diagrams of the authentication module are in [`docs/diagrams`](docs/diagrams).

## Author

**Souheil Gandi**, Mobile and Backend Software Engineer
[GitHub](https://github.com/SouheilGandi)

## License

Copyright © Souheil Gandi and Greeny Solutions. All rights reserved. This code is published for portfolio purposes with permission from Greeny Solutions. See [LICENSE](LICENSE).
