import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:url_launcher/url_launcher.dart';

import 'shared_data.dart';
import 'video_call_screen.dart';
import 'api_service.dart';

class PatientScreen extends StatefulWidget {
  @override
  _PatientScreenState createState() => _PatientScreenState();
}

class _PatientScreenState extends State<PatientScreen> {
  late stt.SpeechToText _speech;
  bool _isListening = false;
  String _text = "Press the mic and speak";

  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
  }

  void _listen() async {
    if (!_isListening) {
      bool available = await _speech.initialize();
      if (available) {
        setState(() => _isListening = true);
        _speech.listen(
          onResult: (result) => setState(() {
            _text = result.recognizedWords;
            patientSymptoms = _text;
            generateAIPrescription(_text);
          }),
        );
      }
    } else {
      setState(() => _isListening = false);
      _speech.stop();
    }
  }

  void generateAIPrescription(String input) {
    input = input.toLowerCase();

    // Local instant prediction (for immediate UI feedback)
    if (input.contains("fever")) {
      aiDisease = "Fever"; aiPrescription = "Paracetamol, Drink water, Take rest";
    } else if (input.contains("headache")) {
      aiDisease = "Headache"; aiPrescription = "Ibuprofen, Rest in quiet place";
    } else if (input.contains("cough")) {
      aiDisease = "Cough"; aiPrescription = "Cough syrup, Warm fluids";
    } else if (input.contains("cold")) {
      aiDisease = "Common Cold"; aiPrescription = "Antihistamine, Steam inhalation";
    } else {
      aiDisease = "General Checkup Required"; aiPrescription = "Consult doctor";
    }
    setState(() {});

    // 📡 Then send to backend for cloud save + richer diagnosis
    ApiService.diagnoseAndSave(
      patientId: patientId,
      symptoms: input,
    ).then((result) {
      setState(() {
        aiDisease      = result['aiDisease']      ?? aiDisease;
        aiPrescription = result['aiPrescription'] ?? aiPrescription;
      });
      // Also push to local history string for PDF
      patientHistory.add(
        "Name: $patientName\nDisease: $aiDisease\nMedicine: $aiPrescription\nDate: ${DateTime.now()}\n",
      );
    });
  }

  Future<void> generatePDF() async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text("Health Report", style: pw.TextStyle(fontSize: 24)),
              pw.SizedBox(height: 20),
              pw.Text("Patient Name: $patientName"),
              pw.Text("Age: $patientAge"),
              pw.Text("Gender: $patientGender"),
              pw.Text("Weight: $patientWeight"),
              pw.Text("Blood Group: $bloodGroup"),
              pw.SizedBox(height: 10),
              pw.Text("Allergies: $patientAllergies"),
              pw.Text("Existing Diseases: $existingDiseases"),
              pw.Text("Current Medications: $currentMedications"),
              pw.SizedBox(height: 20),
              pw.Text("Symptoms:"),
              pw.Text(_text),
              pw.SizedBox(height: 20),
              pw.Text("Detected Disease: $aiDisease"),
              pw.Text("Prescribed Medicines: $aiPrescription"),
              pw.SizedBox(height: 20),
              pw.Text("Date: ${DateTime.now()}"),
            ],
          );
        },
      ),
    );
    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  String translateToEnglish(String input) {
    input = input.toLowerCase();
    Map<String, String> dictionary = {
      "జ్వరం": "I have fever",
      "నొప్పి": "I have pain",
      "తలనొప్పి": "I have headache",
      "దగ్గు": "I have cough",
      "జలుబు": "I have cold",
      "बुखार": "I have fever",
      "सिर दर्द": "I have headache",
      "खांसी": "I have cough",
      "जुकाम": "I have cold",
    };
    for (String key in dictionary.keys) {
      if (input.contains(key)) return dictionary[key]!;
    }
    return input;
  }

  Future<void> callTollFree() async {
    final Uri phoneUri = Uri(scheme: 'tel', path: '1800123456');
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    }
  }

  void orderMedicine() {
    if (aiPrescription.isEmpty) {
      _showInfoDialog("No Prescription", "Enter symptoms first");
    } else {
      _showInfoDialog("Medicine Delivery", "Medicines:\n$aiPrescription");
    }
  }

  void _showInfoDialog(String title, String content) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(content),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("OK"))
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text("Symptom Analyzer", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: const Color(0xFF00BFA5),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildPatientHeader(),
            const SizedBox(height: 20),
            _buildSymptomInput(),
            const SizedBox(height: 20),
            _buildResultCard(),
            const SizedBox(height: 30),
            _buildActionsGrid(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.large(
        onPressed: _listen,
        backgroundColor: _isListening ? Colors.redAccent : const Color(0xFF00BFA5),
        child: Icon(_isListening ? Icons.stop : Icons.mic, color: Colors.white),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildPatientHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: Color(0xFFE0F2F1),
            radius: 30,
            child: Icon(Icons.person_outline, color: Color(0xFF00BFA5)),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(patientName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                Text("$patientAge Years | $patientGender | $bloodGroup", style: const TextStyle(color: Colors.grey)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSymptomInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Describe your clinical symptoms", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
        const SizedBox(height: 10),
        TextField(
          controller: _controller,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: "E.g., I have a high fever and a persistent cough...",
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
            contentPadding: const EdgeInsets.all(16),
          ),
          onChanged: (val) {
             setState(() {
                _text = val;
                patientSymptoms = _text;
                generateAIPrescription(_text);
              });
          },
        ),
        const SizedBox(height: 10),
        if (_text != "Press the mic and speak" && _text.isNotEmpty)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFFE3F2FD), borderRadius: BorderRadius.circular(12)),
            child: Text("Voice Recognition: $_text", style: const TextStyle(fontStyle: FontStyle.italic)),
          ),
      ],
    );
  }

  Widget _buildResultCard() {
    return Card(
      elevation: 4,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                const Icon(Icons.auto_awesome, color: Colors.amber),
                const SizedBox(width: 10),
                const Text("AI PREDICTION", style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2)),
              ],
            ),
            const Divider(height: 30),
            _buildResultRow("Detected:", aiDisease, Colors.redAccent),
            const SizedBox(height: 12),
            _buildResultRow("Advice:", aiPrescription, Colors.blueAccent),
          ],
        ),
      ),
    );
  }

  Widget _buildResultRow(String label, String value, Color color) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 80, child: Text(label, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold))),
        Expanded(child: Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold))),
      ],
    );
  }

  Widget _buildActionsGrid() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        _buildActionTile(Icons.picture_as_pdf, "Report", generatePDF),
        _buildActionTile(Icons.translate, "Translate", () {
          setState(() => _text = translateToEnglish(_text));
        }),
        _buildActionTile(Icons.video_call, "Consult", () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const VideoCallScreen()));
        }),
        _buildActionTile(Icons.phone_in_talk, "Helpline", callTollFree),
        _buildActionTile(Icons.shopping_cart, "Pharmacy", orderMedicine),
      ],
    );
  }

  Widget _buildActionTile(IconData icon, String label, VoidCallback onTap) {
    return SizedBox(
      width: (MediaQuery.of(context).size.width - 64) / 3,
      child: InkWell(
        onTap: onTap,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF00BFA5).withOpacity(0.1),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(icon, color: const Color(0xFF00BFA5)),
            ),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}