import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ViewRequest extends StatefulWidget {
  @override
  _ViewRequestState createState() => _ViewRequestState();
}

class _ViewRequestState extends State<ViewRequest> {
  List<dynamic> matches = [];
  bool isLoading = true;
  bool hasError = false;

  @override
  void initState() {
    super.initState();
    fetchMatches();
  }

  // Fetching the match requests
  Future<void> fetchMatches() async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String urls = sh.getString('url') ?? '';  // Get the base URL from SharedPreferences
      String lid = sh.getString('mid') ?? '';  // Get match ID from SharedPreferences
      String url = '$urls/matche_requests/$lid';  // Build the full URL for the API call

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        setState(() {
          matches = json.decode(response.body); // Parse the response body to get match requests
          isLoading = false;
        });
      } else {
        setState(() {
          hasError = true;
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        hasError = true;
        isLoading = false;
      });
      print("Error: $e");
    }
  }

  // Function to display the booking dialog
  Future<void> showBookingDialog(int bookingId) async {
    TextEditingController detailsController = TextEditingController();
    TextEditingController numPlayersController = TextEditingController();

    return showDialog<void>(
      context: context,
      barrierDismissible: false, // To prevent closing the dialog by tapping outside
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Enter Booking Details', style: TextStyle(color: Colors.white)),
          backgroundColor: Colors.black,
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                TextField(
                  controller: detailsController,
                  decoration: const InputDecoration(
                    hintText: 'Details',
                    hintStyle: TextStyle(color: Colors.white70),
                    filled: true,
                    fillColor: Colors.grey,
                  ),
                ),
                TextField(
                  controller: numPlayersController,
                  decoration: const InputDecoration(
                    hintText: 'Enter number of players',
                    hintStyle: TextStyle(color: Colors.white70),
                    filled: true,
                    fillColor: Colors.grey,
                  ),
                  keyboardType: TextInputType.number,
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel', style: TextStyle(color: Colors.red)),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Submit', style: TextStyle(color: Colors.red)),
              onPressed: () async {
                String bookingDetails = detailsController.text;
                String numPlayers = numPlayersController.text;

                if (bookingDetails.isNotEmpty && numPlayers.isNotEmpty) {
                  await sendBookingDetailsToServer(bookingId, bookingDetails, numPlayers);
                  Navigator.of(context).pop();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Please fill in all fields")),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  // Send booking details to the server
  Future<void> sendBookingDetailsToServer(int bookingId, String bookingDetails, String numPlayers) async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String urls = sh.getString('url') ?? '';
      String lid = sh.getString('mid') ?? '';
      String url = '$urls/save_booking_details'; // Your Django endpoint to save data

      var response = await http.post(Uri.parse(url), body: {
        'booking_id': bookingId.toString(),
        'booking_details': bookingDetails,
        'num_players': numPlayers,
        'lid': lid,
      });

      if (response.statusCode == 200) {
        var jsonData = json.decode(response.body);
        if (jsonData['status'] == 'ok') {
          print("Booking details saved successfully");
        } else {
          print("Failed to save booking details");
        }
      }
    } catch (e) {
      print("Error sending booking details: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Matches", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.black,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : hasError
          ? const Center(child: Text("Error loading data", style: TextStyle(color: Colors.red)))
          : ListView.builder(
        itemCount: matches.length,
        itemBuilder: (context, index) {
          var match = matches[index];
          return Card(
            color: Colors.grey[900],
            elevation: 3,
            margin: const EdgeInsets.all(10),
            child: ListTile(
              title: Text(
                "User: ${match['user']}",
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Date: ${match['date']}", style: const TextStyle(color: Colors.white70)),
                  Text("Players: ${match['no_of_players']}", style: const TextStyle(color: Colors.white70)),
                  Text("Details: ${match['details']}", style: const TextStyle(color: Colors.white70)),
                ],
              ),
              trailing: const Icon(Icons.sports_soccer, color: Colors.white),
            ),
          );
        },
      ),
      backgroundColor: Colors.black,
    );
  }
}
