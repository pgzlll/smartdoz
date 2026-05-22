# CLAUDE.md — SmartDoz Project Guide

> This file is the authoritative reference for AI-assisted development on SmartDoz.
> Read this before writing any code, creating any file, or suggesting any architecture change.

---

## Project Overview

**SmartDoz** is an intelligent medication management system built at Ondokuz Mayıs University,
Computer Engineering Department.

| Dimension | Value |
|-----------|-------|
| Platform | Flutter (Dart) — iOS & Android |
| Backend | Firebase (Firestore, Auth, FCM) — Cloud Functions **optional** (Blaze); Phases 6–9 target **Spark / client-orchestrated** mode |
| ML/AI | Google ML Kit (on-device OCR) · Groq API / LLaMA 3.3-70B (drug interaction & summarization) |
| Architecture | Clean Architecture + Event-Driven (client-side scheduling) |
| Team | 2–3 developers |
| Current branch | `feature/login` |

---

## Firebase Spark — Phases 6–9 (No Blaze / No Cloud Functions)

**Target:** Ship Phases 6–9 on the **free Firebase Spark** plan. Clean Architecture is unchanged; only **where** derived logic runs changes.

| Legacy (Blaze assumption) | Spark alternative |
|----------------------------|-------------------|
| Cloud Scheduler → `dispatchReminders` → FCM | **Local notifications** as primary; no server dispatcher |
| Cloud Function sets MISSED after grace | **Client** grace policy + background tasks / resume + Firestore `reminders` updates |
| `updateAnalytics` Cloud Function | **Domain use cases** aggregate from `doseEvents`; optional `analyticsDaily` **client** mirror (strict rules) |
| `evaluatePersonalization` Cloud Function | **Client** suggestion engine → `personalizationParams` suggestion fields |
| Cloud Function → caregiver FCM | **Phase 6:** Firestore `escalationEvents` relay → caregiver app **snapshot listener** → **local notification** (no server FCM key); optional SMS/mailto remains supplementary |

**Collections and repository boundaries stay the same; writers and schedulers differ on Spark.**

---

## Branch Naming Conventions

| Branch | Scope |
|--------|-------|
| `main` | Stable, production-ready baseline |
| `feature/login` | Phase 1 — Firebase Auth + user profile |
| `feature/medications` | Phase 2 — Medication CRUD + Firestore schema |
| `feature/reminders` | Phase 3 — RRULE + local notifications |
| `feature/ocr` | Phase 4 — OCR pipeline + confirmation UI |
| `feature/ai-interaction` | Phase 5 — Drug summarization + interaction + conflict detection |
| `feature/notifications` | Phase 6 — Caregiver awareness + MISSED pipeline (WorkManager, Firestore relay) |
| `feature/analytics` | Phase 7 — Analytics dashboard (client aggregation; optional daily mirror) |
| `feature/voice` | Phase 8 — TTS + STT + intent matching (on-device; no CF) |
| `feature/smart-features` | Phase 9 — Personalization + escalation (client suggestions; consent-gated) |

**Rules:**
- Never commit implementation code directly to `main`
- Each feature branch corresponds to exactly one phase
- Branch off `main`; merge via PR with at least one review
- Hotfixes: `hotfix/{short-description}`

---

## Architectural Hard Rules

These rules are absolute. No exceptions without a documented team decision.

### Rule 1 — OCR Mandatory Confirmation (NO BYPASS)
```
ML Kit (on-device) → ocrResults/  →  USER REVIEWS + CONFIRMS  →  medications/
```
OCR is performed entirely on-device using Google ML Kit — no Firebase Storage upload,
no Cloud Function, no network round-trip for image processing.
The `ocrResults` draft layer with `status: pending_user_confirmation` is mandatory.
Any code path that creates a `medications/` document must originate from a confirmed
user action (`OcrResultConfirmed` event), not an automated trigger.
`ocrJobs` collection is **deprecated** — `jobId` is hardcoded to `'on_device'`.

### Rule 2 — AI API Call Gates (Groq API — LLaMA 3.3-70B)
Groq API is called ONLY on these three explicit conditions:
1. A new medication is added to `medications/`
2. A near-time conflict is detected (doses within 10–15 min threshold)
3. User explicitly asks "can these be taken together?" (UI action)

