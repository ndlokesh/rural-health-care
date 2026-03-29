// 📌 Shared global variables for the entire app

// 🧑 Patient Personal Details
String patientName = "";
String patientAge = "";
String patientGender = "";
String patientWeight = "";
String bloodGroup = "";

// 🔑 Backend patient ID (auto-generated from name)
String patientId = "";

// 🏥 Medical Details
String patientSymptoms = "";
String patientAllergies = "";
String existingDiseases = "";
String currentMedications = "";

// 🤖 AI + Doctor Prescription
String aiDisease = "";
String aiPrescription = "";
String doctorPrescription = "";

// 📜 Patient History (stores past records)
List<String> patientHistory = [];

// 📡 Backend patient history records
List<Map<String, dynamic>> cloudHistory = [];