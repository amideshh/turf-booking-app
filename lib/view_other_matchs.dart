import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:turf/post_match.dart';

class MatchesOtherView extends StatefulWidget {
  @override
  _MatchesOtherViewState createState() => _MatchesOtherViewState();
}

class _MatchesOtherViewState extends State<MatchesOtherView> {
  List<dynamic> matches = [];
  bool isLoading = true;
  bool hasError = false;

  @override
  void initState() {
    super.initState();
    fetchMatches();
  }

  Future<void> fetchMatches() async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String urls = sh.getString('url') ?? '';
      String lid = sh.getString('lid') ?? '';
      String url = '$urls';
      final requestUrl = Uri.parse(url + '/other_matches/' + lid);
      print("Request URL: $requestUrl");
      print("lid: $lid");
      final response = await http.get(requestUrl);
      print('Response status code: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final decodedBody = json.decode(response.body);
        print("Decoded body: $decodedBody");
        setState(() {
          matches = decodedBody.map((match) {
            // Combine date and time here
            String combinedDateTime = "${match['date']} ${match['time']}";
            return {
              ...match,
              'combinedDateTime': combinedDateTime, // Add the combined DateTime
            };
          }).where((match) => !isMatchOver(match['combinedDateTime'])).toList();

          matches.sort((a, b) => DateTime.parse(a['combinedDateTime']).compareTo(DateTime.parse(b['combinedDateTime']))); //sort by combined DateTime.

          print("Filtered and sorted matches: $matches");
          isLoading = false;
        });
      } else {
        setState(() {
          hasError = true;
          isLoading = false;
          print('HTTP Error: ${response.statusCode}');
        });
      }
    } catch (e) {
      setState(() {
        hasError = true;
        isLoading = false;
        print('Exception during fetch: $e');
      });
    }
  }

  bool isMatchOver(String combinedDateTime) {
    DateTime currentDate = DateTime.now();
    DateTime matchDateTime = DateTime.parse(combinedDateTime);
    print("Combined DateTime: $combinedDateTime, Current DateTime: $currentDate");
    bool isOver = matchDateTime.isBefore(currentDate);
    print("Is match over: $isOver");
    return isOver;
  }

  Future<void> sendBookingDetailsToServer(int bookingId, String bookingDetails) async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String urls = sh.getString('url') ?? '';
      String lid = sh.getString('lid') ?? '';
      String url = '$urls/save_booking_details'; // Your Django endpoint to save data

      var response = await http.post(Uri.parse(url), body: {
        'booking_id': bookingId.toString(),
        'booking_details': bookingDetails,
        'num_players': '1',  // Fixed number of players as '1'
        'lid': lid,
      });

      if (response.statusCode == 200) {
        var jsonData = json.decode(response.body);
        if (jsonData['status'] == 'ok') {
          print("Booking details saved successfully");
          // After successfully saving booking details, refresh the matches list
          await _refreshMatches();  // Refresh matches after booking
        } else {
          print("Failed to save booking details");
        }
      }
    } catch (e) {
      print("Error sending booking details: $e");
    }
  }

  Future<void> showBookingDialog(int bookingId) async {
    TextEditingController detailsController = TextEditingController();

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
                // Number of players is fixed to '1' and doesn't need an editable field
                TextField(
                  controller: TextEditingController(text: '1'),
                  decoration: const InputDecoration(
                    hintText: 'Number of players (Fixed to 1)',
                    hintStyle: TextStyle(color: Colors.white70),
                    filled: true,
                    fillColor: Colors.grey,
                  ),
                  enabled: false,  // Make the TextField non-editable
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

                if (bookingDetails.isNotEmpty) {
                  await sendBookingDetailsToServer(bookingId, bookingDetails);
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

  // Refresh function to reload matches data
  Future<void> _refreshMatches() async {
    setState(() {
      isLoading = true;
      hasError = false;
    });
    await fetchMatches();

    // Check backend data and clear shared preferences if needed
    SharedPreferences prefs = await SharedPreferences.getInstance();
    for (var match in matches) {
      bool booked = await _checkBackendForBooking(match['id']); //new function created.
      if (!booked) {
        prefs.remove('booked_match_${match['id']}');
        print('Removed stale booked_match_${match['id']}');
      }
    }
  }

  Future<bool> _checkBackendForBooking(int matchId) async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String urls = sh.getString('url') ?? '';
      String lid = sh.getString('lid') ?? '';
      String url = '$urls/check_booking/$matchId/$lid'; //create new endpoint in django.

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['booked'] ?? false;
      } else {
        print('Error checking booking: ${response.statusCode}');
        return false; // Assume not booked on error
      }
    } catch (e) {
      print('Error checking booking: $e');
      return false; // Assume not booked on error
    }
  }

  // Function to check if the user has already booked a match
  Future<bool> _hasUserBookedMatch(int matchId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? bookedMatch = prefs.getString('booked_match_$matchId');
    print('Checking booked_match_$matchId: $bookedMatch');
    return bookedMatch != null && bookedMatch == 'true';
  }

  // Function to mark the match as booked
  Future<void> _markMatchAsBooked(int matchId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString('booked_match_$matchId', 'true');
  }

  Future<void> cancelBooking(int bookingId) async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String urls = sh.getString('url') ?? '';
      String lid = sh.getString('lid') ?? '';
      String url = '$urls/cancel_booking';

      print('Attempting to cancel booking: bookingId=$bookingId, lid=$lid');

      var response = await http.post(Uri.parse(url), body: {
        'booking_id': bookingId.toString(),
        'lid': lid,
      });

      print('Cancel booking response: ${response.statusCode}, body=${response.body}');

      if (response.statusCode == 200) {
        var jsonData = json.decode(response.body);
        if (jsonData['status'] == 'ok') {
          print("Booking cancelled successfully");
          await _refreshMatches();
          SharedPreferences prefs = await SharedPreferences.getInstance();
          prefs.remove('booked_match_$bookingId');
          print('removed booked_match_$bookingId from shared preferences');
          setState(() {});
        } else {
          print("Failed to cancel booking: ${jsonData['message']}");
        }
      } else {
        print('Failed to cancel booking: HTTP status ${response.statusCode}');
      }
    } catch (e) {
      print("Error cancelling booking: $e");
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
          : RefreshIndicator(
        onRefresh: _refreshMatches,
        child: ListView.builder(
          itemCount: matches.length,
          itemBuilder: (context, index) {
            var match = matches[index];
            return Card(
              color: Colors.grey[900],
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
                        Text("Match Starts at: ${match['time']}", style: const TextStyle(color: Colors.white70)),

                    // Check if the match is full
                    if (match['remaining_spots'].toString() == "0")
                      const Text(
                        "Match is full",
                        style: TextStyle(color: Colors.red),
                      )
                    // If the match is not full, and user hasn't already booked, allow request
                    else if (match['remaining_spots'].toString() != "0")
                      FutureBuilder<bool>(
                        future: _hasUserBookedMatch(match['id']),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return const CircularProgressIndicator();
                          } else if (snapshot.hasError) {
                            return const Text("Error");
                          } else if (snapshot.data == true) {
                            return Column(
                              children: [
                                const Text("You have already booked this match", style: TextStyle(color: Colors.green)),
                                ElevatedButton(
                                  onPressed: () async {
                                    cancelBooking(match['id']);
                                  },
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                                  child: const Text("Cancel Booking"),
                                )
                              ],
                            );
                          } else {
                            return ElevatedButton(
                              onPressed: () async {
                                await _markMatchAsBooked(match['id']);
                                SharedPreferences sh = await SharedPreferences.getInstance();
                                sh.setString("mid", match['id'].toString());
                                showBookingDialog(match['id']);
                              },
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                              child: const Text("Send Request"),
                            );
                          }
                        },
                      ),
                  ],
                ),
                trailing: const Icon(Icons.sports_soccer, color: Colors.white), // White icon for contrast
              ),
            );
          },
        ),
      ),
      backgroundColor: Colors.black, // Overall black background
    );
  }
}
