from flask import Flask, request, jsonify, send_from_directory
from flask_cors import CORS
import json
import os
from datetime import datetime

app = Flask(__name__, static_folder='web', static_url_path='')
CORS(app)


# ─────────────────────────────────────────────
#  Simple file-based DB (no MongoDB/Firebase needed)
# ─────────────────────────────────────────────
DATA_DIR = os.path.join(os.path.dirname(__file__), "data")
os.makedirs(DATA_DIR, exist_ok=True)

PATIENTS_FILE  = os.path.join(DATA_DIR, "patients.json")
RECORDS_FILE   = os.path.join(DATA_DIR, "records.json")

def load_json(path):
    if not os.path.exists(path):
        return {}
    with open(path, "r") as f:
        return json.load(f)

def save_json(path, data):
    with open(path, "w") as f:
        json.dump(data, f, indent=2)

# ─────────────────────────────────────────────
#  AI symptom diagnosis logic
# ─────────────────────────────────────────────
SYMPTOM_MAP = {
    "fever":     {"disease": "Fever",         "prescription": "Paracetamol 500mg every 6 hrs, rest & hydration"},
    "headache":  {"disease": "Headache",       "prescription": "Ibuprofen 400mg, rest in a quiet dark room"},
    "cough":     {"disease": "Cough/Cold",     "prescription": "Cough syrup 10ml x3/day, warm fluids, steam inhalation"},
    "cold":      {"disease": "Common Cold",    "prescription": "Antihistamine, saline nasal drops, rest"},
    "chest":     {"disease": "Chest pain",     "prescription": "⚠️ Seek emergency care immediately. Aspirin if suspected cardiac."},
    "diabetes":  {"disease": "Diabetes",       "prescription": "Monitor blood sugar, consult endocrinologist, low-sugar diet"},
    "bp":        {"disease": "Hypertension",   "prescription": "Amlodipine 5mg daily, low-salt diet, avoid stress"},
    "vomit":     {"disease": "Gastro issue",   "prescription": "ORS, Domperidone 10mg, light meals, avoid oily food"},
    "diarrhea":  {"disease": "Diarrhea",       "prescription": "ORS every hour, Metronidazole if infection suspected"},
    "rash":      {"disease": "Skin Rash",      "prescription": "Cetrizine 10mg, calamine lotion, avoid allergens"},
    "pain":      {"disease": "General Pain",   "prescription": "Paracetamol 500mg, warm compress, consult if persists"},
    "asthma":    {"disease": "Asthma",         "prescription": "Salbutamol inhaler as needed, avoid triggers"},
    "malaria":   {"disease": "Malaria",        "prescription": "Artemether-Lumefantrine, consult doctor immediately"},
    "dengue":    {"disease": "Dengue Fever",   "prescription": "Rest, fluids, Paracetamol – NO Aspirin. Monitor platelets."},
}

def diagnose(symptoms_text: str):
    text = symptoms_text.lower()
    for keyword, result in SYMPTOM_MAP.items():
        if keyword in text:
            return result["disease"], result["prescription"]
    return "General Checkup Required", "Consult nearest doctor or ASHA worker"


# ═══════════════════════════════════════════════════════
#  ROUTES
# ═══════════════════════════════════════════════════════

@app.route("/", methods=["GET"])
def index():
    return send_from_directory('web', 'index.html')


# ─── Patient Profile ───
@app.route("/api/patient/save", methods=["POST"])
def save_patient():
    data = request.get_json()
    name = data.get("name", "").strip()
    if not name:
        return jsonify({"error": "Name is required"}), 400

    patients = load_json(PATIENTS_FILE)
    patient_id = name.lower().replace(" ", "_")

    patients[patient_id] = {
        "id":         patient_id,
        "name":       data.get("name"),
        "age":        data.get("age"),
        "gender":     data.get("gender"),
        "weight":     data.get("weight"),
        "bloodGroup": data.get("bloodGroup"),
        "allergies":  data.get("allergies"),
        "diseases":   data.get("diseases"),
        "medications":data.get("medications"),
        "updatedAt":  datetime.now().isoformat(),
    }
    save_json(PATIENTS_FILE, patients)
    return jsonify({"success": True, "patientId": patient_id})


@app.route("/api/patient/<patient_id>", methods=["GET"])
def get_patient(patient_id):
    patients = load_json(PATIENTS_FILE)
    p = patients.get(patient_id)
    if not p:
        return jsonify({"error": "Patient not found"}), 404
    return jsonify(p)


# ─── Medical Record (Symptoms + Diagnosis) ───
@app.route("/api/record/save", methods=["POST"])
def save_record():
    data = request.get_json()
    patient_id = data.get("patientId", "").strip()
    symptoms   = data.get("symptoms", "")

    disease, prescription = diagnose(symptoms)

    records = load_json(RECORDS_FILE)
    if patient_id not in records:
        records[patient_id] = []

    record = {
        "id":              len(records[patient_id]) + 1,
        "symptoms":        symptoms,
        "aiDisease":       disease,
        "aiPrescription":  prescription,
        "doctorNotes":     data.get("doctorNotes", ""),
        "createdAt":       datetime.now().isoformat(),
    }
    records[patient_id].append(record)
    save_json(RECORDS_FILE, records)

    return jsonify({
        "success":        True,
        "aiDisease":      disease,
        "aiPrescription": prescription,
        "record":         record,
    })


@app.route("/api/record/history/<patient_id>", methods=["GET"])
def get_history(patient_id):
    records = load_json(RECORDS_FILE)
    history = records.get(patient_id, [])
    return jsonify({"patientId": patient_id, "history": history})


# ─── Doctor notes update ───
@app.route("/api/record/doctor-notes", methods=["POST"])
def update_doctor_notes():
    data = request.get_json()
    patient_id = data.get("patientId", "")
    record_id  = data.get("recordId")
    notes      = data.get("notes", "")

    records = load_json(RECORDS_FILE)
    history = records.get(patient_id, [])

    for rec in history:
        if rec["id"] == record_id:
            rec["doctorNotes"] = notes
            rec["updatedAt"]   = datetime.now().isoformat()
            save_json(RECORDS_FILE, records)
            return jsonify({"success": True, "message": "Doctor notes saved"})

    return jsonify({"error": "Record not found"}), 404


# ─── Symptom-only AI diagnosis (no save) ───
@app.route("/api/diagnose", methods=["POST"])
def diagnose_only():
    data     = request.get_json()
    symptoms = data.get("symptoms", "")
    disease, prescription = diagnose(symptoms)
    return jsonify({
        "symptoms":    symptoms,
        "disease":     disease,
        "prescription": prescription,
    })


if __name__ == "__main__":
    print("🏥 Rural Healthcare API starting on http://localhost:5000")
    app.run(debug=True, host="0.0.0.0", port=5000)
