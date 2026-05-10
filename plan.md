# SmartDoz — Project Plan

**University:** Ondokuz Mayıs University, Computer Engineering Department  
**Stack:** Flutter (Dart) · Firebase (Spark-compatible; Cloud Functions optional) · Google ML Kit · Groq API (LLaMA 3.3-70B)  
**Architecture:** Clean Architecture + client-orchestrated events (Phases 6–9 use no server schedulers)  
**Team Size:** 2–3 developers  
**Active Branch:** `feature/login`

---

## Project Vision

SmartDoz is an intelligent medication management system designed to help patients — including elderly and visually impaired users — track, confirm, and be reminded of their medication schedules. The system combines local-first notifications, AI-assisted drug interaction checking, OCR-based label reading, and adaptive personalization, all within a strictly non-clinical, privacy-respecting framework.

---

## Development Phases

### Phase 1 — Firebase Auth + User Profile (`feature/login`)
**Goal:** Establish secure identity foundation for all subsequent modules.

**Deliverables:**
- Firebase Authentication integration (email/password + Google Sign-In)
- ID token management; no custom crypto
- `users/{uid}` Firestore document creation on first login
- User profile fields: `email`, `displayName`, `notificationPrefs`, `caregiverContact`, `createdAt`
- Basic auth state routing (splash → login → home)
- FCM token registration and storage in `fcm_tokens/{uid}`

**Acceptance criteria:**
- User can register, log in, and log out
- Profile document created in Firestore on registration
- Auth state persists across app restarts
- Unauthenticated routes are protected

---

### Phase 2 — Medication CRUD + Firestore Schema (`feature/medications`)
**Goal:** Allow users to create and manage medication records manually.

**Deliverables:**
- `medications/{medId}` collection with full schema
- `schedules/{scheduleId}` document creation alongside each medication
- Stock management fields: `initial`, `perDose`, `current`, `minThreshold`, `lastUpdated`
- Medication list screen + add/edit screens
- Domain entities: `Medication`, `Stock`
- Repository interface + Firestore implementation

**Acceptance criteria:**
- CRUD operations on medications
- Stock fields persisted and displayed
- Source field set to `manual` for user-entered medications

---

### Phase 3 — RRULE Generation + Local Reminder Scheduling (`feature/reminders`)
**Goal:** Generate and schedule dose reminders using RFC 5545 RRULE strings.

**Deliverables:**
- RRULE parser utility (`lib/utils/rrule/`)
- Rolling-window reminder generation (batch, not continuous)
- `reminders/{reminderId}` documents with FSM status field
- `flutter_local_notifications` integration (OS-level scheduling)
- Calendar view: daily/weekly, color-coded by dose status
- FSM helper: `PENDING → NOTIFIED → SNOOZED / ACKED / MISSED`
- `onScheduleUpsert` Cloud Function stub

**Acceptance criteria:**
- Reminders appear in OS notification tray at scheduled times
- Calendar reflects real-time reminder status
- Snooze reschedules correctly; old notification cancelled

---

### Phase 3.5 — Stock Control + Low-Stock Notifications (`feature/reminders`)
**Goal:** Decrement medication stock on each TAKEN dose event and alert the user when stock falls below the minimum threshold.

**Deliverables:**
- `DecrementStockUseCase`: decrements `stock.current` by `stock.perDose` on each ACKED reminder
- Stock is decremented client-side on the TAKEN action; floor is 0
- Low-stock local notification when `stock.current <= stock.minThreshold`
- Out-of-stock local notification when `stock.current == 0`
- `StockNotificationService`: triggers `flutter_local_notifications` on threshold breach
- Stock indicator badge on medication list screen (amber = low, red = empty)

**Acceptance criteria:**
- Stock never goes below 0
- Low-stock notification fires exactly once per threshold breach (not on every dose)
- Out-of-stock notification fires when stock reaches 0
- Stock decrement does NOT affect reminder FSM state (independent operation)
- No automatic medication re-order or external API calls

---

### Phase 4 — OCR Pipeline + User Confirmation UI (`feature/ocr`)
**Goal:** Allow medication labels to be scanned; extracted data requires mandatory user confirmation before any record is created.

**Deliverables:**
- Camera capture screen
- Cloud Storage upload + `ocrJobs/{jobId}` document creation
- `processOcrJob` Cloud Function: ML Kit OCR → rule-based parsing → fuzzy validation
- `ocrResults/{resultId}` written with `status: pending_user_confirmation`
- Flutter real-time listener → review/edit/confirm screen
- Medication record only created after explicit user confirmation
- `source` field set to `ocr` on confirmed medications

**Acceptance criteria:**
- OCR result never auto-creates a medication record
- All extracted fields are editable before confirmation
- Fuzzy match candidates shown per field
- Rejected OCR results do not affect medications collection

