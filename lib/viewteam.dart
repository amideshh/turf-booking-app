import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class UserTeamsPage extends StatefulWidget {
  final String tournamentId;

  UserTeamsPage({required this.tournamentId});

  @override
  _UserTeamsPageState createState() => _UserTeamsPageState();
}

class _UserTeamsPageState extends State<UserTeamsPage> {
  List<dynamic> teams = [];
  bool isLoading = true;
  bool hasError = false;

  @override
  void initState() {
    super.initState();
    fetchUserTeams();
  }

  Future<void> fetchUserTeams() async {
    setState(() {
      isLoading = true;
    });
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String urls = sh.getString('url') ?? '';
      String lid = sh.getString('lid') ?? '';
      String url = '$urls/user_teams_in_tournament';

      final response = await http.post(
        Uri.parse(url),
        body: {'lid': lid, 'tid': widget.tournamentId},
      );

      if (response.statusCode == 200) {
        var jsonData = json.decode(response.body);
        setState(() {
          teams = jsonData['teams'];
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

  Future<void> deleteTeam(int teamId) async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String urls = sh.getString('url') ?? '';
      String url = '$urls/delete_user_team';

      final response = await http.post(
        Uri.parse(url),
        body: {'team_id': teamId.toString()},
      );

      if (response.statusCode == 200 && json.decode(response.body)['status'] == 'ok') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Team deleted successfully")),
        );
        fetchUserTeams(); // Refresh the list automatically after deletion
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to delete team")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error deleting team")),
      );
    }
  }

  // No need for _refreshTeams anymore, as fetchUserTeams is called after delete.

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Your Teams"),
        backgroundColor: Colors.black,
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : hasError
          ? Center(child: Text("Error loading data", style: TextStyle(color: Colors.red)))
          : ListView.builder(
        itemCount: teams.length,
        itemBuilder: (context, index) {
          var team = teams[index];
          return Card(
            color: Colors.grey[900],
            margin: EdgeInsets.all(8.0),
            child: ListTile(
              title: Text(
                team['team_name'],
                style: TextStyle(color: Colors.white),
              ),
              trailing: IconButton(
                icon: Icon(Icons.delete, color: Colors.white),
                onPressed: () => deleteTeam(team['id']),
              ),
            ),
          );
        },
      ),
      backgroundColor: Colors.black,
    );
  }
}