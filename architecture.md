# SmartDoz — Architecture Document

## Architectural Style

SmartDoz uses **Clean Architecture** layered over an **Event-Driven Backend** pattern.

- **Client (Flutter):** Presentation → Domain → Data (strict unidirectional dependency)
- **Backend (Firebase):** Firestore document mutations trigger Cloud Functions; functions are the sole writers of derived/aggregated data
- **Integration layer:** Services (Notification, OCR, Voice, FCM) sit outside the Clean Architecture layer boundary and are injected via dependency injection

---

## Layer Definitions

```
┌─────────────────────────────────────────────┐
│              PRESENTATION LAYER              │
│  Screens · Widgets · BLoC/Cubit/ChangeNotif │
│  Reads: domain entities via use cases        │
│  Writes: via use case method calls only      │
└───────────────────┬─────────────────────────┘
                    │ depends on
┌───────────────────▼─────────────────────────┐
│                DOMAIN LAYER                  │
│  Entities · Repository Interfaces · UseCases │
│  Pure Dart — zero Flutter/Firebase imports   │
└───────────────────┬─────────────────────────┘
                    │ depends on (via interface)
┌───────────────────▼─────────────────────────┐
│                 DATA LAYER                   │
│  Repository Implementations · DTOs · Models  │
│  Datasources: Firestore · Local Cache        │
└─────────────────────────────────────────────┘
```

**Hard rule:** `presentation/` never imports `data/` directly.  
`domain/` has zero framework dependencies.

---

## Module Architecture Map

```
Module 1 ──writes──► medications/ · schedules/ · users/
         ◄──reads─── (consumed by Modules 2, 6, 7)

Module 2 ──writes──► reminders/ · doseEvents/
         ──reads───► schedules/ · medications/ · personalizationParams/
         ──sends───► Local Notifications · FCM (via Module 6)

Module 3 ──reads───► medications/ · schedules/
         ──calls───► Gemini Flash API (3 trigger conditions only, cache-first)
         ──writes──► interactions/ · ai_summaries/

Module 4 ──writes──► ocrJobs/ · ocrResults/ · (medications/ after confirmation)
         ──reads───► Cloud Storage

Module 5 ──reads───► reminders/ · medications/
         ──writes──► doseEvents/ (via Module 2 use cases)

Module 6 ──writes──► doseEvents/ · analyticsDaily/
         ──reads───► reminders/

Module 7 ──reads───► doseEvents/ · analyticsDaily/
         ──writes──► personalizationParams/ · escalationEvents/
         ──reads───► personalizationParams/ (Module 2 reads)
```

---

## Flutter Project Structure

