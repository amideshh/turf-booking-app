import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class UserSendComplaint extends StatefulWidget {
  final String turfId; // Receiving Turf ID from previous page

  UserSendComplaint({required this.turfId});

  @override
  _UserSendComplaintState createState() => _UserSendComplaintState();
}

class _UserSendComplaintState extends State<UserSendComplaint> {
  TextEditingController complaintController = TextEditingController();

  Future<void> addComplaint() async {
    SharedPreferences sh = await SharedPreferences.getInstance();
    String baseUrl = sh.getString('url') ?? '';
    String? userId = sh.getString('lid'); // Ensure it is not null
    String url = '$baseUrl/user_complaint_send';

    // Validation for User ID and Turf ID
    if (userId == null || userId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: User ID is missing!")),
      );
      return;
    }

    if (widget.turfId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: Turf ID is missing!")),
      );
      return;
    }

    // Validation for Complaint Text
    if (complaintController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please enter a complaint')),
      );
      return;
    }

    // Proceed with complaint submission if all validations pass
    final response = await http.post(
      Uri.parse(url),
      body: {
        'lid': userId,
        'tid': widget.turfId,
        'complaint': complaintController.text,
      },
    );

    if (response.statusCode == 200) {
      complaintController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Complaint submitted successfully')),
      );
    } else {
      print("Failed to submit complaint. Response: ${response.body}");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to submit complaint')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Complaint Management'),
        backgroundColor: Colors.black,
      ),
      backgroundColor: Colors.black,
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            // Complaint input field with custom styling
            TextField(
              controller: complaintController,
              decoration: InputDecoration(
                labelText: 'Enter Complaint',
                labelStyle: const TextStyle(color: Colors.white),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Colors.white),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Colors.white),
                ),
              ),
              style: const TextStyle(color: Colors.white),
              maxLines: 3,
            ),
            const SizedBox(height: 10),
            // Submit button styled consistently with previous designs
            ElevatedButton(
              onPressed: addComplaint,
              style: ElevatedButton.styleFrom(
                primary: Colors.red,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: const Text(
                'Submit Complaint',
                style: TextStyle(fontSize: 16, color: Colors.white),
              ),
            ),
            const SizedBox(height: 20),
            // Complaints list section (Not being fetched in this version)
            ComplaintsScreen(),
          ],
        ),
      ),
    );
  }
}

class ComplaintsScreen extends StatefulWidget {
  @override
  _ComplaintsScreenState createState() => _ComplaintsScreenState();
}

class _ComplaintsScreenState extends State<ComplaintsScreen> {
  List<Map<String, dynamic>> complaints = [];
  bool isLoading = true; // Track loading state
  bool hasError = false; // Track error state

  @override
  void initState() {
    super.initState();
    fetchComplaints();
  }

  Future<void> fetchComplaints() async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String baseUrl = sh.getString('url') ?? '';
      String? userId = sh.getString('lid');

      if (baseUrl.isEmpty || userId == null || userId.isEmpty) {
        print("Error: Base URL or User ID is missing");
        setState(() {
          hasError = true;
          isLoading = false;
        });
        return;
      }

      String url = '$baseUrl/view_user_complaint';
      print("Fetching complaints from: $url");

      final response = await http.post(
        Uri.parse(url),
        body: {'lid': userId},
      );

      print("Response Status Code: ${response.statusCode}");
      print("Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print("Parsed Data: $data");

        if (data['status'] == 'error') {
          print("API Error: ${data['message']}");
          setState(() {
            hasError = true;
            isLoading = false;
          });
          return;
        }

        if (data['data'] != null && data['data'] is List) {
          setState(() {
            complaints = List<Map<String, dynamic>>.from(data['data']);
            isLoading = false;
          });
          print("Complaints List Updated: $complaints");
        } else {
          print("Unexpected data format");
          setState(() {
            hasError = true;
            isLoading = false;
          });
        }
      } else {
        print("Failed to load complaints. Status code: ${response.statusCode}");
        setState(() {
          hasError = true;
          isLoading = false;
        });
      }
    } catch (e) {
      print("Error fetching complaints: $e");
      setState(() {
        hasError = true;
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return isLoading
        ? Center(child: const CircularProgressIndicator()) // Show loading indicator
        : hasError
        ? Center(
      child: Text(
        "Failed to load complaints.",
        style: TextStyle(color: Colors.red, fontSize: 16),
      ),
    )
        : complaints.isEmpty
        ? Center(child: const Text("No complaints found."))
        : Expanded(
      child: ListView.builder(
        itemCount: complaints.length,
        itemBuilder: (context, index) {
          var complaint = complaints[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            elevation: 5,
            color: Colors.black, // Card background black
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10), // Rounded corners
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(10),
              title: Text(
                "Turf: ${complaint['Turf']}",
                style: const TextStyle(
                    fontWeight: FontWeight.bold, color: Colors.red), // Red title text
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 5),
                  Text(
                    "📅 Date: ${complaint['date']}",
                    style: const TextStyle(color: Colors.white),
                  ),
                  Text(
                    "📜 Complaint: ${complaint['complaint']}",
                    style: const TextStyle(color: Colors.white),
                  ),
                  Text(
                    "✅ Reply: ${complaint['reply'] ?? 'No reply yet'}",
                    style: const TextStyle(
                        color: Colors.green, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
