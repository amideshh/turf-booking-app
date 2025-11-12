import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class TournamentPage extends StatefulWidget {
  @override
  _TournamentPageState createState() => _TournamentPageState();
}

class _TournamentPageState extends State<TournamentPage> {
  List<dynamic> tournaments = [];

  TextEditingController venueController = TextEditingController();
  TextEditingController detailsController = TextEditingController();
  TextEditingController feeController = TextEditingController();
  TextEditingController teamsController = TextEditingController(); // Added this

  @override
  void initState() {
    super.initState();
    fetchTournaments();
  }

  Future<void> fetchTournaments() async {
    SharedPreferences sh = await SharedPreferences.getInstance();
    String urls = sh.getString('url') ?? '';
    String lid = sh.getString('lid') ?? '';

    // Log URLs for debugging
    print('Fetching tournaments from: $urls/tournaments/$lid');

    final response = await http.get(Uri.parse(urls + '/tournaments/' + lid));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      setState(() {
        tournaments = data;
      });
      print('Fetched tournaments: $tournaments');  // Log the fetched tournaments
    } else {
      print("Failed to load tournaments: ${response.statusCode}");
    }
  }

  Future<void> addTournament() async {
    // Get the values from SharedPreferences
    SharedPreferences sh = await SharedPreferences.getInstance();
    String urls = sh.getString('url') ?? '';
    String lid = sh.getString('lid') ?? '';
    String url = '$urls/add_tournament';

    // Check if any of the fields are empty and show a message if so
    if (venueController.text.isEmpty) {
      showError('Please enter the venue');
      return;
    } else if (detailsController.text.isEmpty) {
      showError('Please enter the tournament details');
      return;
    } else if (feeController.text.isEmpty) {
      showError('Please enter the fee');
      return;
    } else if (teamsController.text.isEmpty) {
      showError('Please enter the number of teams');
      return;
    }

    // Log request details for debugging
    print('Adding tournament to: $url');

    try {
      final response = await http.post(
        Uri.parse(url),
        body: {
          'Venue': venueController.text,
          'Details': detailsController.text,
          'Fee': feeController.text,
          'Teams': teamsController.text, // Send the number of teams
          'Status': 'pending',
          'lid': lid,
        },
      );

      if (response.statusCode == 200) {
        fetchTournaments();
        clearFields();
        print('Tournament added');
      } else {
        print('Failed to add tournament: ${response.statusCode}');
        showError('Failed to add tournament. Please try again.');
      }
    } catch (e) {
      print('Error occurred while adding tournament: $e');
      showError('Error occurred while adding tournament. Please try again.');
    }
  }