```
lib/
├── main.dart
├── app/
│   ├── router.dart               # GoRouter / auto_route config
│   ├── theme.dart                # ThemeData
│   └── di.dart                   # Dependency injection setup (get_it)
│
├── presentation/
│   ├── auth/
│   │   ├── login_screen.dart
│   │   └── register_screen.dart
│   ├── medications/
│   │   ├── medication_list_screen.dart
│   │   └── add_edit_medication_screen.dart
│   ├── reminders/
│   │   ├── calendar_screen.dart
│   │   └── reminder_detail_screen.dart
│   ├── ocr/
│   │   ├── camera_screen.dart
│   │   └── ocr_review_screen.dart
│   ├── analytics/
│   │   └── adherence_dashboard_screen.dart
│   ├── voice/
│   │   └── voice_assistant_screen.dart
│   └── settings/
│       └── settings_screen.dart
│
├── domain/
│   ├── entities/
│   │   ├── user.dart
│   │   ├── medication.dart
│   │   ├── reminder.dart
│   │   ├── dose_event.dart
│   │   ├── ocr_job.dart
│   │   └── analytics_daily.dart
│   ├── repositories/
│   │   ├── auth_repository.dart
│   │   ├── medication_repository.dart
│   │   ├── reminder_repository.dart
│   │   ├── dose_event_repository.dart
│   │   └── analytics_repository.dart
│   └── usecases/
│       ├── auth/
│       │   ├── sign_in_use_case.dart
│       │   └── register_use_case.dart
│       ├── medications/
│       │   ├── add_medication_use_case.dart
│       │   ├── update_medication_use_case.dart
│       │   └── delete_medication_use_case.dart
│       ├── reminders/
│       │   ├── acknowledge_reminder_use_case.dart
│       │   ├── snooze_reminder_use_case.dart
│       │   └── get_reminders_for_day_use_case.dart
│       ├── ocr/
│       │   ├── submit_ocr_job_use_case.dart
│       │   └── confirm_ocr_result_use_case.dart
│       └── analytics/
│           └── get_adherence_metrics_use_case.dart
│
├── data/
│   ├── repositories/
│   │   ├── auth_repository_impl.dart
│   │   ├── medication_repository_impl.dart
│   │   ├── reminder_repository_impl.dart
│   │   ├── dose_event_repository_impl.dart
│   │   └── analytics_repository_impl.dart
│   ├── datasources/
│   │   ├── remote/
│   │   │   ├── firestore_medication_datasource.dart
│   │   │   ├── firestore_reminder_datasource.dart
│   │   │   └── firestore_analytics_datasource.dart
│   │   └── local/
│   │       └── hive_cache_datasource.dart
│   └── models/
│       ├── medication_model.dart
│       ├── reminder_model.dart
│       └── dose_event_model.dart
│
├── services/
│   ├── notification/
│   │   ├── local_notification_service.dart   # flutter_local_notifications
│   │   └── notification_scheduler.dart
│   ├── ocr/
│   │   └── ml_kit_ocr_service.dart
│   ├── voice/
│   │   ├── tts_service.dart
│   │   └── stt_service.dart
│   └── fcm/
│       └── fcm_token_service.dart
│
└── utils/
    ├── rrule/
    │   ├── rrule_parser.dart
    │   └── rrule_generator.dart
    ├── fsm/
    │   └── reminder_fsm.dart
    └── constants/
        ├── firestore_paths.dart
        └── app_constants.dart
```

---

## Backend Cloud Functions

```
functions/
├── src/
│   ├── ocr/
│   │   └── processOcrJob.ts         # Storage finalize → ML Kit → ocrResults
│   ├── reminders/
│   │   ├── onScheduleUpsert.ts      # medications onCreate → reminders batch
│   │   └── dispatchReminders.ts     # Cloud Scheduler (1–5 min) → FCM push
│   ├── analytics/
│   │   └── updateAnalytics.ts       # doseEvents onCreate → analyticsDaily
│   ├── personalization/
│   │   └── evaluatePersonalization.ts  # analyticsDaily onUpdate → personalizationParams
│   └── escalation/
│       └── sendEscalationNotification.ts  # personalizationParams onUpdate → caregiver FCM
└── package.json
```

### Cloud Function Trigger Map

| Function | Trigger | Max Hop |
|----------|---------|---------|
| `processOcrJob` | Cloud Storage finalize | Hop 1 |
| `onScheduleUpsert` | `medications` onCreate | Hop 1 |
| `dispatchReminders` | Cloud Scheduler (pull) | — |
| `updateAnalytics` | `doseEvents` onCreate | Hop 1 |
| `evaluatePersonalization` | `analyticsDaily` onUpdate | Hop 2 |
| `sendEscalationNotification` | `personalizationParams` onUpdate | Hop 2 |

> **Hard rule:** No function output triggers another function. Max chain depth = 2 hops.

---

## Reminder System — Hybrid Architecture

