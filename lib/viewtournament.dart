import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:turf/viewteam.dart';

class TournamentListPage extends StatefulWidget {
  @override
  _TournamentListPageState createState() => _TournamentListPageState();
}

class _TournamentListPageState extends State<TournamentListPage> {
  List<dynamic> tournaments = [];
  bool isLoading = true;
  bool hasError = false;

  @override
  void initState() {
    super.initState();
    fetchTournaments();
  }

  Future<void> fetchTournaments() async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String urls = sh.getString('url') ?? '';
      String lid = sh.getString('lid') ?? '';
      String url = '$urls/view_other_tournaments';

      final response = await http.post(Uri.parse(url), body: {'lid': lid});

      if (response.statusCode == 200) {
        var jsonData = json.decode(response.body);
        setState(() {
          tournaments = jsonData['tournaments'];

          // Sort tournaments by 'created_at' in descending order (newest first)
          tournaments.sort((a, b) {
            DateTime dateA = DateTime.parse(a['created_at']);
            DateTime dateB = DateTime.parse(b['created_at']);
            return dateB.compareTo(dateA); // Reverse compare to get descending order
          });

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



  // Register team method
  Future<void> registerTeam(String tournamentId, String teamName) async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String urls = sh.getString('url') ?? '';
      String lid = sh.getString('lid') ?? '';
      String url = '$urls/addtournamentteam';

      final response = await http.post(
        Uri.parse(url),
        body: {
          'tid': tournamentId,
          'lid': lid,
          'team': teamName,
        },
      );

      var jsonResponse = json.decode(response.body);

      if (jsonResponse['status'] == 'ok') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Team registered successfully")),
        );
        // Reload tournaments after successful registration
        await fetchTournaments();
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
  }

  // Function to show the team registration dialog
  void showTeamRegistrationDialog(String tournamentId) {
    final TextEditingController _teamController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Enter Team Name"),
          content: TextField(
            controller: _teamController,
            decoration: InputDecoration(hintText: 'Team Name'),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                String teamName = _teamController.text;
                if (teamName.isNotEmpty) {
                  Navigator.of(context).pop();
                  registerTeam(tournamentId, teamName); // Register the team
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Please enter a team name")),
                  );
                }
              },
              child: Text("Register"),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text("Cancel"),
            ),
          ],
        );
      },
    );
  }

  Future<void> _refreshTournaments() async {
    setState(() {
      isLoading = true;
      hasError = false;
    });
    await fetchTournaments();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Tournament List", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.black, // Black app bar
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : hasError
          ? const Center(child: Text("Error loading data", style: TextStyle(color: Colors.red)))
          : ListView.builder(
        itemCount: tournaments.length,
        itemBuilder: (context, index) {
          var tournament = tournaments[index];
          bool isFull = tournament['remaining_teams'] <= 0;

          return Card(
            color: Colors.grey[900], // Black card background
            elevation: 3,
            margin: const EdgeInsets.all(10),
            child: ListTile(
              title: Text(
                "Venue: ${tournament['venue']}",
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Details: ${tournament['details']}", style: const TextStyle(color: Colors.white70)),
                  Text("Fee: ₹${tournament['fee']}", style: const TextStyle(color: Colors.white70)),
                  Text("Total Teams: ${tournament['total_teams']}", style: const TextStyle(color: Colors.white70)),
                  Text("Teams Joined: ${tournament['teams_joined']}", style: const TextStyle(color: Colors.white70)),
                  Text("Remaining Teams: ${tournament['remaining_teams']}", style: const TextStyle(color: Colors.white70)),
                  Text("Contact Number: ${tournament['phone']}", style: const TextStyle(color: Colors.white70)),
                ],
              ),
              // ... (your TournamentListPage code)

// Inside the ListTile's trailing Row:
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!isFull) // Conditionally show register button
                    ElevatedButton(
                      onPressed: () {
                        showTeamRegistrationDialog(tournament['id'].toString());
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                      child: const Text("Register Team"),
                    ),
                  IconButton(
                    icon: Icon(Icons.group, color: Colors.white),
                    onPressed: () async {
                      SharedPreferences sh = await SharedPreferences.getInstance();
                      String urls = sh.getString('url') ?? '';
                      String lid = sh.getString('lid') ?? '';
                      String url = '$urls/user_teams_in_tournament';

                      final response = await http.post(
                        Uri.parse(url),
                        body: {'lid': lid, 'tid': tournament['id'].toString()},
                      );

                      if (response.statusCode == 200) {
                        var jsonData = json.decode(response.body);
                        if (jsonData['status'] == 'registered') {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => UserTeamsPage(tournamentId: tournament['id'].toString()),
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("No team has been registered in this tournament")),
                          );
                        }
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Error checking registration")),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
      backgroundColor: Colors.black, // Overall black background
    );
  }
}
