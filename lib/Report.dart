import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ReportTurfPage extends StatefulWidget {
  final int userId;
  final int slotId;  // Pass slotId instead of turfId

  const ReportTurfPage({Key? key, required this.userId, required this.slotId}) : super(key: key);

  @override
  _ReportTurfPageState createState() => _ReportTurfPageState();
}

class _ReportTurfPageState extends State<ReportTurfPage> {
  TextEditingController reasonController = TextEditingController();

  // Function to submit the report
  Future<void> submitReport() async {
    // Check if reason is empty
    if (reasonController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a reason for reporting")),
      );
      return;
    }

    try {
      // Get the base URL from SharedPreferences
      SharedPreferences sh = await SharedPreferences.getInstance();
      String urls = sh.getString('url') ?? ''; // Get base URL
      String apiUrl = '$urls/report_turf'; // Append endpoint for reporting the turf

      // Send the report via POST request
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "user_id": widget.userId,
          "reason": reasonController.text,
          "sid": widget.slotId, // Use slotId instead of turfId
        }),
      );

      final responseData = jsonDecode(response.body);

      // Show message based on response
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(responseData["message"])),
      );

      if (response.statusCode == 200) {
        Navigator.pop(context); // Close the report page after successful submission
      }
    } catch (e) {
      // Error handling for failed request
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to submit report. Try again.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Report Turf"),
        backgroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Input field for reason
            TextField(
              controller: reasonController,
              decoration: const InputDecoration(
                labelText: "Enter your reason",
                labelStyle: TextStyle(color: Colors.white),
                filled: true,
                fillColor: Colors.black,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                  borderSide: BorderSide(color: Colors.white),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                  borderSide: BorderSide(color: Colors.red),
                ),
              ),
              maxLines: 3,
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 20),
            // Submit button
            ElevatedButton(
              onPressed: submitReport,
              child: const Text("Submit Report"),
              style: ElevatedButton.styleFrom(
                primary: Colors.red,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 30),
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
