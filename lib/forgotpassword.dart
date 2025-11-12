import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class Forgotpass extends StatefulWidget {
  final String turfId; // Receiving Turf ID from previous page

  Forgotpass({required this.turfId});

  @override
  _ForgotpassState createState() => _ForgotpassState();
}

class _ForgotpassState extends State<Forgotpass> {
  TextEditingController complaintController = TextEditingController();

  Future<void> addComplaint() async {
    SharedPreferences sh = await SharedPreferences.getInstance();
    String baseUrl = sh.getString('url') ?? '';  // Fetch the base URL
    String url = '$baseUrl/forget_password_user';  // Assuming this is the correct backend endpoint

    String email = complaintController.text;  // Using the complaintController to get the email input

    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please enter your email address')),
      );
      return;
    }

    try {
      // Sending the POST request to the backend with the email as a parameter
      final response = await http.post(
        Uri.parse(url),
        body: {
          'email': email,  // Send the email address to the backend
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        String status = data['status'];
        String message = data['message'];

        if (status == 'ok') {
          // If the backend returns a successful response
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(message)),
          );
        } else {
          // If the backend returns an error response
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(message)),
          );
        }
      } else {
        // If the response status code is not 200
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to reset password')),
        );
      }
    } catch (e) {
      // If there's an error (like a network error)
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(' Email'),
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
                labelText: 'Enter Email',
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
                'Submit ',
                style: TextStyle(fontSize: 16, color: Colors.white),
              ),
            ),
            const SizedBox(height: 20),
            // Complaints list section (Not being fetched in this version)
            // Expanded(
            //   child: Center(
            //     child: Text(
            //       'No complaints found', // This can be updated when complaints are fetched
            //       style: const TextStyle(color: Colors.white),
            //     ),
            //   ),
            // ),
          ],
        ),
      ),
    );
  }
}
