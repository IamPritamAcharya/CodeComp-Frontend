# 🎯 CodeComp – Real-Time Competitive Coding Frontend 🎯

![Flutter](https://img.shields.io/badge/Flutter-3.x-blue)
![Dart](https://img.shields.io/badge/Dart-Language-0175C2)
![Web](https://img.shields.io/badge/Platform-Web-orange)
![State Management](https://img.shields.io/badge/State-BLoC-blueviolet)
![Networking](https://img.shields.io/badge/HTTP-Dio-green)
![Realtime](https://img.shields.io/badge/WebSockets-STOMP-orange)
![Routing](https://img.shields.io/badge/Routing-GoRouter-red)
![Architecture](https://img.shields.io/badge/Architecture-Feature_Based-purple)

---

A modern Flutter web application for real-time 1v1 competitive coding, designed to work seamlessly with the CodeComp backend.

The frontend handles authentication, room lifecycle UI, real-time contest updates, and code submission, providing a smooth, responsive experience powered by WebSockets and reactive state management.

---

## Overview

CodeComp frontend is built using Flutter Web with a feature-based architecture and BLoC state management.

It connects to a distributed backend system and provides:

* Google OAuth login flow
* Room creation and joining
* Waiting room synchronization
* Real-time contest updates via WebSockets
* Code submission and result tracking
* Live leaderboard visualization

The app is designed to be reactive, scalable, and modular, ensuring clean separation of concerns and maintainability.

---

## Core Features

### Authentication

* Google OAuth2 login
* JWT-based session handling
* Automatic session restoration on refresh

---

### Room System

* Create private rooms with optional passwords
* Join rooms using Room ID + password
* Host-controlled contest start
* Waiting room UI with shareable credentials

---

### Contest Interface

* Problem list with dynamic selection
* Integrated code editor
* Submission handling
* Contest timer
* Live leaderboard updates

---

### Real-Time Updates

* WebSocket (STOMP) connection
* Live contest state synchronization
* Instant leaderboard refresh
* Submission result propagation

---

## Architecture

### High-Level Flow

```text
Flutter Web App → REST API (Spring Boot Backend) + WebSocket (STOMP)
```

---

### Frontend Architecture

```text
+------------------------------------------------------+
|                  Flutter Application                 |
|                                                      |
|  UI Layer (Pages & Widgets)                          |
|  - Login Page                                        |
|  - Home Page                                         |
|  - Room Pages                                        |
|  - Contest Page                                      |
|                                                      |
|  State Management (BLoC)                             |
|  - AuthBloc                                          |
|  - RoomBloc                                          |
|  - ContestBloc                                       |
|  - SubmissionBloc                                    |
|                                                      |
|  Services Layer                                      |
|  - API Services (Dio)                                |
|  - Socket Service (STOMP WebSocket)                  |
|                                                      |
|  Core Layer                                          |
|  - Routing (GoRouter)                                |
|  - Token Storage                                     |
|  - Network Config                                    |
+------------------------------------------------------+
```

---

## Tech Stack

| Layer            | Technology           |
| ---------------- | -------------------- |
| UI Framework     | Flutter Web          |
| Language         | Dart                 |
| State Management | BLoC                 |
| Routing          | GoRouter             |
| Networking       | Dio                  |
| Realtime         | WebSockets (STOMP)   |
| Auth Handling    | JWT + OAuth Redirect |

---

## System Design Principles

### Reactive State Management

The app uses the BLoC pattern to ensure:

* Predictable state transitions
* Clear separation between UI and logic
* Scalable event-driven architecture

---

### Feature-Based Structure

Each domain (auth, rooms, contest) is modularized with:

* Bloc
* Events
* States
* Services
* UI

---

### API + WebSocket Hybrid Model

The frontend combines:

* REST APIs → initial data loading
* WebSockets → real-time updates

This ensures:

* Fast initial render
* Low-latency live updates
* Reduced polling overhead

---

### Navigation Strategy

* Declarative routing using GoRouter
* Auth-aware route guards
* OAuth redirect handling via URL parsing

---

## Core Flows

---

### Authentication Flow

```text
User → Google OAuth → Backend → Redirect with token →
Frontend parses URL → Token stored → AuthBloc updated →
User redirected to Home
```

---

### Room Creation Flow

```text
User → Create Room →
Backend returns roomId + password →
Frontend navigates to Waiting Room →
Host shares credentials
```

---

### Join Room Flow

```text
User → Enter roomId + password →
Backend validates →
User joins room →
Redirect to Contest / Waiting
```

---

### Contest Flow

```text
Contest starts →
Frontend loads:
  - Room state
  - Problems
  - Leaderboard

WebSocket connects →
Live updates begin
```

---

### Submission Flow

```text
User writes code →
Submit →
Frontend sends API request →
Backend queues submission →
Status updates via WebSocket →
UI reflects verdict
```

---

## Realtime Communication

| Type      | Endpoint             |
| --------- | -------------------- |
| WebSocket | /ws/websocket        |
| Topic     | /topic/room/{roomId} |

---

## Routing

| Route              | Description            |
| ------------------ | ---------------------- |
| `/`                | Login page             |
| `/home`            | Dashboard              |
| `/create-room`     | Create room            |
| `/join-room`       | Join room              |
| `/waiting-room`    | Waiting room           |
| `/contest/:roomId` | Contest interface      |
| `/oauth-success`   | OAuth redirect handler |

---

## Environment Configuration

Example:

```text
BASE_URL=http://localhost:8081
WS_URL=ws://localhost:8081/ws/websocket
```

---

## Running the Project

### Prerequisites

* Flutter SDK (3.x)
* Chrome (for web)

---

### Run Locally

```bash
flutter pub get
flutter run -d chrome
```

---

## Integration with Backend

The frontend is tightly integrated with the CodeComp backend system:

* REST APIs for CRUD operations
* WebSocket for real-time contest state
* JWT for authenticated requests

---

## Current Status

* Authentication flow complete
* Room lifecycle implemented
* Contest UI functional
* WebSocket integration (not stable yet)
* Submission pipeline (in work)

---

## Future Improvements

* Monaco-based advanced code editor
* Syntax highlighting and themes
* Contest history UI
* Multi-language support
* Performance optimizations for large contests

---

## Author

**Pritam Acharya**
