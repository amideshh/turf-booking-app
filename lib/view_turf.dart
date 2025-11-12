import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:turf/view_more_turf.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

class ViewTurf extends StatefulWidget {
  const ViewTurf({super.key});

  @override
  State<ViewTurf> createState() => _ViewTurfState();
}

class _ViewTurfState extends State<ViewTurf> {
  List<Map<String, dynamic>> turfs = [];
  List<Map<String, dynamic>> filteredTurfs = [];
  TextEditingController searchController = TextEditingController();
  double _rating = 0;
  TextEditingController _feedbackController = TextEditingController();

  void _showReviewDialog(int turfId) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.black,
          title: Text(
            "Submit Your Review",
            style: TextStyle(color: Colors.redAccent),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Star Rating with Border
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white, width: 2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: RatingBar.builder(
                  initialRating: _rating,
                  minRating: 1,
                  itemSize: 40,
                  direction: Axis.horizontal,
                  allowHalfRating: true,
                  itemCount: 5,
                  itemBuilder: (context, _) => Icon(
                    Icons.star_border,
                    color: Colors.amber,
                  ),
                  onRatingUpdate: (rating) {
                    setState(() {
                      _rating = rating;
                    });
                  },
                ),
              ),
              const SizedBox(height: 10),
              // Feedback TextField with Border
              TextField(
                controller: _feedbackController,
                decoration: InputDecoration(
                  hintText: "Enter your feedback",
                  hintStyle: TextStyle(color: Colors.white70),
                  filled: true,
                  fillColor: Colors.black,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.white, width: 1),
                  ),
                ),
                maxLines: 3,
                style: TextStyle(color: Colors.white),
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              child: Text(
                "Cancel",
                style: TextStyle(color: Colors.redAccent),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text(
                "Submit",
                style: TextStyle(color: Colors.redAccent),
              ),
              onPressed: () {
                _submitReview(turfId);
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  // Method to send the review to the server
// Method to submit the review after validation
  Future<void> _submitReview(int turfId) async {
    // Check if rating is given and feedback is not empty
    if (_rating == 0) {
      // If rating is not selected, show a toast or alert
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select a rating!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_feedbackController.text.isEmpty) {
      // If feedback is empty, show a toast or alert
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please provide feedback!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Proceed with the review submission if validation is passed
    SharedPreferences sh = await SharedPreferences.getInstance();
    String urls = sh.getString('url') ?? '';
    String lid = sh.getString('lid') ?? '';
    String url = '$urls/add_review';

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'User': lid,  // Replace with the actual User ID
          'Turf': turfId,
          'Rating': _rating.toInt(),
          'Feedback': _feedbackController.text,
        }),
      );

      if (response.statusCode == 200) {
        // Show success message or move to next screen
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Review submitted successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        print('Review submitted');
      } else {
        print('Failed to submit review');
      }
    } catch (e) {
      print('Error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to submit review. Try again later!'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    fetchTurfs();
  }

  Future<void> fetchTurfs() async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String urls = sh.getString('url') ?? '';
      String url = '$urls/view_turf';
      var response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        var jsonData = json.decode(response.body);
        if (jsonData['status'] == 'ok') {
          setState(() {
            turfs = List<Map<String, dynamic>>.from(jsonData['data']);
            filteredTurfs = turfs;
          });
        }
      }
    } catch (e) {
      print("Error fetching turfs: $e");
    }
  }

  // Updated filterTurfs function to search by both name and place
  void filterTurfs(String query) {
    setState(() {
      filteredTurfs = turfs.where((turf) {
        // Search by Name and Location (Place)
        return turf['Name'].toLowerCase().contains(query.toLowerCase()) ||
            turf['Place'].toLowerCase().contains(query.toLowerCase()) ||
            turf['location'].toLowerCase().contains(query.toLowerCase());
      }).toList();
    });
  }

  void navigateToViewMore(int id) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ViewMoreScreen(turfId: id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Available Turfs'),
        backgroundColor: Colors.black,
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white),  // Set color to white
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: 'Search by name, location, or place...',
                prefixIcon: const Icon(Icons.search, color: Colors.white),  // Set color to white
                filled: true,
                fillColor: Colors.black,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Colors.white, width: 1),
                ),
                hintStyle: TextStyle(color: Colors.white70),
              ),
              style: TextStyle(color: Colors.white),
              onChanged: filterTurfs,  // Call the updated filterTurfs method
            ),
          ),
          Expanded(
            child: filteredTurfs.isEmpty
                ? const Center(child: Text("No turfs found", style: TextStyle(color: Colors.white)))
                : ListView.builder(
              itemCount: filteredTurfs.length,
              itemBuilder: (context, index) {
                var turf = filteredTurfs[index];
                return Card(
                  color: Colors.black,
                  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    title: Text(
                      turf['Name'],
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Place: ${turf['Place']}',
                            style: const TextStyle(color: Colors.white70)),
                        Text('Phone: ${turf['Phone_no']}',
                            style: const TextStyle(color: Colors.white70)),
                        Text('Location: ${turf['location']}',
                            style: const TextStyle(color: Colors.white70)),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            ElevatedButton(
                              onPressed: () => navigateToViewMore(turf['id']),
                              style: ElevatedButton.styleFrom(
                                primary: Colors.red,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text("View More"),
                            ),
                            ElevatedButton(
                              onPressed: () => _showReviewDialog(turf['id']),
                              style: ElevatedButton.styleFrom(
                                primary: Colors.red,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text("Send Review"),
                            ),
                          ],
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
    );
  }
}
