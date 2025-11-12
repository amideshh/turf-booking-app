import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:turf/login.dart';
import 'package:turf/user_view_prof_new.dart';

void main() {
  runApp(const regPickupHome());
}

class regPickupHome extends StatelessWidget {
  const regPickupHome({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MySignup',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const edit_profile(title: 'Field Fix '),
    );
  }
}

class edit_profile extends StatefulWidget {
  const edit_profile({super.key, required this.title});

  final String title;

  @override
  State<edit_profile> createState() => _edit_profileState();
}

class _edit_profileState extends State<edit_profile> {
  TextEditingController nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController placeController = TextEditingController();
  TextEditingController pinController = TextEditingController();

  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  String? _errorMessage;

  File? _selectedImage;

  // Function to validate the input fields
  void _validateAndSubmit() {
    setState(() {
      _errorMessage = null;
    });

    String name = nameController.text;
    String phone = phoneController.text;
    String email = emailController.text;
    String place = placeController.text;
    String pin = pinController.text;
    String uname = _usernameController.text;
    String pwd = _passwordController.text;

    // Name validation
    if (name.isEmpty) {
      setState(() {
        _errorMessage = 'Name cannot be empty.';
      });
      return;
    }

    // Email validation
    if (email.isEmpty || !RegExp(r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$").hasMatch(email)) {
      setState(() {
        _errorMessage = 'Please enter a valid email.';
      });
      return;
    }

    // Phone validation (Assuming 10-digit phone number for example)
    if (phone.isEmpty || phone.length != 10 || !RegExp(r"^[0-9]+$").hasMatch(phone)) {
      setState(() {
        _errorMessage = 'Please enter a valid 10-digit phone number.';
      });
      return;
    }

    // Pincode validation (Assuming 6-digit pincode for India)
    if (pin.isEmpty || pin.length != 6 || !RegExp(r"^[0-9]+$").hasMatch(pin)) {
      setState(() {
        _errorMessage = 'Please enter a valid pincode.';
      });
      return;
    }

    // Password validation (minimum 6 characters with at least 1 letter and 1 number)
    if (pwd.isEmpty || pwd.length < 6 || !RegExp(r'^(?=.*[A-Za-z])(?=.*\d)[A-Za-z\d]{6,}$').hasMatch(pwd)) {
      setState(() {
        _errorMessage = 'Password must be at least 6 characters, and contain both letters and numbers.';
      });
      return;
    }

    // Check if image is selected
    if (_selectedImage == null) {
      setState(() {
        _errorMessage = 'Please select a profile image.';
      });
      return;
    }

    // If validation passed, send the data
    _send_data();
  }

  void _send_data() async {
    String name = nameController.text;
    String phone = phoneController.text;
    String email = emailController.text;
    String place = placeController.text;
    String pin = pinController.text;
    String uname = _usernameController.text;
    String pwd = _passwordController.text;

    SharedPreferences sh = await SharedPreferences.getInstance();
    String url = sh.getString('url').toString();

    final urls = Uri.parse(url + '/user_reg_profile');

    try {
      var request = http.MultipartRequest('POST', urls);

      request.fields['name'] = name;
      request.fields['place'] = place;
      request.fields['phone'] = phone;
      request.fields['email'] = email;
      request.fields['pin'] = pin;
      request.fields['uname'] = uname;
      request.fields['pwd'] = pwd;

      // Attach the image file if selected
      request.files.add(await http.MultipartFile.fromPath('image', _selectedImage!.path));

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        String status = jsonDecode(response.body)['status'];
        if (status == 'ok') {
          Fluttertoast.showToast(msg: 'Update Successful');
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => LoginPage(),
            ),
          );
        } else {
          Fluttertoast.showToast(msg: 'Update Failed');
        }
      } else {
        Fluttertoast.showToast(msg: 'Network Error');
      }
    } catch (e) {
      Fluttertoast.showToast(msg: e.toString());
    }
  }

  Future<void> _chooseAndUploadImage() async {
    final picker = ImagePicker();
    final pickedImage = await picker.pickImage(source: ImageSource.gallery);

    if (pickedImage != null) {
      setState(() {
        _selectedImage = File(pickedImage.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.orange,
          title: Text(widget.title),
        ),
        body: SingleChildScrollView(
          child: Column(
            children: <Widget>[
              if (_selectedImage != null) ...{
                InkWell(
                  child: CircleAvatar(
                    radius: 100, // Size of the image
                    backgroundImage: FileImage(_selectedImage!),
                  ),
                  onTap: _chooseAndUploadImage,
                ),
              } else ...{
                InkWell(
                  onTap: _chooseAndUploadImage,
                  child: CircleAvatar(
                    radius: 100,
                    backgroundColor: Colors.grey[200],
                    child: Icon(
                      Icons.person,
                      size: 60,
                      color: Colors.grey[600],
                    ),
                  ),
                ),
              },

              Padding(
                padding: const EdgeInsets.all(8),
                child: TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'Name',
                    hintText: 'Enter your full name',
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: TextField(
                  keyboardType: TextInputType.emailAddress,
                  controller: emailController,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'Email',
                    hintText: 'Enter a valid email address',
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: TextField(
                  keyboardType: TextInputType.phone,
                  controller: phoneController,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'Phone',
                    hintText: 'Enter your 10-digit phone number',
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: TextField(
                  controller: placeController,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'Place',
                    hintText: 'Enter your place of residence',
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: TextField(
                  keyboardType: TextInputType.number,
                  controller: pinController,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'Pincode',
                    hintText: 'Enter your 6-digit pincode',
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: TextField(
                  obscureText: true,
                  controller: _passwordController,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'Password',
                    hintText: 'Password must be at least 6 characters long and contain both letters and numbers',
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: _validateAndSubmit,
                child: Text("Register"),
              ),
              if (_errorMessage != null) ...{
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    _errorMessage!,
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              },
            ],
          ),
        ),
      ),
    );
  }
}
