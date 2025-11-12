import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class RegisterTeamPage extends StatefulWidget {
  final String tournamentId;

  RegisterTeamPage({required this.tournamentId});

  @override
  _RegisterTeamPageState createState() => _RegisterTeamPageState();
}

class _RegisterTeamPageState extends State<RegisterTeamPage> {
  final TextEditingController _teamController = TextEditingController();
  bool isLoading = false;

  // Register team method
  Future<void> registerTeam() async {
    if (_teamController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please enter a team name")),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String urls = sh.getString('url') ?? '';
      String lid = sh.getString('lid') ?? '';
      String url = '$urls/addtournamentteam';

      final response = await http.post(
        Uri.parse(url),
        body: {
          'tid': widget.tournamentId,
          'lid': lid,
          'team': _teamController.text,
        },
      );

      var jsonResponse = json.decode(response.body);

      if (jsonResponse['status'] == 'ok') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Team registered successfully")),
        );
        // Optional: Navigate back or refresh the page (if needed)
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Registration failed")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error occurred: $e")),
      );
    }

    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Register Team", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.black, // Black app bar
      ),
      body: Container(
        color: Colors.black, // Background color for the body
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Enter your team name:",
              style: TextStyle(fontSize: 18, color: Colors.white),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _teamController,
              style: const TextStyle(color: Colors.white), // White text inside the field
              decoration: InputDecoration(
                labelText: "Team Name",
                labelStyle: const TextStyle(color: Colors.white70), // Lighter label text
                border: OutlineInputBorder(),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white70), // Light border
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.red), // Red focused border
                ),
              ),
            ),
            const SizedBox(height: 20),
            isLoading
                ? const Center(child: CircularProgressIndicator()) // Keep the progress indicator centered
                : ElevatedButton(
              onPressed: registerTeam,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
              ),
              child: const Text("Register", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
