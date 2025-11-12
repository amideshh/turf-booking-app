import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:turf/view_sports_items.dart';

class BonusPoint extends StatefulWidget {
  const BonusPoint({super.key});

  @override
  State<BonusPoint> createState() => _BonusPointState();
}

class _BonusPointState extends State<BonusPoint> {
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
      String lid = sh.getString('lid') ?? '';
      String url = '$urls/view_bp';
      var response = await http.post(Uri.parse(url), body: {'lid': lid});

      if (response.statusCode == 200) {
        var jsonData = json.decode(response.body);
        print(jsonData);
          setState(() {
            bookings = List<Map<String, dynamic>>.from(jsonData);
            filteredBookings = bookings;
          });
          print(bookings);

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
  // 'id': m.id,  # Match ID
  // 'Bonus_point': m.Bonus_point,  # Match Name
  // 'date': m.Payment_history.Date,  # Match Name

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
        backgroundColor: Colors.black,
      ),
      body: Column(
        children: [

          Expanded(
            child: filteredBookings.isEmpty
                ? const Center(child: Text("No bookings found", style: TextStyle(color: Colors.white)))
                : ListView.builder(
              itemCount: filteredBookings.length,
              itemBuilder: (context, index) {
                var booking = filteredBookings[index];
                return Card(
                  color: Colors.grey[900],
                  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    title: Text(
                      booking['date'],
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Point: ${booking['Bonus_point']}',
                            style: const TextStyle(color: Colors.white70)),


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