AI is NEVER called automatically on every OCR result, every reminder event,
or any background process.

### Rule 3 — Firestore Trigger Chain Depth Limit
Maximum **2 hops** in any Cloud Function trigger chain **when Cloud Functions are deployed**.
```
ALLOWED:   medications onCreate → onScheduleUpsert (Hop 1)
ALLOWED:   doseEvents onCreate → updateAnalytics (Hop 1)
           analyticsDaily onUpdate → evaluatePersonalization (Hop 2)
FORBIDDEN: evaluatePersonalization output triggers another Cloud Function
```
No cascading function loops. If a chain would exceed 2 hops, redesign using
a pull/queue pattern instead.

**Spark-only deployment:** No Cloud Functions — this rule does not apply; keep client-side side effects single-purpose and reviewable (equivalent “no hidden chains” discipline).

### Rule 4 — Reminder Scheduling: Rolling-Window Batch Only
Reminders are generated in rolling batches (e.g., next 7 days). There are NO per-dose server cron jobs.

- **With Blaze:** Batch creation may be triggered by `onScheduleUpsert`; optional Cloud Scheduler runs `dispatchReminders` at O(users) polling interval.
- **Spark:** The same rolling-window batch is triggered by **client events** (medication saved, periodic reschedule tick, app resume).

### Rule 5 — Module 7 Suggestions Require User Confirmation
`personalizationParams` documents contain SUGGESTIONS, not applied changes.
No reminder time, frequency, or behavior is altered without explicit user confirmation
in the UI. Module 2 reads only confirmed/applied parameters, never unconfirmed suggestion fields
(whether produced by Cloud Functions or a client-side engine).

