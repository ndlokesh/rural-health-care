import 'package:flutter/material.dart';
import 'shared_data.dart';
import 'main.dart';
import 'api_service.dart';


class LoginScreen extends StatefulWidget {
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final name = TextEditingController();
  final age = TextEditingController();
  final gender = TextEditingController();
  final weight = TextEditingController();
  final blood = TextEditingController();
  final allergy = TextEditingController();
  final disease = TextEditingController();
  final medicine = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF00BFA5), Color(0xFF00796B)],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 60),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Health Profile",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                "Keep your medical details updated for better AI diagnosis",
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
              const SizedBox(height: 30),
              _buildInputCard(),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: () async {
                    patientName = name.text;
                    patientAge = age.text;
                    patientGender = gender.text;
                    patientWeight = weight.text;
                    bloodGroup = blood.text;
                    patientAllergies = allergy.text;
                    existingDiseases = disease.text;
                    currentMedications = medicine.text;

                    // 📡 Save to backend and get patientId
                    final id = await ApiService.savePatient(
                      name: patientName,
                      age: patientAge,
                      gender: patientGender,
                      weight: patientWeight,
                      bloodGroup: bloodGroup,
                      allergies: patientAllergies,
                      diseases: existingDiseases,
                      medications: currentMedications,
                    );
                    patientId = id ?? patientName.toLowerCase().replaceAll(' ', '_');

                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => HomeScreen()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF00796B),
                    elevation: 5,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Text(
                    "Continue to Portal",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputCard() {
    return Card(
      elevation: 10,
      shadowColor: Colors.black26,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildTextField(name, "Full Name", Icons.person_outline),
            _buildTextField(age, "Age", Icons.calendar_today_outlined),
            _buildTextField(gender, "Gender", Icons.wc_outlined),
            _buildTextField(weight, "Weight (kg)", Icons.monitor_weight_outlined),
            _buildTextField(blood, "Blood Group", Icons.bloodtype_outlined),
            const Divider(height: 30),
            _buildTextField(allergy, "Allergies", Icons.warning_amber_outlined),
            _buildTextField(disease, "Existing Diseases", Icons.medical_services_outlined),
            _buildTextField(medicine, "Current Medications", Icons.medication_outlined),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: const Color(0xFF00796B)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.grey[100],
          contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
        ),
      ),
    );
  }
}