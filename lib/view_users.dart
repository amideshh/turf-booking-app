import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:turf/User_chat_with.dart';

class ViewUsers extends StatefulWidget {
  final int userId; // Logged-in user ID
  const ViewUsers({Key? key, required this.userId}) : super(key: key);

  @override
  _ViewUsersState createState() => _ViewUsersState();
}

class _ViewUsersState extends State<ViewUsers> {
  List<dynamic> users = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchUsers();
  }
  String baseUrl="";
  Future<void> fetchUsers() async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      baseUrl = sh.getString('url') ?? ''; // Your server URL
      String lid = sh.getString('lid') ?? ''; // Your server URL
      String url = '$baseUrl/view_users/'+lid;

      var response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        var jsonData = json.decode(response.body);
        setState(() {
          users = jsonData['users'];
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
        });
        print("Failed to load users");
      }
    } catch (e) {
      print("Error fetching users: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("View Other Users"),
        backgroundColor: Colors.black,
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : users.isEmpty
          ? Center(child: Text("No users found", style: TextStyle(color: Colors.white)))
          : ListView.builder(
        itemCount: users.length,
        itemBuilder: (context, index) {
          final user = users[index];
          return GestureDetector(
              onTap: () async {
                final pref = await SharedPreferences.getInstance();
                // String lid = pref.getString("lid").toString();

                pref.setString("toid", user['id'].toString());

                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => MyChatPage()),
                );
              },
              child:
              Card(
                margin: EdgeInsets.all(8),
                color: Colors.grey[900],
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.white,
                    backgroundImage: user['img'] != null && user['img'] != ''
                        ? NetworkImage( baseUrl+user['img']) // Load from network if available
                        : AssetImage('assets/default_user.png') as ImageProvider, // Default user icon
                  ),
                  // {'id': 6, 'name': 'Danish', 'img': '/media/1000010432.jpg
                  title: Text(user['name'], style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                ),
              ));
        },
      ),
    );
  }
}
