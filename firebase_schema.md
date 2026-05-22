# SmartDoz — Firebase Schema

## Deployment tier and writers

The **same document shapes** support **Blaze + Cloud Functions** and **Spark (no Cloud Functions)**. If functions are not deployed, authorized **client** writes may replace server writers for derived documents (`analyticsDaily`, suggestion fields in `personalizationParams`, `escalationEvents`). Security rules must validate schema, owner id, and idempotency. The abbreviated rules below use `allow write: if false` as a placeholder—update `firestore.rules` for Spark as described in `plan.md` (Phases 6–9).

## Firestore Collections Overview

| Collection | Purpose | Writer | Readers |
|------------|---------|--------|---------|
| `users/{uid}` | User profile and preferences | Auth flow (client) | Modules 1, 7 |
| `medications/{medId}` | Medication records | Module 1 (manual), Module 4 (OCR-confirmed) | Modules 2, 3, 5, 6, 7 |
| `schedules/{scheduleId}` | RRULE-based dose schedules | Module 1 alongside medication (client batch) | Module 2 |
| `reminders/{reminderId}` | Per-dose reminder instances with FSM status | **Client** (NotificationScheduler) | Modules 2, 5, 6 |
| `doseEvents/{eventId}` | Immutable dose action log | Module 2 (client action) | Modules 6, 7 |
| `ocrJobs/{jobId}` | **[DEPRECATED]** OCR job tracker — replaced by on-device ML Kit | ~~Cloud Function~~ | Unused |
| `ocrResults/{resultId}` | Parsed OCR output (awaiting user confirmation) | **Client** (ML Kit on-device, OcrBloc) | Module 4 (client) |
| `analyticsDaily/{uid_date}` | Pre-computed daily adherence metrics | Cloud Function **or** authenticated client (Spark; merge rules) | Modules 6, 7 |
| `personalizationParams/{uid}` | Behavioral suggestions (not auto-applied) | Cloud Function **or** authenticated client (Spark; suggestions only) | Module 2 |
| `escalationEvents/{eventId}` | Caregiver escalation log + MISSED relay (Phase 6) | Patient/caregiver clients (Spark) | Patient Module 2 / caregiver listener |
| `fcm_tokens/{uid}` | FCM push token registry | Module 1 (client) | Client / optional future sender |
| `interactions/{interactionId}` | Cached AI drug interaction checks | Client cache **or** Cloud Function | Client |
| `ai_summaries/{medId}` | Cached AI drug leaflet summaries | Client cache **or** Cloud Function | Client |

---

## Collection Schemas

---

### `users/{uid}`

```
{
  uid:                string,           // Firebase Auth UID (document ID)
  email:              string,
  displayName:        string,
  notificationPrefs: {
    localEnabled:       boolean,
    fcmEnabled:         boolean,
    defaultSnoozeMins:  number,          // default: 10
    missedCheckEnabled: boolean,          // Phase 6: run grace-period MISSED task
    notifyCaregiverOnMissed: boolean,     // Phase 6: write escalationEvents when MISSED
    missedGraceMinutes: number,           // 15 | 30 | 60 — delay before MISSED check
    language:           string,           // 'tr' | 'en'
    speechRate:         number            // TTS rate, 0.5–2.0
  },
  caregiverContact: {
    name:             string | null,
    phone:            string | null,
    email:            string | null,
    fcmToken:         string | null,      // Phase 6: caregiver device token (optional hybrid)
    linkedCaregiverUid: string | null,   // Firebase Auth uid of caregiver — for rules + queries
    consentGiven:     boolean             // MUST be true before any escalation
  } | null,
  createdAt:          Timestamp
}
```

**Security rule:** Read/write only when `request.auth.uid == uid`

---

### `medications/{medId}`

