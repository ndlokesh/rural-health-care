import 'dart:convert';
import 'package:http/http.dart' as http;

// ─── Change this to your PC's IP if testing on a real Android device ───
// For Flutter Web / Windows desktop: localhost works fine
const String _baseUrl = 'http://localhost:5000';

class ApiService {
  // ──────────────────────────────────────────
  //  Patient
  // ──────────────────────────────────────────

  /// Save (or update) a patient profile. Returns the patientId string.
  static Future<String?> savePatient({
    required String name,
    required String age,
    required String gender,
    required String weight,
    required String bloodGroup,
    required String allergies,
    required String diseases,
    required String medications,
  }) async {
    try {
      final res = await http.post(
        Uri.parse('$_baseUrl/api/patient/save'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name':        name,
          'age':         age,
          'gender':      gender,
          'weight':      weight,
          'bloodGroup':  bloodGroup,
          'allergies':   allergies,
          'diseases':    diseases,
          'medications': medications,
        }),
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        return data['patientId'] as String?;
      }
    } catch (e) {
      print('[ApiService] savePatient error: $e');
    }
    return null;
  }

  // ──────────────────────────────────────────
  //  Diagnosis / Records
  // ──────────────────────────────────────────

  /// Send symptoms → get AI disease + prescription back.
  /// Also saves the record to history. Returns a Map with keys:
  ///   aiDisease, aiPrescription
  static Future<Map<String, String>> diagnoseAndSave({
    required String patientId,
    required String symptoms,
    String doctorNotes = '',
  }) async {
    try {
      final res = await http.post(
        Uri.parse('$_baseUrl/api/record/save'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'patientId':   patientId,
          'symptoms':    symptoms,
          'doctorNotes': doctorNotes,
        }),
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        return {
          'aiDisease':      data['aiDisease']      ?? 'Unknown',
          'aiPrescription': data['aiPrescription'] ?? 'Consult doctor',
        };
      }
    } catch (e) {
      print('[ApiService] diagnoseAndSave error: $e');
    }
    // Fallback to local logic if backend unreachable
    return {
      'aiDisease':      'General Checkup Required',
      'aiPrescription': 'Consult nearest doctor',
    };
  }

  /// Fetch consultation history for a patient.
  static Future<List<Map<String, dynamic>>> getHistory(String patientId) async {
    try {
      final res = await http.get(
        Uri.parse('$_baseUrl/api/record/history/$patientId'),
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        return List<Map<String, dynamic>>.from(data['history'] ?? []);
      }
    } catch (e) {
      print('[ApiService] getHistory error: $e');
    }
    return [];
  }

  /// Update doctor notes for a specific record.
  static Future<bool> updateDoctorNotes({
    required String patientId,
    required int    recordId,
    required String notes,
  }) async {
    try {
      final res = await http.post(
        Uri.parse('$_baseUrl/api/record/doctor-notes'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'patientId': patientId,
          'recordId':  recordId,
          'notes':     notes,
        }),
      );
      return res.statusCode == 200;
    } catch (e) {
      print('[ApiService] updateDoctorNotes error: $e');
      return false;
    }
  }
}
