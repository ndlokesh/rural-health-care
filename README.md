# 🏥 Rural Healthcare Portal — CareLink

A full-stack **rural healthcare web application** built with **HTML + CSS + JavaScript** frontend and **Python Flask** backend. Features AI-powered symptom diagnosis, emergency services, consultation history, and doctor health logs.

---

## 🌐 Live Demo
Access locally at: `http://localhost:5000`

---

## ✨ Features

| Feature | Description |
|---|---|
| 🩺 **Patient Profile** | Register with name, age, blood group, medical history |
| 🤖 **AI Symptom Analyzer** | Type or speak symptoms, get instant AI diagnosis |
| 🎤 **Voice Recognition** | Web Speech API in Indian English |
| 📄 **PDF Report** | Auto-generate printable health reports |
| 🚨 **Emergency Services** | One-tap call to Ambulance (108), Police (100), Fire (101) |
| 📋 **Health Logs** | Doctor's clinical notes saved to cloud |
| 📜 **Consultation History** | View all past records from backend |
| 📹 **Video Consultation** | Jitsi Meet integration |
| 🌐 **Translation** | Telugu/Hindi to English symptom translation |
| 🛒 **Pharmacy** | Medicine delivery from prescription |

---

## 🗂️ Project Structure

```
rural_healthcare (1)/
├── backend/               # Flask API server
│   ├── app.py             # Main Flask app + REST API
│   ├── requirements.txt   # Python dependencies
│   └── web/
│       └── index.html     # Full web app (HTML/CSS/JS)
│
└── rural_healthcare/      # Original Flutter app (reference)
    └── lib/
        ├── main.dart
        ├── login_screen.dart
        ├── patient_screen.dart
        ├── doctor_screen.dart
        ├── emergency_screen.dart
        ├── history_screen.dart
        └── shared_data.dart
```

---

## 🚀 Getting Started

### 1. Install Python dependencies
```bash
cd backend
pip install flask flask-cors
```

### 2. Run the server
```bash
python app.py
```

### 3. Open the app
Navigate to **http://localhost:5000** in your browser.

---

## 🔌 API Endpoints

| Method | Endpoint | Description |
|---|---|---|
| POST | `/api/patient/save` | Save patient profile |
| GET | `/api/patient/:id` | Get patient details |
| POST | `/api/record/save` | Save symptoms + AI diagnosis |
| GET | `/api/record/history/:id` | Get consultation history |
| POST | `/api/record/doctor-notes` | Update doctor notes |
| POST | `/api/diagnose` | Quick diagnosis (no save) |

---

## 🛠️ Tech Stack

- **Frontend**: HTML5, CSS3, Vanilla JavaScript (SPA)
- **Backend**: Python Flask + Flask-CORS
- **Database**: File-based JSON storage
- **AI Diagnosis**: Rule-based symptom-to-disease mapping
- **Voice**: Web Speech API
- **Video**: Jitsi Meet

---

## 👨‍💻 Author
**ndlokesh** — Built for rural healthcare accessibility 🌿