```
{
  medId:        string,                 // Auto-generated document ID
  uid:          string,                 // Owner user UID
  name:         string,
  dosage:       string,                 // e.g. "500mg", "10ml"
  frequency:    string,                 // e.g. "1x2", "2x3"
  usageTime:    string[],              // e.g. ["08:00", "20:00"]
  duration: {
    startDate:  Timestamp,
    endDate:    Timestamp | null        // null = ongoing
  },
  expiryDate:   Timestamp | null,
  stock: {
    initial:    number,                 // original quantity
    perDose:    number,                 // units consumed per dose taken
    current:    number,                 // decremented on TAKEN event; floor = 0
    minThreshold: number,              // alert when current <= minThreshold
    lastUpdated:  Timestamp
  },
  source:       'manual' | 'ocr',      // how the record was created
  createdAt:    Timestamp
}
```

**Stock rule:** `current` is decremented by `perDose` on each `TAKEN` doseEvent. Never goes below 0. Stock alerts route through Module 2 notification infrastructure.

**Low-stock notification trigger (client-side, Phase 3.5):**
- `current <= minThreshold` → fires local notification ID `2000 + medId.hashCode` (amber warning)
- `current == 0`           → fires local notification ID `3000 + medId.hashCode` (red alert)
- Each threshold is checked once per TAKEN event; duplicate suppressed by notification ID

**Security rule:** Read/write only when `request.auth.uid == resource.data.uid`

---

### `schedules/{scheduleId}`

```
{
  scheduleId:     string,
  uid:            string,
  medId:          string,             // ref to medications/{medId}
  rruleString:    string,             // RFC 5545 RRULE, e.g. "FREQ=DAILY;BYHOUR=8,20"
  startDate:      Timestamp,
  endDate:        Timestamp | null,
  generatedUntil: Timestamp,          // rolling-window high-water mark
  createdAt:      Timestamp
}
```

**Rolling window:** `onScheduleUpsert` Cloud Function generates reminders from `generatedUntil` to `now + 7 days`, then updates `generatedUntil`.

---

### `reminders/{reminderId}`

```
{
  reminderId:   string,
  uid:          string,
  medId:        string,
  scheduleId:   string,
  plannedAt:    Timestamp,            // computed from RRULE expansion
  status:       'PENDING'
               | 'NOTIFIED'
               | 'SNOOZED'
               | 'ACKED'
               | 'MISSED',
  sentAt:       Timestamp | null,     // when notification was dispatched
  ackedAt:      Timestamp | null,     // when user confirmed TAKEN
  snoozedUntil: Timestamp | null,     // next fire time after snooze
  snoozeCount:  number,               // default 0
  missedAt:     Timestamp | null      // when grace period expired
}
```

**FSM transitions:**
```
PENDING ──(notification sent)──► NOTIFIED
NOTIFIED ──(user takes dose)───► ACKED
NOTIFIED ──(user snoozes)──────► SNOOZED
NOTIFIED ──(grace expired)─────► MISSED
SNOOZED  ──(re-notification)───► NOTIFIED
```

---

### `doseEvents/{eventId}`

```
{
  eventId:         string,            // Auto-generated
  uid:             string,
  reminderId:      string,
  medId:           string,
  action:          'taken' | 'skipped' | 'snoozed',
  eventAt:         Timestamp,
  clientRequestId: string,            // idempotency key (UUID generated client-side)
  immutable:       true               // never updated after creation
}
```

**Immutability rule:** Firestore security rules deny all `update` and `delete` on this collection. Records are append-only. `clientRequestId` prevents duplicate writes.

---

### `ocrJobs/{jobId}`

```
{
  jobId:            string,
  uid:              string,
  imageStoragePath: string,           // Cloud Storage path: users/{uid}/ocr/{jobId}.jpg
  status:           'queued' | 'processing' | 'done' | 'failed',
  errorMessage:     string | null,
  createdAt:        Timestamp,
  updatedAt:        Timestamp
}
```

---

### `ocrResults/{resultId}`

