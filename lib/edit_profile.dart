import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:turf/user_view_prof_new.dart';

void main() {
  runApp(const EditPickupHome());
}

class EditPickupHome extends StatelessWidget {
  const EditPickupHome({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MySignup',
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: Colors.redAccent,
        backgroundColor: Colors.black,
        scaffoldBackgroundColor: Colors.black,
        appBarTheme: AppBarTheme(
          color: Colors.black,
          titleTextStyle: TextStyle(color: Colors.white),
        ),
        buttonTheme: ButtonThemeData(
          buttonColor: Colors.redAccent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        textTheme: TextTheme(
          bodyText1: TextStyle(color: Colors.white),
          bodyText2: TextStyle(color: Colors.white),
          headline6: TextStyle(color: Colors.white),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.black45,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          labelStyle: TextStyle(color: Colors.black),
          hintStyle: TextStyle(color: Colors.grey),
        ),
        iconTheme: IconThemeData(color: Colors.redAccent),
      ),
      home: const edit_profile(title: 'Worker '),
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
  @override
  void initState() {
    super.initState();
    senddata();
  }

  TextEditingController nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController placeController = TextEditingController();
  TextEditingController pinController = TextEditingController();

  String? _nameError;
  String? _emailError;
  String? _phoneError;
  String? _placeError;
  String? _pinError;

  File? _selectedImage;
  String photo_ = ''; // to hold the existing image URL

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.black,
          title: Text(widget.title),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (_selectedImage != null || photo_.isNotEmpty) ...{
                  InkWell(
                    child: _selectedImage != null
                        ? Image.file(
                      _selectedImage!,
                      height: 200,
                      width: 200,
                      fit: BoxFit.cover,
                    )
                        : Image.network(
                      photo_,
                      height: 200,
                      width: 200,
                      fit: BoxFit.cover,
                    ),
                    onTap: _checkPermissionAndChooseImage,
                  ),
                } else ...{
                  InkWell(
                    onTap: _checkPermissionAndChooseImage,
                    child: Column(
                      children: [
                        Image.network(
                          photo_,
                          height: 200,
                          width: 200,
                          fit: BoxFit.cover,
                        ),
                        const SizedBox(height: 8.0),
                        Text(
                          'Select Image',
                          style: TextStyle(color: Colors.redAccent),
                        ),
                      ],
                    ),
                  ),
                },

                const SizedBox(height: 16.0),

                _buildTextField(
                  controller: nameController,
                  label: "Name",
                  icon: Icons.person,
                  errorText: _nameError,
                ),
                const SizedBox(height: 12.0),

                _buildTextField(
                  controller: emailController,
                  label: "Email",
                  icon: Icons.email,
                  keyboardType: TextInputType.emailAddress,
                  errorText: _emailError,
                ),
                const SizedBox(height: 12.0),

                _buildTextField(
                  controller: phoneController,
                  label: "Phone",
                  icon: Icons.phone,
                  keyboardType: TextInputType.phone,
                  errorText: _phoneError,
                ),
                const SizedBox(height: 12.0),

                _buildTextField(
                  controller: placeController,
                  label: "Place",
                  icon: Icons.location_city,
                  errorText: _placeError,
                ),
                const SizedBox(height: 12.0),

                _buildTextField(
                  controller: pinController,
                  label: "Pincode",
                  icon: Icons.pin_drop,
                  keyboardType: TextInputType.number,
                  errorText: _pinError,
                ),
                const SizedBox(height: 24.0),

                ElevatedButton(
                  onPressed: _send_data,
                  child: const Text("Update"),
                  style: ElevatedButton.styleFrom(
                    minimumSize: Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    primary: Colors.redAccent,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? errorText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          keyboardType: keyboardType ?? TextInputType.text,
          decoration: InputDecoration(
            prefixIcon: Icon(icon),
            labelText: label,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.0),
            ),
            errorText: errorText,
          ),
        ),
        if (errorText != null && errorText.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4.0),
            child: Text(
              errorText,
              style: TextStyle(color: Colors.red, fontSize: 12),
            ),
          ),
      ],
    );
  }

  void _send_data() async {
    setState(() {
      _nameError = _emailError = _phoneError = _placeError = _pinError = null;
    });

    String name = nameController.text;
    String phone = phoneController.text;
    String email = emailController.text;
    String place = placeController.text;
    String pin = pinController.text;

    bool isValid = true;

    // Name validation
    if (name.isEmpty) {
      setState(() {
        _nameError = 'Name cannot be empty';
      });
      isValid = false;
    }

    // Email validation
    if (email.isEmpty || !RegExp(r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$").hasMatch(email)) {
      setState(() {
        _emailError = 'Please enter a valid email';
      });
      isValid = false;
    }

    // Phone validation
    if (phone.isEmpty || phone.length != 10 || !RegExp(r"^[0-9]+$").hasMatch(phone)) {
      setState(() {
        _phoneError = 'Please enter a valid 10-digit phone number';
      });
      isValid = false;
    }

    // Place validation
    if (place.isEmpty) {
      setState(() {
        _placeError = 'Place cannot be empty';
      });
      isValid = false;
    }

    // Pincode validation
    if (pin.isEmpty || pin.length != 6 || !RegExp(r"^[0-9]+$").hasMatch(pin)) {
      setState(() {
        _pinError = 'Please enter a valid 6-digit pincode';
      });
      isValid = false;
    }

    // Image validation: Proceed if an image already exists or new image is selected
    if (_selectedImage == null && photo_.isEmpty) {
      Fluttertoast.showToast(msg: 'Please select a profile image');
      isValid = false;
    }

    if (isValid) {
      // Proceed to send data if everything is valid
      _send_data_to_server();
    }
  }

  Future<void> _send_data_to_server() async {
    String name = nameController.text;
    String phone = phoneController.text;
    String email = emailController.text;
    String place = placeController.text;
    String pin = pinController.text;

    SharedPreferences sh = await SharedPreferences.getInstance();
    String url = sh.getString('url').toString();
    String lid = sh.getString('lid').toString();

    final urls = Uri.parse(url + '/user_edit_profile');

    try {
      var request = http.MultipartRequest('POST', urls);
      request.fields['lid'] = lid;
      request.fields['name'] = name;
      request.fields['place'] = place;
      request.fields['phone'] = phone;
      request.fields['email'] = email;
      request.fields['pin'] = pin;

      if (_selectedImage != null) {
        request.files.add(await http.MultipartFile.fromPath(
            'image', _selectedImage!.path));
      }

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        String status = jsonDecode(response.body)['status'];
        if (status == 'ok') {
          Fluttertoast.showToast(msg: 'Update Successful');
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => user_profile(title: '',),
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

  Future<void> _checkPermissionAndChooseImage() async {
    final PermissionStatus status = await Permission.mediaLibrary.request();
    if (status.isGranted) {
      _chooseAndUploadImage();
    } else {
      showDialog(
        context: context,
        builder: (BuildContext context) => AlertDialog(
          title: const Text('Permission Denied'),
          content: const Text(
            'Please go to app settings and grant permission to choose an image.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  void senddata() async {
    SharedPreferences sh = await SharedPreferences.getInstance();
    String url = sh.getString('url').toString();
    String lid = sh.getString('lid').toString();
    final urls = Uri.parse(url + "/user_view_profile");
    try {
      final response = await http.post(urls, body: {'lid': lid});

      if (response.statusCode == 200) {
        String status = jsonDecode(response.body)['status'];
        if (status == 'ok') {
          setState(() {
            emailController.text = jsonDecode(response.body)['Email'];
            nameController.text = jsonDecode(response.body)['Name'];
            phoneController.text = jsonDecode(response.body)['Phone_no'];
            placeController.text = jsonDecode(response.body)['Place'];
            pinController.text = jsonDecode(response.body)['Pincode'];
            photo_ = sh.getString("imgurl").toString() +
                jsonDecode(response.body)['Image'];
          });
        } else {
          Fluttertoast.showToast(msg: 'Not Found');
        }
      } else {
        Fluttertoast.showToast(msg: 'Network Error');
      }
    } catch (e) {
      Fluttertoast.showToast(msg: e.toString());
    }
  }
}
