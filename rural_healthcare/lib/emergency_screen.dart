import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key});

  Future<void> _makeCall(String number) async {
    final Uri url = Uri(scheme: 'tel', path: number);
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF1F2),
      appBar: AppBar(
        title: const Text("Emergency Services", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: const Color(0xFFE11D48),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: const Color(0xFFE11D48).withOpacity(0.2), blurRadius: 20, spreadRadius: 5),
                ],
              ),
              child: const Icon(Icons.emergency_share_rounded, size: 80, color: Color(0xFFE11D48)),
            ),
            const SizedBox(height: 40),
            const Text(
              "Instant Assistance",
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF881337)),
            ),
            const SizedBox(height: 12),
            const Text(
              "Connect to the nearest medical emergency responders immediately.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.black54),
            ),
            const SizedBox(height: 50),
            _buildEmergencyButton(
              context,
              label: "CALL AMBULANCE (108)",
              icon: Icons.airport_shuttle_rounded,
              color: const Color(0xFFE11D48),
              onPressed: () => _makeCall("108"),
            ),
            const SizedBox(height: 20),
            _buildEmergencyButton(
              context,
              label: "POLICE HELP (100)",
              icon: Icons.local_police_rounded,
              color: const Color(0xFF1E293B),
              onPressed: () => _makeCall("100"),
            ),
            const SizedBox(height: 20),
            _buildEmergencyButton(
              context,
              label: "FIRE EMERGENCY (101)",
              icon: Icons.fire_truck_rounded,
              color: const Color(0xFFD97706),
              onPressed: () => _makeCall("101"),
            ),
            const SizedBox(height: 40),
            const Card(
              color: Colors.white,
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue),
                    SizedBox(width: 15),
                    Expanded(
                      child: Text(
                        "Your current location is being shared with emergency services for faster response.",
                        style: TextStyle(fontSize: 12, color: Colors.black45),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmergencyButton(BuildContext context, {required String label, required IconData icon, required Color color, required VoidCallback onPressed}) {
    return SizedBox(
      width: double.infinity,
      height: 70,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 28, color: Colors.white),
        label: Text(label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          elevation: 4,
          shadowColor: color.withOpacity(0.4),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
      ),
    );
  }
}