```
{
  resultId:   string,
  jobId:      string,                 // ref to ocrJobs/{jobId}
  uid:        string,
  extractedFields: {
    name:       string | null,
    dosage:     string | null,
    frequency:  string | null,
    schedule:   string[] | null       // parsed time slots
  },
  fuzzyMatches: {
    [fieldName: string]: [
      { candidate: string, score: number }  // score: 0.0–1.0 Levenshtein ratio
    ]
  },
  status:      'pending_user_confirmation' | 'confirmed' | 'rejected',
  confirmedAt: Timestamp | null,
  createdAt:   Timestamp
}
```

**Mandatory step:** Client displays this document for user review. A medication record is created in `medications/` ONLY when `status` is set to `confirmed` by an explicit user action.

---

### `analyticsDaily/{uid_date}`

Document ID format: `{uid}_{YYYY-MM-DD}`

```
{
  uid:              string,
  date:             string,           // "YYYY-MM-DD"
  plannedCount:     number,
  takenCount:       number,
  missedCount:      number,
  skippedCount:     number,
  snoozeCount:      number,
  adherenceRate:    number,           // takenCount / plannedCount, 0.0–1.0
  avgSnoozeMinutes: number,
  updatedAt:        Timestamp
}
```

**Computation rule:**
- **Blaze:** Prefer `updateAnalytics` Cloud Function as the sole writer.
- **Spark:** Computed in the domain layer from `doseEvents`; optional mirror write by the **owner client** with idempotent merge rules (same document shape).

---

### `personalizationParams/{uid}`

```
{
  uid:            string,             // document ID = uid
  suggestedTimeShifts: {
    [medId: string]: number           // offset in minutes, bounded ± max shift
  },
  secondaryReminderSuggestions: {
    [medId: string]: boolean
  },
  voiceReadoutSuggestions: {
    [medId: string]: boolean
  },
  appliedTimeShifts: {
    [medId: string]: number           // onaylanmış kaydırma (dakika)
  },
  appliedSecondaryReminders: {
    [medId: string]: boolean
  },
  appliedVoiceReadout: {
    [medId: string]: boolean
  },
  dismissedSuggestions: {
    [medId: string]: string[]         // reddedilen öneri anahtarları
  },
  escalationSettings: {
    enabled:              boolean,
    consecutiveMissedThreshold: number,  // e.g. 3
    lowAdherenceThreshold:      number,  // e.g. 0.5 (50%)
    caregiverRef:         string | null  // users/{uid}.caregiverContact reference
  },
  lastEvaluatedAt: Timestamp,
  lastUpdated:    Timestamp
}
```

**Application rule:** All `suggested*` fields are presented as user-facing suggestions only. No change is applied until user explicitly confirms. Module 2 reads applied (confirmed) shifts via güncellenmiş `medications.usageTimes` ve `schedules.secondaryReminderEnabled`, not raw suggestions. Module 5 (sesli asistan) yalnızca `appliedVoiceReadout` alanını okur — öneri alanları (`voiceReadoutSuggestions`) asla otomatik uygulanmaz.

**schedules/ (Phase 9 onay sonrası):**
```
secondaryReminderEnabled: boolean,
secondaryReminderLeadMinutes: number   // varsayılan 15
```

---

### `escalationEvents/{eventId}`

```
{
  eventId:             string,
  uid:                 string,            // patient uid
  triggeredAt:         Timestamp,
  reason:              'missed_dose' | 'consecutive_missed' | 'low_adherence' | 'extended_inactivity',
  reminderId:          string | null,    // Phase 6: source reminder when reason is missed_dose
  notifiedCaregiverUid: string | null,    // caregiver Auth uid — drives listener query + rules
  consecutiveMissed:   number | null,
  adherenceRate:       number | null,
  caregiverNotified:   boolean,
  notifiedAt:          Timestamp | null,
  resolvedAt:          Timestamp | null,
  resolvedBy:          'user' | 'system' | null
}
```

**Privacy rule:** Escalation payloads shown to caregivers contain behavioral status ONLY (e.g., "a scheduled dose was missed"). No medication names, dosages, or diagnoses.

