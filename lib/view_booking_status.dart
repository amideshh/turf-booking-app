import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:turf/view_sports_items.dart';
import 'package:turf/usercomplaint.dart';
import 'package:turf/Report.dart';

class ViewBookingStatus extends StatefulWidget {
  const ViewBookingStatus({super.key});

  @override
  State<ViewBookingStatus> createState() => _ViewBookingStatusState();
}

class _ViewBookingStatusState extends State<ViewBookingStatus> {
  List<Map<String, dynamic>> bookings = [];
  List<Map<String, dynamic>> filteredBookings = [];
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchBookings();
  }

  Future<void> fetchBookings() async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String urls = sh.getString('url') ?? '';
      String lid = sh.getString('lid') ?? '';  // Fetch the user ID from shared preferences
      String url = '$urls/view_booking_status';
      var response = await http.post(Uri.parse(url), body: {'lid': lid});

      if (response.statusCode == 200) {
        var jsonData = json.decode(response.body);
        if (jsonData['status'] == 'ok') {
          setState(() {
            bookings = List<Map<String, dynamic>>.from(jsonData['a']);
            filteredBookings = bookings;
          });
          print(bookings);
        }
      }
    } catch (e) {
      print("Error fetching bookings: $e");
    }
  }

  Future<void> cancelBooking(int bookingId) async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String urls = sh.getString('url') ?? '';
      String url = '$urls/cancel_booking';

      var response = await http.post(Uri.parse(url), body: {'booking_id': bookingId.toString()});

      if (response.statusCode == 200) {
        var jsonData = json.decode(response.body);
        if (jsonData['status'] == 'ok') {
          setState(() {
            bookings.removeWhere((booking) => booking['id'] == bookingId);
            filteredBookings = List.from(bookings);
          });
        }
      }
    } catch (e) {
      print("Error canceling booking: $e");
    }
  }

  void filterBookings(String query) {
    setState(() {
      filteredBookings = bookings.where((booking) {
        return booking['slot_id'].toLowerCase().contains(query.toLowerCase());
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Status'),
        backgroundColor: Colors.black, // Black app bar
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                  hintText: 'Search by Turf Name...',
                  prefixIcon: const Icon(Icons.search,color: Colors.white),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  filled: true,
                  fillColor: Colors.black // Dark input field
              ),
              onChanged: filterBookings,
              style: TextStyle(color: Colors.white), // White text
            ),
          ),
          Expanded(
            child: filteredBookings.isEmpty
                ? const Center(child: Text("No bookings found", style: TextStyle(color: Colors.white)))
                : ListView.builder(
              itemCount: filteredBookings.length,
              itemBuilder: (context, index) {
                var booking = filteredBookings[index];
                return Card(
                  color: Colors.grey[900], // Dark card background
                  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    title: Text(
                      booking['slot_id'],
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('From: ${booking['slot_from_time']}',
                            style: const TextStyle(color: Colors.white70)),
                        Text('To: ${booking['slot_to_time']}',
                            style: const TextStyle(color: Colors.white70)),
                        Text('Date: ${booking['date']}',
                            style: const TextStyle(color: Colors.white70)),
                        Text('Status: ${booking['status']}',
                            style: const TextStyle(color: Colors.white70)),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            IconButton(
                              onPressed: () => cancelBooking(booking['id']),
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                              icon: const Icon(Icons.delete, color: Colors.white),
                            ),
                            ElevatedButton(
                              onPressed: () async {
                                SharedPreferences shh = await SharedPreferences.getInstance();
                                shh.setString("bid", booking['id'].toString());
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) => SportsItemsView()),
                                );
                              },
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                              child: const Text("Sports Equipment"),
                            ),
                            IconButton(
                              onPressed: () async {
                                SharedPreferences sh = await SharedPreferences.getInstance();
                                String? userId = sh.getString('lid');
                                String? turfId = booking['id'].toString();

                                if (userId == null || turfId.isEmpty) {
                                  print("Error: User ID or Turf ID is missing!");
                                  return;
                                }

                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => UserSendComplaint(turfId: turfId),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                              icon: const Icon(Icons.edit, color: Colors.white),
                            ),
                            IconButton(
                              onPressed: () async {
                                SharedPreferences sh = await SharedPreferences.getInstance();
                                String? userId = sh.getString('lid') ?? 'Unknown User';
                                String? turfId = booking['sid'].toString();
                                print(turfId);
                                print(userId);
                                if (userId == null || turfId == null || turfId.isEmpty) {
                                  print("Error: User ID or Turf ID is missing!");
                                  return;
                                }

                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ReportTurfPage(
                                      userId: int.parse(userId),
                                      slotId: int.parse(turfId), // Pass actual turfId
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.report, color: Colors.white),
                              style: ButtonStyle(
                                backgroundColor: MaterialStateProperty.all(Colors.orange),
                              ),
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
