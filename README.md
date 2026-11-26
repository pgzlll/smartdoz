# SmartDoz

Smart medication tracking and reminder system for managing daily drug doses.

---

## 1. User and Medication Data Management

Users log in using Firebase Authentication. Each medication is stored in Firestore on a per-user basis, along with its name, dosage, frequency of use, and inventory information.

<p align="center">
  <img width="500" src="https://github.com/user-attachments/assets/eb9a2700-e480-4d8d-abd6-36f5c5c3d993" />
</p>

---

## 2. Personalized Reminders and Calendar

Medication schedules are generated according to the RFC 5545 RRULE standard and scheduled on the device as local notifications that do not require an internet connection.

Users can mark each dose as "taken," "skip," or "postpone." The system tracks the status of each dose using a finite-state machine (FSM).

<p align="center">
  <img width="500" src="https://github.com/user-attachments/assets/7a78c597-ce41-4ac7-acde-5af26b17224b" />
</p>

---

## 3. Interaction Tracking and Controls

Doses scheduled close together in the calendar are highlighted with a conflict alert. On a separate screen, users can check for interactions between any two medications and receive AI-powered analysis via the Groq API.

<p align="center">
  <img width="500" src="https://github.com/user-attachments/assets/55dc6586-cfa4-41e2-80df-cf102e9321e6" />
</p>

---

## 4. Reading Medication Labels with OCR

A photo of a medication box taken with the camera is processed entirely on-device using Google ML Kit. The name, dosage, and usage information are extracted using the Levenshtein similarity algorithm and added to the system after user approval.

<p align="center">
  <img width="330" src="https://github.com/user-attachments/assets/aa0f4a89-560f-43a4-9bf8-0a5a0959ad21" />
  &nbsp;&nbsp;
  <img width="330" src="https://github.com/user-attachments/assets/c552bb76-a133-4ebf-a301-9f5fa7c30d08" />
</p>

---

## 5. AI-Based Drug Information Summarization

The front and back covers of the drug package insert are scanned with a camera. Text is extracted on-device using Google ML Kit, and the LLaMA 3.3-70B model is utilized via the Groq API to generate a structured summary containing:

- What It Is Used For
- How to Use
- Side Effects
- Precautions

<p align="center">
  <img width="369" src="https://github.com/user-attachments/assets/34b98fc3-07ca-48d5-9201-0560781c73bb" />
</p>

---

## 6. Voice Assistant Integration

Doses are confirmed using voice commands such as "I took it" and "postpone." Voice navigation to screens within the app is provided using commands such as "calendar," "interaction," "add medication," and "scan medication."

All operations run on the device without requiring an internet connection.

---

## 7. Data Recording and Analysis

Records of doses taken, skipped, and missed are calculated on the client side without any server-side processing. Adherence scores and dose distribution are displayed as visual graphs for the 7-, 14-, or 30-day period selected by the user.

<p align="center">
  <img width="355" src="https://github.com/user-attachments/assets/6184b574-3f52-4731-b128-0c88fd247fe3" />
</p>

---

## 8. Artificial Intelligence and Smart Features

The user's past dosing behavior is analyzed on the client side to generate medication times, additional reminders, and text-to-speech suggestions.

If regular missed doses are detected, a behavior-based push notification is sent to the caregiver via Firestore, and all changes require user approval.

<p align="center">
  <img width="355" src="https://github.com/user-attachments/assets/523d620c-cd77-4e15-afa9-6056e4f2212a" />
</p>
