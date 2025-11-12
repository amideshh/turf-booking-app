import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ComplaintPage extends StatefulWidget {
  @override
  _ComplaintPageState createState() => _ComplaintPageState();
}

class _ComplaintPageState extends State<ComplaintPage> {
  List<dynamic> complaints = [];
  TextEditingController complaintController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    fetchComplaints();
  }

  // Fetch complaints from the server
  Future<void> fetchComplaints() async {
    SharedPreferences sh = await SharedPreferences.getInstance();
    String urls = sh.getString('url') ?? '';
    String lid = sh.getString('lid') ?? '';
    String url = '$urls/view_complaint';
    final response = await http.get(Uri.parse(url + '/' + lid));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      setState(() {
        complaints = data['data'];
      });
    } else {
      print("Failed to load complaints");
    }
  }

  // Add a complaint
  Future<void> addComplaint() async {
    if (_formKey.currentState!.validate()) {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String urls = sh.getString('url') ?? '';
      String lid = sh.getString('lid') ?? '';
      String url = '$urls/add_complaint';
      final response = await http.post(
        Uri.parse(url),
        body: {
          'lid': lid,
          'Complaint': complaintController.text,
        },
      );

      if (response.statusCode == 200) {
        fetchComplaints();  // Refresh the list of complaints
        complaintController.clear();  // Clear the input field
        print('Complaint added');
      } else {
        print('Failed to add complaint');
      }
    }
  }

  // Delete a complaint
  Future<void> deleteComplaint(int id) async {
    SharedPreferences sh = await SharedPreferences.getInstance();
    String urls = sh.getString('url') ?? '';
    String lid = sh.getString('lid') ?? '';
    String url = '$urls/delete_complaint';
    final response = await http.get(
      Uri.parse(url + '/$id'),
    );

    if (response.statusCode == 200) {
      fetchComplaints();  // Refresh the list of complaints after deletion
      print('Complaint deleted');
    } else {
      print('Failed to delete complaint');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('App Feedback'),
        backgroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            // Form to add a complaint
            Form(
              key: _formKey, // Assign the GlobalKey to the form
              child: Column(
                children: [
                  // Text field to add a complaint
                  TextFormField(
                    controller: complaintController,
                    decoration: InputDecoration(
                      labelText: 'Enter Your Feedback',
                      labelStyle: const TextStyle(color: Colors.black),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: Colors.white),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: Colors.red),
                      ),
                    ),
                    style: const TextStyle(color: Colors.black),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter a feedback';
                      }
                      return null; // Valid input
                    },
                  ),
                  const SizedBox(height: 10),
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
                      'Add Complaint',
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Displaying list of complaints
            Expanded(
              child: complaints.isEmpty
                  ? const Center(child: Text('No complaints available', style: TextStyle(color: Colors.white)))
                  : ListView.builder(
                itemCount: complaints.length,
                  itemBuilder: (context, index) {
                    var complaint = complaints[index];
                    print('Complaint: ${complaint}');  // Debug print
                    return Card(
                      color: Colors.grey[900],
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(10),
                        title: Text(
                          complaint['Complaint'],
                          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Date: ${complaint['Date']}',
                              style: const TextStyle(color: Colors.white70),
                            ),
                            const SizedBox(height: 5),
                            // Display reply if it exists, or show a default message
                            Text(
                              'Reply: ${complaint['Reply'] ?? "No reply yet"}',
                              style: const TextStyle(color: Colors.lightGreenAccent),
                            ),
                          ],
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => deleteComplaint(complaint['id']),
                        ),
                      ),
                    );
                  }

              ),
            ),
          ],
        ),
      ),
    );
  }
}
