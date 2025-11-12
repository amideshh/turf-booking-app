import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:turf/userpayment1.dart';

class SportsItemsView extends StatefulWidget {
  @override
  _SportsItemsViewState createState() => _SportsItemsViewState();
}

class _SportsItemsViewState extends State<SportsItemsView> {
  List<dynamic> sportsItems = [];
  bool isLoading = true; // Loading state
  bool hasError = false; // Error state

  @override
  void initState() {
    super.initState();
    fetchSportsItems(); // Fetch sports items on initial load
  }

  // Fetch sports items from the server
  Future<void> fetchSportsItems() async {
    setState(() {
      isLoading = true; // Set loading to true when starting fetch
      hasError = false; // Reset error state
    });

    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String urls = sh.getString('url') ?? '';
      String bid = sh.getString('bid') ?? '';

      if (urls.isEmpty || bid.isEmpty) {
        setState(() {
          hasError = true;
          isLoading = false;
        });
        Fluttertoast.showToast(msg: 'Invalid URL or Booking ID');
        return;
      }

      String url = '$urls/view_sports_items';
      var response = await http.post(Uri.parse(url), body: {'bid': bid});

      if (response.statusCode == 200) {
        var jsonData = json.decode(response.body);
        if (jsonData['status'] == 'ok') {
          setState(() {
            sportsItems = List<Map<String, dynamic>>.from(jsonData['a']);
            isLoading = false;
          });
        } else {
          setState(() {
            hasError = true;
            isLoading = false;
          });
          Fluttertoast.showToast(msg: 'No items found');
        }
      } else {
        setState(() {
          hasError = true;
          isLoading = false;
        });
        Fluttertoast.showToast(msg: 'Failed to fetch sports items');
      }
    } catch (e) {
      setState(() {
        hasError = true;
        isLoading = false;
      });
      Fluttertoast.showToast(msg: 'Error: ${e.toString()}');
    }
  }

  // Book a slot for a selected item
  void bookSlot(int slotId) async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String? userId = sh.getString('lid');
      String url = sh.getString('url').toString();

      if (url == null || userId == null) {
        Fluttertoast.showToast(msg: 'Missing server URL or user ID');
        return;
      }

      final response = await http.post(Uri.parse('$url/book_se'), body: {
        'slot_id': slotId.toString(),
        'user_id': userId,
      });

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        Fluttertoast.showToast(msg: result['status'] == 'ok' ? 'Slot booked successfully' : result['message']);

        String bid = result['bid'].toString();
        if (bid != "na") {
          sh.setString("bidd", bid);
          sh.setString("amt", result['p'].toString());
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => UserPaymentScreen1()),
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
        title: const Text("Sports Items"),
        backgroundColor: Colors.black, // AppBar with black color
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator()) // Loading state
          : hasError
          ? const Center(child: Text('Error fetching data', style: TextStyle(color: Colors.white))) // Error state
          : sportsItems.isEmpty // Check if there are no sports items
          ? const Center(child: Text('No sports items available', style: TextStyle(color: Colors.white))) // Show no items message
          : ListView.builder(
        itemCount: sportsItems.length,
        itemBuilder: (context, index) {
          var item = sportsItems[index];
          return Card(
            color: Colors.grey[900], // Dark card background
            elevation: 3,
            margin: const EdgeInsets.all(10),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              contentPadding: const EdgeInsets.all(10),
              title: Text(
                item['item'],
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Item name: ${item['Item_name']}", style: const TextStyle(color: Colors.white70)),
                  Text("Type: ${item['type']}", style: const TextStyle(color: Colors.white70)),
                  Text("Price: ₹${item['Price']}", style: const TextStyle(color: Colors.white70)),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () => {
                      bookSlot(item['id'])
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                    child: const Text('Book', style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
              trailing: Icon(Icons.sports, color: Colors.white),
            ),
          );
        },
      ),
    );
  }
}