```
┌─────────────────────────────────────────────────────────┐
│                   PRIMARY PATH                          │
│  RRULE generation → flutter_local_notifications         │
│  OS-scheduled, offline-capable, pre-calculated batch    │
│  Handles: PENDING → NOTIFIED → SNOOZED / ACKED          │
└─────────────────────────────────────────────────────────┘
                          │
                          │ fallback / sync
                          ▼
┌─────────────────────────────────────────────────────────┐
│                  SECONDARY PATH                          │
│  Cloud Scheduler (1–5 min) → dispatchReminders          │
│  → FCM push                                             │
│  Handles: cross-device sync, MISSED marking, escalation │
└─────────────────────────────────────────────────────────┘
```

**Scalability:** Local notifications eliminate per-reminder server jobs.  
Cloud layer handles only sync and escalation — O(users) not O(reminders).

---

## OCR Pipeline — Strict Sequential Flow

```
1. Camera capture (Flutter)
        ↓
2. Upload → Cloud Storage + ocrJobs/{jobId} created (status: queued)
        ↓
3. Cloud Storage finalize → processOcrJob trigger
        ↓
4. ML Kit OCR → raw text
        ↓
5. Rule-based parsing (name, dosage, frequency, schedule)
        ↓
6. Fuzzy validation per field (Levenshtein, top-K candidates)
        ↓
7. ocrResults/{resultId} written (status: pending_user_confirmation)
        ↓
8. Flutter real-time listener → review/edit UI presented to user
        ↓
9. *** USER CONFIRMS OR REJECTS (MANDATORY — NO BYPASS) ***
        ↓ (only on confirm)
10. medications/ + schedules/ documents created
        ↓
11. onScheduleUpsert → reminder rolling-window generation
```

---

## State Management Strategy

| Layer | Pattern |
|-------|---------|
| Auth state | `StreamProvider` / `ChangeNotifier` |
| Medication list | `BLoC` / `Cubit` |
| Reminder calendar | `BLoC` with Firestore stream |
| OCR job status | `StreamBuilder` on Firestore real-time |
| Analytics | `FutureProvider` (pre-computed, read-only) |
| Voice assistant | `ChangeNotifier` |

---

## Dependency Injection

`get_it` + `injectable` used for DI.  
All repositories registered as `LazySingleton`.  
Services registered as `Singleton`.  
Use cases registered as `Factory`.

---

## Key Third-Party Packages

| Package | Purpose |
|---------|---------|
| `firebase_auth` | Authentication |
| `cloud_firestore` | Database |
| `firebase_storage` | OCR image storage |
| `firebase_messaging` | FCM push |
| `flutter_local_notifications` | OS-level local reminders |
| `google_mlkit_text_recognition` | OCR text extraction |
| `flutter_tts` | Text-to-Speech |
| `speech_to_text` | Speech-to-Text |
| `rrule` | RFC 5545 RRULE parsing |
| `get_it` + `injectable` | Dependency injection |
| `go_router` | Navigation |
| `freezed` | Immutable entities / sealed classes |
| `hive` | Local cache |

---

## Security Architecture

- **Firestore Security Rules:** All reads/writes gated on `request.auth.uid == resource.data.uid`
- **Cloud Functions:** Admin SDK used; bypasses client rules
- **OCR images:** Cloud Storage rules require authenticated user + path matches UID
- **Caregiver notifications:** Sent only when `escalationSettings.enabled == true` in `personalizationParams/{uid}`
- **No API keys in Flutter client:** Gemini Flash calls made exclusively from Cloud Functions
- **doseEvents:** Firestore rules deny update/delete on this collection; insert-only

---

## Non-Functional Requirements

| Requirement | Target |
|-------------|--------|
| Cold start (login → home) | < 2 seconds |
| Local notification delivery accuracy | ± 30 seconds |
| OCR processing time (end-to-end) | < 5 seconds |
| Adherence dashboard load | < 1 second (pre-computed) |
| Offline capability | Auth state + local notifications + cached medications |
| Minimum iOS version | iOS 14+ |
| Minimum Android version | Android 8.0 (API 26) |
