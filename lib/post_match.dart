import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class MatchRegistrationPage extends StatefulWidget {
  @override
  _MatchRegistrationPageState createState() => _MatchRegistrationPageState();
}

class _MatchRegistrationPageState extends State<MatchRegistrationPage> {
  final TextEditingController matchController = TextEditingController();
  final TextEditingController typeController = TextEditingController();
  final TextEditingController playersController = TextEditingController();
  final TextEditingController detailsController = TextEditingController();

  List<Map<String, dynamic>> turfs = [];
  String? selectedTurfId;
  DateTime? selectedDate;
  TimeOfDay? selectedTime;
  final int userId = 1;  // Replace with actual User ID

  bool isLoading = false;
  bool isFormValid = true;

  @override
  void initState() {
    super.initState();
    fetchTurfs();
  }

  Future<void> fetchTurfs() async {
    SharedPreferences sh = await SharedPreferences.getInstance();
    String urls = sh.getString('url') ?? '';
    String lid = sh.getString('lid') ?? '';
    String url1 = '$urls/get_turfs';

    final url = Uri.parse(url1);
    final response = await http.get(url);

    if (response.statusCode == 200) {
      setState(() {
        turfs = List<Map<String, dynamic>>.from(jsonDecode(response.body));
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to load turfs")),
      );
    }
  }

  // Validate form fields
  bool validateForm() {
    setState(() {
      isFormValid = true; // Assume form is valid
    });

    if (matchController.text.isEmpty ||
        selectedTurfId == null ||
        typeController.text.isEmpty ||
        selectedDate == null ||
        selectedTime == null ||
        playersController.text.isEmpty ||
        detailsController.text.isEmpty) {
      setState(() {
        isFormValid = false;
      });
      return false;
    }
    return true;
  }

  Future<void> registerMatch() async {
    if (!validateForm()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please fill in all the required fields")),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    SharedPreferences sh = await SharedPreferences.getInstance();
    String urls = sh.getString('url') ?? '';
    String lid = sh.getString('lid') ?? '';
    String url1 = '$urls/register_match';

    final url = Uri.parse(url1);
    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "match": matchController.text,
        "turf_id": selectedTurfId,
        "user_id": lid,
        "type": typeController.text,
        "date": "${selectedDate!.year}-${selectedDate!.month.toString().padLeft(2, '0')}-${selectedDate!.day.toString().padLeft(2, '0')} ${selectedTime!.hour.toString().padLeft(2, '0')}:${selectedTime!.minute.toString().padLeft(2, '0')}",
        "no_of_players": int.parse(playersController.text),
        "details": detailsController.text,
      }),
    );

    setState(() {
      isLoading = false;
    });

    if (response.statusCode == 201) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Match Registered Successfully!")),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to register match: ${jsonDecode(response.body)['error']}")),
      );
    }
  }

  // Function to pick a date
  Future<void> pickDate(BuildContext context) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  // Function to pick a time
  Future<void> pickTime(BuildContext context) async {
    TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: selectedTime ?? TimeOfDay.now(),
    );

    if (picked != null) {
      setState(() {
        selectedTime = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Register Match"),
        backgroundColor: Colors.red,
      ),
      resizeToAvoidBottomInset: true,  // Ensure layout adapts to keyboard visibility
      body: SingleChildScrollView(  // Wrap the entire form in a scroll view to avoid overflow
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Column(
            children: [
              TextField(
                controller: matchController,
                decoration: InputDecoration(
                  labelText: "Match Name",
                  errorText: !isFormValid && matchController.text.isEmpty ? "Match name is required" : null,
                ),
              ),
              DropdownButtonFormField<String>(
                value: selectedTurfId,
                items: turfs.map((turf) {
                  return DropdownMenuItem(
                    value: turf['id'].toString(),
                    child: Text(turf['Name']),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedTurfId = value;
                  });
                },
                decoration: InputDecoration(
                  labelText: "Select Turf",
                  errorText: !isFormValid && selectedTurfId == null ? "Turf selection is required" : null,
                ),
              ),
              TextField(
                controller: typeController,
                decoration: InputDecoration(
                  labelText: "Match Type (e.g., Football, Cricket)",
                  errorText: !isFormValid && typeController.text.isEmpty ? "Match type is required" : null,
                ),
              ),
              GestureDetector(
                onTap: () => pickDate(context),
                child: AbsorbPointer(
                  child: TextField(
                    controller: TextEditingController(
                      text: selectedDate != null
                          ? "${selectedDate!.year}-${selectedDate!.month}-${selectedDate!.day}"
                          : "",
                    ),
                    decoration: InputDecoration(
                      labelText: "Select Date",
                      errorText: !isFormValid && selectedDate == null ? "Date is required" : null,
                    ),
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => pickTime(context),
                child: AbsorbPointer(
                  child: TextField(
                    controller: TextEditingController(
                      text: selectedTime != null
                          ? "${selectedTime!.hour.toString().padLeft(2, '0')}:${selectedTime!.minute.toString().padLeft(2, '0')}"
                          : "",
                    ),
                    decoration: InputDecoration(
                      labelText: "Select Time",
                      errorText: !isFormValid && selectedTime == null ? "Time is required" : null,
                    ),
                  ),
                ),
              ),
              TextField(
                controller: playersController,
                decoration: InputDecoration(
                  labelText: "Number of Players",
                  errorText: !isFormValid && playersController.text.isEmpty ? "Number of players is required" : null,
                ),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: detailsController,
                decoration: InputDecoration(
                  labelText: "Details",
                  errorText: !isFormValid && detailsController.text.isEmpty ? "Details are required" : null,
                ),
                maxLines: 3,
              ),
              SizedBox(height: 20),
              isLoading
                  ? CircularProgressIndicator()
                  : ElevatedButton(
                onPressed: registerMatch,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                ),
                child: Text("Register Match", style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