**Phase 6 relay:** Patient app creates a row when MISSED is detected and caregiver notification is enabled; caregiver app queries `escalationEvents` where `notifiedCaregiverUid == auth.uid` and shows a **local notification** (Firestore as signal bus).

---

### `fcm_tokens/{uid}`

```
{
  uid:    string,
  tokens: [
    {
      token:     string,
      platform:  'ios' | 'android',
      updatedAt: Timestamp
    }
  ]
}
```

---

### `interactions/{interactionId}`

```
{
  interactionId: string,
  medIds:        string[],           // Array of medIds compared
  warningLevel:  'none' | 'low' | 'high',
  provider:      'groq_llama',         // Example; match app configuration
  aiMessage:     string,             // Contains disclaimer
  createdAt:     Timestamp,
  expiresAt:     Timestamp | null    // Optional TTL for cache refresh
}
```

**Caching rule:** Queried by client before calling the AI API to reduce costs.

---

### `ai_summaries/{medId}`

```
{
  medId:         string,             // Document ID matches medication ID
  uid:           string,
  provider:      'groq_llama',         // Example; match app configuration
  summaryText:   string,             // AI generated summary of prospectus
  disclaimer:    string,             // Mandatory medical disclaimer
  createdAt:     Timestamp,
  expiresAt:     Timestamp | null    // Optional TTL for cache refresh
}
```

**Caching rule:** If document exists, UI displays this instead of triggering the AI API again.

---

## Cloud Storage Structure

```
users/{uid}/
└── ocr/
    └── {jobId}.jpg     # Uploaded by client on OCR job creation
```

**Access rule:** Read/write only for authenticated users where path prefix matches `users/{request.auth.uid}/`

---

## Firestore Index Requirements

| Collection | Index fields | Query purpose |
|------------|-------------|---------------|
| `medications` | `uid` ASC, `createdAt` DESC | Medication list per user |
| `reminders` | `uid` ASC, `plannedAt` ASC | Calendar range queries |
| `reminders` | `uid` ASC, `status` ASC, `plannedAt` ASC | Pending reminder dispatch |
| `doseEvents` | `uid` ASC, `medId` ASC, `eventAt` DESC | Per-medication history |
| `doseEvents` | `uid` ASC, `eventAt` ASC | Analytics window queries |
| `escalationEvents` | `notifiedCaregiverUid` ASC, `triggeredAt` DESC | Caregiver inbox (Phase 6) |
| `analyticsDaily` | `uid` ASC, `date` DESC | Dashboard time range |
| `ocrJobs` | `uid` ASC, `status` ASC, `createdAt` DESC | Job status polling |

---

## Firestore Security Rules Summary

```javascript
// Abbreviated — full rules.json generated separately

match /users/{uid} {
  allow read, write: if request.auth.uid == uid;
}

match /medications/{medId} {
  allow read, write: if request.auth.uid == resource.data.uid;
}

match /doseEvents/{eventId} {
  allow create: if request.auth.uid == request.resource.data.uid;
  allow read:   if request.auth.uid == resource.data.uid;
  allow update, delete: if false;   // IMMUTABLE
}

match /ocrResults/{resultId} {
  allow read: if request.auth.uid == resource.data.uid;
  // On-device OCR: owner client writes drafts — tighten in production rules.json
  allow write: if false;
}

match /analyticsDaily/{docId} {
  allow read: if request.auth.uid == resource.data.uid;
  // Blaze: CF-only — allow write: if false;
  // Spark: owner merge — validate schema, uid, idempotent fields
  allow write: if false;
}

match /personalizationParams/{uid} {
  allow read: if request.auth.uid == uid;
  // Blaze: CF-only — allow write: if false;
  // Spark: owner may update suggestion fields with validation
  allow write: if false;
}

match /escalationEvents/{eventId} {
  allow read: if request.auth.uid == resource.data.uid;
  // Blaze: CF-only — allow write: if false;
  // Spark: owner create for audit rows (append-only pattern)
  allow write: if false;
}
```
