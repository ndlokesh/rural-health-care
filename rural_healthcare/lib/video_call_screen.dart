import 'package:flutter/material.dart';
import 'package:jitsi_meet_flutter_sdk/jitsi_meet_flutter_sdk.dart';

class VideoCallScreen extends StatefulWidget {
  const VideoCallScreen({super.key});

  @override
  State<VideoCallScreen> createState() => _VideoCallScreenState();
}

class _VideoCallScreenState extends State<VideoCallScreen> {

  final JitsiMeet jitsiMeet = JitsiMeet();

  Future<void> startMeeting() async {
    try {

      var options = JitsiMeetConferenceOptions(
        room: "DoctorPatientConsultation123",
      );

      await jitsiMeet.join(options);

    } catch (error) {
      print("Error joining meeting: $error");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Video Consultation"),
        backgroundColor: Colors.green,
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: startMeeting,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(
              horizontal: 40,
              vertical: 15,
            ),
          ),
          child: const Text(
            "Start Video Call",
            style: TextStyle(fontSize: 18),
          ),
        ),
      ),
    );
  }
}