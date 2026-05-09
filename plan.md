# SmartDoz — Project Plan

**University:** Ondokuz Mayıs University, Computer Engineering Department  
**Stack:** Flutter (Dart) · Firebase (serverless) · Google ML Kit · Groq API (LLaMA 3.3-70B)  
**Architecture:** Clean Architecture + Event-Driven Backend  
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

### Phase 6 — FCM + Hybrid Notification Architecture (`feature/notifications`)
**Goal:** Add cloud-side notification delivery for cross-device sync and escalation.

**Deliverables:**
- FCM token lifecycle management (`fcm_tokens/{uid}`)
- `dispatchReminders` Cloud Function (Cloud Scheduler, 1–5 min polling)
- MISSED state marking via Cloud Function (grace period logic)
- Escalation notification flow (caregiver FCM, consent-gated)
- Notification preference settings screen

**Acceptance criteria:**
- Notifications delivered when app is backgrounded/killed
- MISSED events written after grace period with no user interaction
- Caregiver notification only sent with explicit consent configured

---

### Phase 7 — Analytics (FSM Logging) + Dashboard (`feature/analytics`)
**Goal:** Provide meaningful adherence insights computed server-side.

**Deliverables:**
- `doseEvents/{eventId}` append-only collection (immutable after write)
- `updateAnalytics` Cloud Function triggered on `doseEvents` onCreate
- `analyticsDaily/{uid_date}` aggregation documents
- Client-side adherence dashboard (reads pre-computed metrics)
- Metrics: adherence rate, failed reminder ratio, snooze behavior

**Acceptance criteria:**
- doseEvents never mutated after creation
- Analytics computed by Cloud Function, not on device
- Dashboard shows accurate adherence rate per medication

---

### Phase 8 — Voice Assistant (TTS + STT + Intent Matching) (`feature/voice`)
**Goal:** Accessible interaction layer for elderly and visually impaired users.

**Deliverables:**
- TTS engine integration (medication name, dose, time templates)
- STT integration with confidence threshold
- Intent classification: 4 defined intents + UNKNOWN fallback
- Voice confirmation loop for critical actions
- User preferences: speech rate, language
- Voice UI screen

**Acceptance criteria:**
- All 4 defined voice commands recognized above confidence threshold
- Unrecognized commands fall back to UI without side effects
- Critical actions (taken/skip) require voice confirmation before execution
- TTS reads reminder content on Module 2 events

---

### Phase 9 — Personalization + Escalation (`feature/smart-features`)
**Goal:** Adaptive reminders and caregiver escalation based on behavioral patterns.

**Deliverables:**
- Rule-based pattern detection (systematic snooze, missed rate, late acknowledgment)
- Suggestion engine with bounded time-shift recommendations
- `personalizationParams/{uid}` Firestore document
- `evaluatePersonalization` Cloud Function
- Caregiver escalation flow with `escalationEvents/{eventId}` logging
- All suggestions require explicit user confirmation before application

**Acceptance criteria:**
- No personalization change applied without user confirmation
- Escalation requires consent + configured caregiver contact
- Caregiver messages contain behavioral status only (no medical data)
- Smart rescheduling output uses hedged language + "consult your doctor"

---

## Risk Register

| Risk | Likelihood | Impact | Mitigation |
|------|-----------|--------|-----------|
| Groq API rate limit (14.400 req/day free tier) | Low | Low | Strict trigger gates; cache-first reads; bounded output tokens |
| OCR accuracy on Turkish labels | High | High | Fuzzy validation + mandatory user review |
| Background notification delivery inconsistency (iOS) | Medium | High | Local notifications as primary; FCM as fallback |
| Firestore trigger chain cascade | Low | High | Hard rule: max 2-hop chains |
| Caregiver privacy breach | Low | Critical | Consent gate + behavioral-only content |
| RRULE edge cases (DST, leap year) | Medium | Medium | RFC 5545 library + unit tests |

---

## Definition of Done (per feature branch)

- [ ] Unit tests for domain/use case layer
- [ ] Widget tests for presentation screens
- [ ] Firestore security rules updated
- [ ] Cloud Function deployed to staging
- [ ] CLAUDE.md module dependency map updated
- [ ] PR reviewed by at least one team member
- [ ] No direct imports from `data/` layer in `presentation/`