---

### Phase 5 — AI Drug Summarization + Interaction + Conflict Detection (`feature/ai-interaction`)
**Goal:** Detect near-time scheduling conflicts and provide AI-generated interaction information on explicit triggers only. Additionally, make complex medication leaflets (prospektüs) understandable using Groq/LLaMA summarization with strict trigger controls.

**Deliverables:**
- Near-time conflict detection algorithm (O(n log n) line sweep, 10–15 min threshold)
- Groq API (LLaMA 3.3-70B) integration as default model with strict trigger conditions (3 cases only)
- Rule-based precheck + cache-first flow (AI call only when needed)
- Safety disclaimer template wrapping all AI output
- Informational-only output; no binary risk verdicts
- `interactions/` and `ai_summaries/` result caching in Firestore to reduce API calls
- Token-budgeted prompt templates (short JSON output, bounded response length)
- UI component to present AI-generated medication summaries to the user

**Acceptance criteria:**
- Conflict warning shown when two doses are scheduled within threshold
- Groq API called only on: new medication added, conflict detected, explicit user query
- All output includes fixed safety disclaimer
- No clinical language in any output
- User can view a simplified, AI-generated summary of their medication's leaflet on the mobile UI

---

### Phase 6 — Caregiver Awareness + MISSED Pipeline (Spark, no Cloud Functions) (`feature/notifications`)
**Goal:** After Phase 3 local reminders, implement **grace-period MISSED detection** on the patient device and **notify the caregiver without a server FCM sender** by using **Firestore as the signal channel** (real-time listener → local notification on the caregiver app). No Blaze billing required.

**Design (preserves Clean Architecture):**
- **Domain:** `MarkMissedUseCase` (or equivalent) encapsulates: load reminder by id → if status is still actionable (`PENDING` / `NOTIFIED`) after grace → transition `reminders/` to `MISSED`, optionally append **`escalationEvents/`** for caregiver relay (behavioral payload only; Rule 7).
- **Data:** Repository implementations perform Firestore reads/writes; caregiver path uses the same `escalationEvents` schema with consent gates.
- **Services:** `services/background/missed_reminder_task.dart` — platform background entry point calling the use case (no business logic in the callback beyond wiring).

**Deliverables:**

1. **Background scheduling (`workmanager` + platform notes)**  
   - Register a **one-off** task when a reminder row is committed (unique tag per `reminderId`, e.g. `missed_check_$reminderId`).  
   - **Earliest run:** `plannedAt + notificationPrefs.missedGraceMinutes` (not a fixed 30 minutes—user-selectable 15 / 30 / 60).  
   - Task handler: read `reminders/{reminderId}`; if still `PENDING` or `NOTIFIED`, invoke **MarkMissedUseCase**.  
   - **Android:** WorkManager as primary. **iOS:** document constraints (`workmanager` / `BGTaskScheduler` limitations); fallback: MISSED reconciliation on app resume + notification callbacks where Phase 6 cannot schedule reliably.

2. **Firestore relay (caregiver notification without server push)**  
   - On MISSED (when caregiver escalation is enabled and consent allows), patient client writes **`escalationEvents/{eventId}`** with behavioral-only fields (Rule 7).  
   - Caregiver app uses a **Firestore snapshot listener** (filtered query by linked caregiver identity—see `firebase_schema.md`) and triggers **`flutter_local_notifications`** on the caregiver device. **No FCM server key** is required for this path.

3. **Caregiver FCM token on patient profile (optional / forward-looking)**  
   - Store **`users/{patientUid}.caregiverContact.fcmToken`** (and refresh on caregiver app launch) if you later add hybrid delivery; the Spark relay works with listener + local notification alone.

4. **Notification preferences UI** (`presentation/settings/notification_preferences_screen.dart`)  
   - Toggles and values persisted to **`users.notificationPrefs`**: missed follow-up enabled, caregiver notify enabled, grace delay (15 / 30 / 60 minutes). Background task reads these prefs before scheduling or executing checks.

**Suggested file layout (aligned with your draft):**
```
lib/
├── services/background/missed_reminder_task.dart
├── domain/usecases/reminders/mark_missed_use_case.dart
├── data/repositories/ (escalation / reminder implementations as needed)
└── presentation/settings/notification_preferences_screen.dart
```

**Acceptance criteria:**
- MISSED is applied only when grace elapsed and reminder was never ACKED/SNOOZED to completion; idempotent where possible (no duplicate `escalationEvents` for the same dose window when prefs disallow).
- Caregiver receives a **local** notification only when consent + prefs allow; message content is **behavioral only**.
- No Cloud Functions or Cloud Scheduler dependency.