// Method to show error messages
  void showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message, style: TextStyle(color: Colors.white)), backgroundColor: Colors.red),
    );
  }

  Future<void> deleteTournament(int id) async {
    SharedPreferences sh = await SharedPreferences.getInstance();
    String urls = sh.getString('url') ?? '';
    String url = '$urls/deletetournament/$id';

    await http.get(Uri.parse(url));
    fetchTournaments();
    print('Tournament deleted');
  }

  void clearFields() {
    venueController.clear();
    detailsController.clear();
    feeController.clear();
    teamsController.clear();  // Clear the teams field
  }

  void viewTeams(int tournamentId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TeamsPage(tournamentId: tournamentId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tournament Management', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.black, // Black app bar
      ),
      body: Container(
        color: Colors.black, // Body background color
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: venueController,
              style: const TextStyle(color: Colors.white), // White text
              decoration: InputDecoration(
                labelText: 'Venue',
                labelStyle: const TextStyle(color: Colors.white70), // Light label
                border: OutlineInputBorder(),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white70), // Light border
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.red), // Red border on focus
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: detailsController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Details',
                labelStyle: const TextStyle(color: Colors.white70),
                border: OutlineInputBorder(),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white70),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.red),
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: feeController,
              style: const TextStyle(color: Colors.white),
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Fee',
                labelStyle: const TextStyle(color: Colors.white70),
                border: OutlineInputBorder(),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white70),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.red),
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: teamsController, // New TextField for number of teams
              style: const TextStyle(color: Colors.white),
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Number of Teams',
                labelStyle: const TextStyle(color: Colors.white70),
                border: OutlineInputBorder(),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white70),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.red),
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: addTournament,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
              ),
              child: const Text("Add Tournament", style: TextStyle(color: Colors.white)),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: tournaments.isEmpty
                  ? Center(child: Text("No tournaments available", style: TextStyle(color: Colors.white)))
                  : ListView.builder(
                itemCount: tournaments.length,
                itemBuilder: (context, index) {
                  var tournament = tournaments[index];
                  return Card(
                    margin: EdgeInsets.symmetric(vertical: 8),
                    color: Colors.black, // Black background for each card
                    child: ListTile(
                      title: Text(
                        tournament['Venue'],
                        style: const TextStyle(color: Colors.white), // White text
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Details: ${tournament['Details']}",
                            style: const TextStyle(color: Colors.white70), // Light text
                          ),
                          Text(
                            "Fee: ₹${tournament['Fee']}",
                            style: const TextStyle(color: Colors.white70),
                          ),
                          Text(
                            "Teams: ${tournament['Teams']}", // Display the number of teams
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.group, color: Colors.white), // White icon
                            onPressed: () => viewTeams(tournament['id']),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.white),
                            onPressed: () => deleteTournament(tournament['id']),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TeamsPage extends StatefulWidget {
  final int tournamentId;

  TeamsPage({required this.tournamentId});

  @override
  _TeamsPageState createState() => _TeamsPageState();
}

class _TeamsPageState extends State<TeamsPage> {
  List<dynamic> teams = [];

  @override
  void initState() {
    super.initState();
    fetchTeams();
  }

  Future<void> fetchTeams() async {
    SharedPreferences sh = await SharedPreferences.getInstance();
    String urls = sh.getString('url') ?? '';
    String url = '$urls/view_teams/${widget.tournamentId}';

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      setState(() {
        teams = data;
      });
      print('Fetched teams: $teams');
    } else {
      print("Failed to load teams: ${response.statusCode}");
    }
  }




  Future<void> deleteTeam(int teamId) async {
    SharedPreferences sh = await SharedPreferences.getInstance();
    String urls = sh.getString('url') ?? '';
    final response = await http.delete(Uri.parse('$urls/delete_team/$teamId'));

    if (response.statusCode == 200) {
      fetchTeams(); // Refresh the team list after deletion
      ScaffoldMessenger.of(context).showSnackBar( // Show success message
        SnackBar(
          content: Text('Team deleted successfully'),
          backgroundColor: Colors.green, // Optional: green background for success
        ),
      );
    } else {
      print("Failed to delete team");
      ScaffoldMessenger.of(context).showSnackBar( // Show error message
        SnackBar(
          content: Text('Failed to delete team. Please try again.'),
          backgroundColor: Colors.red, // Optional: red background for error
        ),
      );
    }
  }

  Future<void> _refreshTeams() async {
    await fetchTeams();
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Teams in Tournament', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.black,
      ),
      body: Container(
        color: Colors.white,
        padding: const EdgeInsets.all(8.0),
        child: ListView.builder(
          itemCount: teams.length,
          itemBuilder: (context, index) {
            var team = teams[index];
            return Card(
              margin: EdgeInsets.symmetric(vertical: 8),
              color: Colors.black,
              child: ListTile(
                title: Text(
                  team['team_name'],
                  style: const TextStyle(color: Colors.white),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Registered by: ${team['user_name']}",
                      style: const TextStyle(color: Colors.white70),
                    ),
                    Text(
                      "Phone: ${team['user_phone']}",
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
                trailing: IconButton( // Added trailing IconButton
                  icon: const Icon(Icons.delete, color: Colors.white),
                  onPressed: () {
                    deleteTeam(team['id']);
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
