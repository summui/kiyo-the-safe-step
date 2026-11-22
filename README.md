3YH7MQ Off Campus code
# kiyo_safe_step

A new Flutter project.

# Kiyo: The Safe Step 🛡️👵
**AI-Powered Voice Companion & Emergency System for Seniors**

[![Flutter](https://img.shields.io/badge/Flutter-%2302569B.svg?style=for-the-badge&logo=Flutter&logoColor=white)](https://flutter.dev)
[![Supabase](https://img.shields.io/badge/Supabase-3ECF8E?style=for-the-badge&logo=supabase&logoColor=white)](https://supabase.com)
[![Gemini](https://img.shields.io/badge/Google%20Gemini-8E75C2?style=for-the-badge&logo=google-gemini&logoColor=white)](https://deepmind.google/technologies/gemini/)

## 🌟 The Vision
Kiyo is a "Weightless UI" mobile assistant designed specifically for the elderly. By combining **Generative AI** with **Real-time Health Monitoring**, Kiyo bridges the gap between complex technology and senior accessibility. It doesn't just track health; it provides a warm, empathetic presence that feels like a "Safe Step" for both the senior and their guardian.

---

## 🚀 Key Features

### 🎙️ Voice-First Interaction
* **Hands-Free Companion:** Powered by **Speech-to-Text (STT)**, seniors can talk to Kiyo naturally without needing to type on small keyboards.
* **Empathetic Responses:** Uses **Google Gemini 1.5 Flash** to provide context-aware, gentle conversation.
* **Realistic Voice:** Integrated with **ElevenLabs** for a high-quality, human-like vocal response.

### ✨ Daily Pulse (AI Health Insights)
* **Automated Summaries:** Every morning, Kiyo analyzes the previous day's health logs and chat history to generate a personalized "Daily Pulse."
* **Proactive Care:** Identifies trends in mood or physical activity to suggest small, healthy steps.

### 🚨 High-Impact Emergency System
* **Pulsing SOS:** A high-contrast, rhythmic SOS button designed for high-stress situations.
* **Smart Alerts:** Instant database triggers that alert Guardians via the **Supabase Backend** when help is needed.

### 🎨 Senior-Centric UX
* **High Contrast:** Deep Navy (#001F3F) and Safety Yellow (#FFDC00) for maximum readability.
* **Weightless Design:** 24pt+ fonts, oversized buttons, and no complex swipe gestures.

---

## 🛠️ Tech Stack

| Layer | Technology | Role |
| :--- | :--- | :--- |
| **Frontend** | Flutter | Cross-platform UI (Web/Mobile) |
| **Backend** | Supabase | Auth, PostgreSQL, & Real-time Alerts |
| **AI Brain** | Google Gemini 1.5 Flash | Conversational Logic & Data Analysis |
| **Voice Engine** | ElevenLabs API | Text-to-Speech (TTS) |
| **State Mgmt** | Provider / Riverpod | Real-time data synchronization |

---

## 📂 Project Structure
```text
lib/
├── models/           # Data structures for Profiles & Health Logs
├── services/         # API logic (Gemini, ElevenLabs, Supabase)
├── screens/          # Senior-friendly UI (Home, Chat, SOS)
├── widgets/          # Reusable components (DailyPulseCard, BigButton)
└── main.dart         # Entry point & App Config

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