**Note on `doseEvents`:** Legacy docs stated no row for pure MISSED. Prefer **`reminders.status = MISSED` + `escalationEvents`** for caregiver analytics. If the team also wants a **`doseEvents` append-only system row** for MISSED, extend the schema and relax Rule 8 wording in a dedicated ADR—do not bypass immutability silently.

---

### Phase 7 — Analytics + Dashboard (client aggregation, Spark) (`feature/analytics`)
**Goal:** Adherence insights **without** an `updateAnalytics` Cloud Function.

**Design:** Aggregations are implemented in the **domain layer** (pure Dart) from `doseEvents` (and `reminders` if needed). The dashboard reads through repository interfaces. Optional: mirror results to `analyticsDaily/{uid_date}` from the **authenticated client** with strict, idempotent Firestore security rules. Optional local cache (Hive) for fast UI.

**Deliverables:**
- `doseEvents` remains append-only and immutable
- Use cases (e.g. `GetAdherenceMetricsUseCase`, daily rollups) compute metrics for a date range
- Adherence dashboard screen; unit tests that metrics match recomputation from raw events
- Metrics: adherence rate, missed/skipped/snooze behavior

**Acceptance criteria:**
- `doseEvents` are never updated or deleted after create
- Metrics are reproducible from source events (no mandatory server function)
- No Blaze requirement

---

### Phase 8 — Voice Assistant (TTS + STT + Intent Matching) (`feature/voice`)
**Goal:** Accessible voice layer for elderly and visually impaired users. **No Cloud Functions required** (on-device / OS APIs).

**Deliverables:**
- TTS (e.g. `flutter_tts`) for medication name, dose, and time templates
- STT (e.g. `speech_to_text`) with a confidence threshold
- Intent classification: four defined intents + UNKNOWN fallback
- Voice confirmation for critical actions (taken / skip)
- User preferences: speech rate, language
- Voice assistant screen

**Acceptance criteria:**
- All four voice commands meet recognition threshold; UNKNOWN paths have no side effects
- Critical actions require explicit voice confirmation
- TTS can read reminder content driven by Module 2 events
- No additional cost tier for serverless functions

---

### Phase 9 — Personalization (client-suggested, Spark) (`feature/smart-features`)
**Goal:** Behavioral **suggestions** (time shifts, secondary reminders, voice readout hints) **without** Cloud Functions. **Caregiver relay and MISSED infrastructure live in Phase 6**; Phase 9 must not duplicate that pipeline.

**Design:** Client-side rules read `doseEvents` and optional `analyticsDaily` mirror. `personalizationParams/{uid}` holds **suggestions only** until confirmed in the UI. Optional **additional** escalations (e.g. sustained low adherence) may append further `escalationEvents` using the **same** collection and consent rules as Phase 6—different `reason` values only.

**Deliverables:**
- Pattern detection (snooze habits, miss rate, late acknowledgment)
- Bounded time-shift and secondary-reminder **suggestions** (explicit UI confirmation)
- `personalizationParams/{uid}` updates (suggestion fields)
- No automatic application of personalization without user action

**Acceptance criteria:**
- No personalization is applied without user confirmation
- Caregiver-facing signals remain behavioral-only (Rule 7); Phase 6 relay patterns reused where applicable
- No Blaze/CF requirement

---

## Risk Register

| Risk | Likelihood | Impact | Mitigation |
|------|-----------|--------|-----------|
| Groq API rate limit (14.400 req/day free tier) | Low | Low | Strict trigger gates; cache-first reads; bounded output tokens |
| OCR accuracy on Turkish labels | High | High | Fuzzy validation + mandatory user review |
| Background notification delivery inconsistency (iOS) | Medium | High | Local notifications as primary; optional FCM only if a sender exists |
| Spark: background MISSED task killed or delayed (OS) | Medium | Medium | WorkManager + iOS BG limits; reconcile on app resume |
| Caregiver Firestore listener scalability / rules complexity | Low | Medium | Indexed queries by `notifiedCaregiverUid`; minimal payload |
| Firestore trigger chain cascade (if using Cloud Functions) | Low | High | Max 2-hop chains; N/A on pure Spark |
| Caregiver privacy breach | Low | Critical | Consent gate + behavioral-only content |
| RRULE edge cases (DST, leap year) | Medium | Medium | RFC 5545 library + unit tests |

---

## Definition of Done (per feature branch)

- [ ] Unit tests for domain/use case layer
- [ ] Widget tests for presentation screens
- [ ] Firestore security rules updated (including Spark client writes for derived docs where applicable)
- [ ] **If using Blaze:** Cloud Functions deployed to staging *(not required for Phases 6–9 on Spark)*
- [ ] CLAUDE.md module dependency map updated
- [ ] PR reviewed by at least one team member
- [ ] No direct imports from `data/` layer in `presentation/`