### Rule 6 — No Clinical Language
SmartDoz is an information tool, not a medical device.
- Never use diagnostic, prescriptive, or clinical language in any output
- Every AI-generated response (Groq/LLaMA or rule-based) MUST include:
  `"Bu bilgi yalnızca genel bilgi amaçlıdır. Lütfen doktorunuza danışın."`
  (or equivalent in the user's selected language)
- No output may be framed as a medical verdict, diagnosis, or treatment instruction

### Rule 7 — Caregiver Notification Consent Gate
Caregiver notifications are sent ONLY when:
1. `users/{uid}.caregiverContact.consentGiven == true`
2. `personalizationParams/{uid}.escalationSettings.enabled == true` *(Phase 6 may mirror critical toggles into `users.notificationPrefs.notifyCaregiverOnMissed`; prefs must remain consistent with consent.)*
3. A valid caregiver contact exists in the user profile (including linkage needed for Firestore rules—see `firebase_schema.md`)

**Spark / Phase 6 path:** The patient device writes **`escalationEvents/`** when MISSED is detected and escalation is allowed. The caregiver app listens with a **Firestore real-time query** and shows a **local notification**—no FCM server key required. Optional `caregiverContact.fcmToken` on the patient profile is for future hybrid delivery only.

Caregiver messages contain BEHAVIORAL STATUS ONLY — no medication names,
dosages, diagnoses, or treatment data. Example permitted content:
"Kullanıcının ilaç alımında düzensizlik tespit edildi." (behavioral, not clinical)

### Rule 8 — doseEvents Collection is Immutable
`doseEvents/{eventId}` documents are append-only.
Firestore security rules explicitly deny `update` and `delete` on this collection.
State corrections are made by creating new events, not mutating existing ones.
`clientRequestId` (UUID) prevents duplicate writes.

### Rule 9 — Analytics Computation and Storage
**Blaze + Cloud Functions path:** Aggregations may be computed exclusively by Cloud Functions and stored in `analyticsDaily/{uid_date}`; the client reads those documents.

**Spark path (no Cloud Functions):** Adherence metrics, snooze statistics, and behavioral aggregations are computed in **domain use cases** from read-only `doseEvents/` (and optionally `reminders/`). Results may be shown directly via repositories and/or **mirrored** to `analyticsDaily/{uid_date}` **only by the authenticated user’s client**, under strict Firestore rules (owner-only, idempotent merge).

Heavy aggregation must run off the UI thread (isolates / async), not on the main isolate.

### Rule 10 — Stock Decrement is Client-Side and Non-Blocking
`stock.current` is decremented by `stock.perDose` on each TAKEN (ACKED) dose event,
client-side only. Rules:
- Stock floor is 0; never negative
- Low-stock threshold check: `if (current <= minThreshold)` → fire local notification
- The notification fires ONCE per threshold breach, not on every subsequent dose
- Stock decrement NEVER modifies reminder FSM status or doseEvents
- No external reorder API is ever called automatically

---

## Firestore Collection Index

| Collection | Document ID Pattern | Purpose |
|------------|-------------------|---------|
| `users` | `{uid}` | User profile and notification preferences |
| `medications` | Auto-ID | Medication records (manual + OCR-confirmed) |
| `schedules` | Auto-ID | RRULE-based dose schedules per medication |
| `reminders` | Auto-ID | Per-dose reminder instances (FSM-tracked) |
| `doseEvents` | Auto-ID | Immutable dose action log |
| `ocrJobs` | Auto-ID | OCR processing job tracker |
| `ocrResults` | Auto-ID | Parsed OCR fields (awaiting user confirmation) |
| `analyticsDaily` | `{uid}_{YYYY-MM-DD}` | Pre-computed daily adherence metrics |
| `personalizationParams` | `{uid}` | Behavioral suggestions (not auto-applied) |
| `escalationEvents` | Auto-ID | MISSED/caregiver relay (Phase 6) + pattern escalations (Phase 9) |
| `fcm_tokens` | `{uid}` | FCM push token registry |

---

## Module Dependency Map

```
Module 1 (Auth + Medication CRUD)
  WRITES: users/, medications/, schedules/, fcm_tokens/
  READS:  —

Module 2 (Reminders + Calendar)
  WRITES: reminders/, doseEvents/
          escalationEvents/ when Phase 6 MISSED + caregiver relay fires (behavioral payload)
  READS:  schedules/, medications/, personalizationParams/
  SENDS:  Local Notifications (patient); registers WorkManager missed-check tasks (Phase 6)

Caregiver role (same Flutter app, caregiver session):
  READS:  escalationEvents/ (filtered by linked caregiver uid — see security rules)
  SENDS:  Local Notifications (caregiver-facing behavioral alerts)

Module 3 (Drug Interaction Detection)
  WRITES: — (results displayed in UI only; optionally cached)
  READS:  medications/, schedules/
  CALLS:  Groq API / LLaMA 3.3-70B (3 trigger conditions only, cache-first)

Module 4 (OCR Pipeline)
  WRITES: ocrJobs/, Cloud Storage, ocrResults/
          medications/ + schedules/ (ONLY after user confirmation)
  READS:  ocrResults/ (real-time listener)

Module 5 (Voice Assistant)
  WRITES: doseEvents/ (via Module 2 use cases)
  READS:  reminders/, medications/

Module 6 (Analytics)
  WRITES: doseEvents/ (append-only), analyticsDaily/ (Spark: client merge per Rule 9)
  READS:  reminders/

Module 7 (AI + Smart Features)
  WRITES: personalizationParams/, escalationEvents/ for Phase 9 pattern-based escalations only (not duplicate MISSED pipeline)
  READS:  doseEvents/, analyticsDaily/
  NOTE:   Suggestions only; Module 2 reads confirmed parameters only
```

---

## Reminder FSM State Diagram

```
                      ┌─────────┐
                      │ PENDING │  ◄── Rolling batch (CF if Blaze; client if Spark)
                      └────┬────┘
                           │ notification sent (local or FCM)
                           ▼
                      ┌──────────┐
              ┌───────│ NOTIFIED │───────┐
              │       └────┬─────┘       │
              │            │             │
    user      │     user takes dose      │  grace period
    snoozes   │            │             │  expires, no
              ▼            ▼             ▼  interaction
         ┌─────────┐  ┌──────┐      ┌────────┐
         │ SNOOZED │  │ ACKED│      │ MISSED │
         └────┬────┘  └──────┘      └────────┘
              │
              │ re-notification at snoozedUntil
              └──────────────► NOTIFIED

Notes:
  SNOOZED: old notification cancelled; new one scheduled at snoozedUntil
  MISSED:  after grace period — Cloud Function if Blaze; **Spark:** client-side transition + analytics inputs per Rule 9
  ACKED:   terminal state (dose confirmed taken)
  MISSED:  terminal state (no further notifications for this instance)
```

---

## Dose Event FSM State Diagram

```
  doseEvents/ are immutable records — not a mutable FSM.
  The lifecycle below describes the logical progression of a planned dose:

  ┌─────────┐
  │ PENDING │  ← planned dose window begins (reminder created)
  └────┬────┘
       │ notification delivered
       ▼
  ┌──────────┐
  │ NOTIFIED │  ← reminder.status = NOTIFIED
  └────┬─────┘
       │
       ├──── user action: taken   ──► doseEvent { action: 'taken'   } → TAKEN  ✓
       │
       ├──── user action: skipped ──► doseEvent { action: 'skipped' } → SKIPPED
       │
       ├──── user action: snoozed ──► doseEvent { action: 'snoozed' } → SNOOZED (new reminder)
       │
       └──── no action (grace)   ──► reminder.status = MISSED (client policy if Spark; CF if Blaze)
                                     no doseEvent written for MISSED state

  Each doseEvent is a new document. Existing documents are never modified.
```

---

## OCR Pipeline — Mandatory Steps (No Bypass Allowed)

```
Step 1:  User captures medication label photo (Flutter camera)
Step 2:  Image uploaded to Cloud Storage path: users/{uid}/ocr/{jobId}.jpg
         ocrJobs/{jobId} document created with status: 'queued'
Step 3:  Cloud Storage finalize trigger → processOcrJob Cloud Function invoked
Step 4:  ML Kit OCR extracts raw text from image
Step 5:  Rule-based parsing: extract name, dosage, frequency, schedule
         ("1x2", "mg/ml", "sabah–akşam" → structured fields)
Step 6:  Fuzzy validation per field (Levenshtein ratio, top-K candidates returned)
Step 7:  ocrResults/{resultId} written with status: 'pending_user_confirmation'
Step 8:  Flutter real-time listener detects new ocrResults document
         → Review/edit UI presented to user with extracted fields + fuzzy candidates
Step 9:  *** USER REVIEWS, EDITS IF NEEDED, AND EXPLICITLY CONFIRMS ***
         This step cannot be skipped or automated.
Step 10: (Only on user confirmation) → medications/ + schedules/ documents created
Step 11: onScheduleUpsert trigger → rolling-window reminder batch generated
```

**If user rejects:** ocrResults status set to 'rejected'. No medication record created. Job ends here.

---

## Groq API — Permitted Call Conditions

> **Model:** `llama-3.3-70b-versatile` via Groq API (free tier, no billing required)  
> **Key injection:** `--dart-define=GEMINI_API_KEY=gsk_...` (name kept for backward compatibility)  
> **Why Groq:** Groq’s free tier fits student/research budgets; move keys server-side when/if you adopt Blaze + Functions.

Groq API calls are permitted ONLY in these three situations:

```
Condition 1: NEW MEDICATION ADDED
  Trigger: User completes medication creation (manual or OCR-confirmed)
  Query:   "Is [medication name] known to have interactions with [existing medications]?"
  Output:  Informational text + mandatory safety disclaimer

Condition 2: NEAR-TIME CONFLICT DETECTED
  Trigger: Conflict detection algorithm flags two doses within 10–15 min threshold
  Query:   "Can [med A] and [med B] be taken within [N] minutes of each other?"
  Output:  Informational text + mandatory safety disclaimer

Condition 3: EXPLICIT USER QUERY
  Trigger: User taps "Can these be taken together?" button in UI
  Query:   User-constructed query against their medication list
  Output:  Informational text + mandatory safety disclaimer
```

**In all cases:**
- Output MUST be wrapped in the fixed safety disclaimer template
- Output MUST NOT be binary (no "safe" / "dangerous" verdict)
- Output MUST include "consult your doctor" redirect
- Prompt/response MUST be token-bounded and JSON-structured for cost control
- Prefer **no secrets in release builds**; production should use server-side keys (Cloud Functions or another backend). Spark prototypes may use `--dart-define` with team awareness.

---

## Commands

```bash
# Run app (debug)
flutter run

# Run app on specific device
flutter run -d <device-id>

# Run all tests
flutter test

# Run tests with coverage
flutter test --coverage

# Build Android APK (release)
flutter build apk --release

# Build iOS (release, requires Mac + Xcode)
flutter build ios --release

# Analyze code
flutter analyze

# Format code
dart format lib/

# Generate code (freezed, injectable)
dart run build_runner build --delete-conflicting-outputs

# Watch mode (code generation)
dart run build_runner watch --delete-conflicting-outputs

# Deploy Cloud Functions (from functions/ directory)
firebase deploy --only functions

# Deploy Firestore rules
firebase deploy --only firestore:rules

# Deploy Storage rules
firebase deploy --only storage
```

---

## Code Style Rules

### Clean Architecture Layer Boundaries

```
FORBIDDEN:
  presentation/ → imports anything from data/
  domain/       → imports anything from Flutter framework
  domain/       → imports anything from Firebase

ALLOWED:
  presentation/ → imports from domain/ (entities, use cases)
  data/         → imports from domain/ (repository interfaces)
  data/         → imports from Firebase packages
  services/     → may import from data/ and domain/
```

### File and Class Conventions

- One class per file
- Use cases: one public method (`call` or named verb), return `Either<Failure, T>` or `Stream<T>`
- Entities: immutable (`@freezed` or `const` constructor)
- Repository interfaces in `domain/repositories/`; implementations in `data/repositories/`
- DTOs/models in `data/models/`; contain `fromJson`, `toJson`, `toEntity`, `fromEntity`
- Services are singletons registered via `get_it`

### Naming Conventions

| Artifact | Convention | Example |
|----------|-----------|---------|
| Files | `snake_case.dart` | `add_medication_use_case.dart` |
| Classes | `PascalCase` | `AddMedicationUseCase` |
| Use cases | `{Verb}{Noun}UseCase` | `SnoozeReminderUseCase` |
| Repositories (interface) | `{Noun}Repository` | `MedicationRepository` |
| Repositories (impl) | `{Noun}RepositoryImpl` | `MedicationRepositoryImpl` |
| Firestore paths | `lib/utils/constants/firestore_paths.dart` | `FirestorePaths.medications` |

---

## AI Output Policy

All AI-generated content in SmartDoz — whether from Groq/LLaMA, rule-based algorithms,
or personalization logic — is subject to these non-negotiable policies:

1. **Informational only.** No output constitutes a medical recommendation, diagnosis,
   or treatment instruction.

2. **Hedged language required.** Use probabilistic, cautious phrasing:
   - ✓ "Bu ilaçların birlikte kullanımı bazı durumlarda etkileşime yol açabilir."
   - ✗ "Bu ilaçları birlikte kullanmayın." (imperative clinical instruction)

3. **Mandatory disclaimer template.** Every AI response visible to the user MUST
   end with (or include):
   ```
   ⚠️ Bu bilgi yalnızca genel bilgi amaçlıdır ve tıbbi tavsiye niteliği taşımaz.
   Lütfen doktorunuza veya eczacınıza danışın.
   ```

4. **No binary verdicts.** Never output "safe" or "dangerous" as a standalone judgment.

5. **Personalization suggestions are opt-in.** No behavioral change is applied
   automatically. The user must explicitly confirm each suggestion in the UI.

6. **Caregiver content is behavioral only.** Escalation notifications to caregivers
   describe behavioral patterns (missed doses, inactivity) — never medication names,
   dosages, conditions, or clinical assessments.

---

## Current Phase Status

| Phase | Branch | Status |
|-------|--------|--------|
| 1 — Auth + User Profile | `feature/login` | 🔵 In Progress |
| 2 — Medication CRUD | `feature/medications` | ⬜ Not started |
| 3 — RRULE + Reminders | `feature/reminders` | ⬜ Not started |
| 4 — OCR Pipeline | `feature/ocr` | ⬜ Not started |
| 5 — AI Drug Summarization + Interaction + Conflict Detection | `feature/ai-interaction` | ⬜ Not started |
| 6 — Caregiver + MISSED pipeline (Firestore relay) | `feature/notifications` | ⬜ Not started |
| 7 — Analytics (client aggregation) | `feature/analytics` | ⬜ Not started |
| 8 — Voice Assistant | `feature/voice` | ⬜ Not started |
| 9 — Personalization (client suggestions; escalation reuse Phase 6) | `feature/smart-features` | 🔵 In Progress |
