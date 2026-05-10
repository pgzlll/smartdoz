# SmartDoz Cloud Functions — Optional (Blaze)

This directory requires the **Firebase Blaze** plan to deploy. The project **Phases 6–9** are specified for **Firebase Spark** (no Cloud Functions)—see `plan.md`, `architecture.md`, and `CLAUDE.md`.

## Spark mode (free tier)

- **Phase 6:** WorkManager (Android) missed-check tasks → `MarkMissedUseCase`; caregiver alerts via **`escalationEvents` + snapshot listener + local notification** (no server FCM).
- Reminders: **`flutter_local_notifications`** + client rolling batch; MISSED via background task / resume reconciliation.
- Analytics: **domain use cases** aggregate `doseEvents`; optional `analyticsDaily` mirroring with strict rules.
- Personalization / escalation: **client** suggestion engine and audit logs; caregiver outreach via **user-initiated** channels unless you add a remote sender later.

## When Blaze is enabled

1. Upgrade the Firebase project to Blaze.
2. `cd functions && npm install`
3. Configure secrets (e.g. API keys) via Firebase Functions config or Secret Manager—not in client binaries.
4. `npm run deploy`
5. Point Flutter datasources at callable functions or HTTP endpoints as designed.

## Benefits of Blaze + Functions

- API keys off the mobile binary
- Rate limiting and App Check integration
- Scheduled reminder dispatch and server-initiated FCM to caregivers when implemented
