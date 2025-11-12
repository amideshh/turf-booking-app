import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:turf/userpayment.dart';

class ViewMoreScreen extends StatefulWidget {
  final int turfId;

  const ViewMoreScreen({super.key, required this.turfId});

  @override
  State<ViewMoreScreen> createState() => _ViewMoreScreenState();
}

class _ViewMoreScreenState extends State<ViewMoreScreen> {
  bool isLoading = true;
  List facilities = [];
  List slots = [];
  String error = '';
  String? url; // Store URL globally

  @override
  void initState() {
    super.initState();
    fetchTurfDetails();
  }

  Future<void> fetchTurfDetails() async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      url = sh.getString('url'); // Save URL for later use
      if (url == null || url!.isEmpty) {
        setState(() {
          error = 'Server URL not found';
          isLoading = false;
        });
        return;
      }

      final Uri uri = Uri.parse('$url/view_turf_rate_and_facility');
      final response = await http.post(uri, body: {
        'turf_id': widget.turfId.toString(),
      });

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        if (result['status'] == 'ok') {
          setState(() {
            facilities = result['facilities'] ?? [];
            slots = result['slots'] ?? [];
            isLoading = false;
          });
        } else {
          setState(() {
            error = 'No details found';
            isLoading = false;
          });
        }
      } else {
        setState(() {
          error = 'Network error';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        error = 'Error: ${e.toString()}';
        isLoading = false;
      });
    }
  }

  void bookSlot(int slotId) async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String? userId = sh.getString('lid');

      if (url == null || userId == null) {
        Fluttertoast.showToast(msg: 'Missing server URL or user ID');
        return;
      }

      final response = await http.post(Uri.parse('$url/book_slot'), body: {
        'slot_id': slotId.toString(),
        'user_id': userId,
      });

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        Fluttertoast.showToast(msg: result['status'] == 'ok' ? 'Slot booked successfully' : result['message']);
        String bid = result['bid'].toString();
        if (bid != "na") {
          sh.setString("bid", bid);
          sh.setString("amt", result['p'].toString());
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => UserPaymentScreen()),
          );
        }
      } else {
        Fluttertoast.showToast(msg: 'Network error');
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Error: ${e.toString()}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Turf Details"),
        backgroundColor: Colors.black,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {},
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : error.isNotEmpty
          ? Center(child: Text(error, style: const TextStyle(color: Colors.red)))
          : ListView(
        padding: const EdgeInsets.all(10),
        children: [
          const Text(
            "Facilities",
            style: TextStyle(
                fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          ...facilities.map((facility) => Card(
            color: Colors.grey[900],
            child: Column(
              children: [
                (facility['image'] != null && facility['image'].isNotEmpty && url != null)
                    ? Image.network(
                  '$url/media/${facility['image']}',
                  height: 150,
                  width: double.infinity,
                  fit: BoxFit.cover,
                )
                    : Image.asset(
                  'assets/default_facility.png',
                  height: 150,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
                ListTile(
                  title: Text(
                    facility['Facility'] ?? 'Unknown Facility',
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    facility['Details'] ?? 'No details available',
                    style: const TextStyle(color: Colors.white70),
                  ),
                ),
              ],
            ),
          )),
          const SizedBox(height: 20),
          const Text(
            "Available Slots",
            style: TextStyle(
                fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          ...slots.map((slot) => Card(
            color: Colors.grey[900],
            child: ListTile(
              title: Text(
                "${slot['From_time']} - ${slot['To_time']}",
                style: const TextStyle(color: Colors.white),
              ),
              subtitle: Text(
                "Price: ₹${slot['Price']}",
                style: const TextStyle(color: Colors.white70),
              ),
              trailing: ElevatedButton(
                onPressed: () => bookSlot(slot['id']),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Book',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          )),
        ],
      ),
      backgroundColor: Colors.black,
    );
  }
}
