import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:turf/post_match.dart';
import 'package:turf/view_request.dart';

class MatchesView extends StatefulWidget {
  @override
  _MatchesViewState createState() => _MatchesViewState();
}

class _MatchesViewState extends State<MatchesView> {
  List<dynamic> matches = [];
  bool isLoading = true;
  bool hasError = false;

  @override
  void initState() {
    super.initState();
    fetchMatches();
  }

  // Function to fetch matches and filter out past ones
  Future<void> fetchMatches() async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String urls = sh.getString('url') ?? '';
      String lid = sh.getString('lid') ?? '';  // User ID to be used for filtering
      String url = '$urls/my_matches/$lid';  // Construct the URL to fetch data

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        var fetchedMatches = json.decode(response.body);

        // Get the current date-time
        DateTime currentDateTime = DateTime.now();

        // Filter out matches that are in the past (compare both date and time)
        List<dynamic> upcomingMatches = fetchedMatches.where((match) {
          // Assuming match['date'] is in ISO 8601 format like "2025-03-11T15:30:00"
          DateTime matchDateTime = DateTime.parse(match['date']);  // Parse the match's date-time
          return matchDateTime.isAfter(currentDateTime);  // Keep only future matches
        }).toList();

        setState(() {
          matches = upcomingMatches;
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
    }
  }

  // Refresh function that is triggered when the user pulls down to refresh
  Future<void> _refreshMatches() async {
    setState(() {
      isLoading = true;  // Set loading state before fetching
      hasError = false;  // Reset error state
    });
    await fetchMatches();  // Fetch matches again
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Matches",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.black,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : hasError
          ? const Center(child: Text("Error loading data", style: TextStyle(color: Colors.red)))
          : RefreshIndicator(
        onRefresh: _refreshMatches,  // Attach the refresh function here
        child: ListView.builder(
          itemCount: matches.length,
          itemBuilder: (context, index) {
            var match = matches[index];
            return Card(
              color: Colors.grey[900], // Premium black background for cards
              elevation: 3,
              margin: const EdgeInsets.all(10),
              child: ListTile(
                title: Text(
                  "Match: ${match['match']}",
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Turf: ${match['turf']}", style: const TextStyle(color: Colors.white70)),
                    Text("User: ${match['user']}", style: const TextStyle(color: Colors.white70)),
                    Text("Type: ${match['type']}", style: const TextStyle(color: Colors.white70)),
                    Text("Date: ${match['date']}", style: const TextStyle(color: Colors.white70)),
                    Text("Players Limit: ${match['no_of_players']}", style: const TextStyle(color: Colors.white70)),
                    Text("Players Joined: ${match['nop']}", style: const TextStyle(color: Colors.white70)),
                    Text("Remaining Spots: ${match['remaining_spots']}", style: const TextStyle(color: Colors.white70)),
                    Text("Details: ${match['details']}", style: const TextStyle(color: Colors.white70)),
                    // View request button
                    ElevatedButton(
                      onPressed: () async {
                        SharedPreferences sh = await SharedPreferences.getInstance();
                        sh.setString("mid", match['id'].toString());  // Store match ID
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => ViewRequest()),  // Redirect to ViewRequestPage
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red, // Red button style
                      ),
                      child: const Text(
                        "View request",
                        style: TextStyle(color: Colors.white), // White text for the button
                      ),
                    ),
                  ],
                ),
                trailing: const Icon(
                  Icons.sports_soccer,
                  color: Colors.white,
                ),
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => MatchRegistrationPage()),
          );
        },
        backgroundColor: Colors.red, // Red floating button
        child: const Icon(Icons.add, color: Colors.white),
      ),
      backgroundColor: Colors.black, // Set the background color to black
    );
  }
}
