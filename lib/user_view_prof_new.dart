import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:turf/home2.dart';
import 'edit_profile.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
        brightness: Brightness.dark, // Dark theme for a premium feel
        scaffoldBackgroundColor: Colors.black87, // Dark background
        textTheme: TextTheme(
          headline6: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
          bodyText1: TextStyle(color: Colors.white),
        ),
      ),
    );
  }
}

class user_profile extends StatefulWidget {
  const user_profile({super.key, required this.title});

  final String title;

  @override
  State<user_profile> createState() => _user_profileState();
}

class _user_profileState extends State<user_profile> {
  @override
  void initState() {
    super.initState();
    senddata();
  }

  String Name = 'Name';
  String Email = 'Email';
  String Phone_no = 'Phone_no';
  String Place = 'Place';
  String Pincode = 'Pincode';
  String Type = 'Type';
  String Image = 'Image';

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        return false;
      },
      child: Scaffold(
        backgroundColor: Colors.grey.shade900, // Dark background for premium feel
        body: SingleChildScrollView(
          child: Stack(
            children: [
              Container(
                margin: EdgeInsets.fromLTRB(16.0, 240.0, 16.0, 16.0),
                child: InkWell(
                  onTap: () {},
                  child: Column(
                    children: [
                      Stack(
                        children: [
                          Container(
                            padding: EdgeInsets.all(16.0),
                            margin: EdgeInsets.only(top: 16.0),
                            decoration: BoxDecoration(
                              color: Colors.black87,
                              borderRadius: BorderRadius.circular(20.0),
                              boxShadow: [BoxShadow(color: Colors.black, blurRadius: 10, spreadRadius: 2)], // Shadow effect
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  margin: const EdgeInsets.only(left: 110.0),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            Name,
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 24,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          SizedBox(height: 40),
                                        ],
                                      ),
                                      Spacer(),
                                      CircleAvatar(
                                        backgroundColor: Colors.redAccent,
                                        child: IconButton(
                                          onPressed: () {
                                            Navigator.push(context, MaterialPageRoute(builder: (context) => edit_profile(title: '',),));
                                          },
                                          icon: Icon(Icons.edit_outlined, color: Colors.white, size: 18),
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            height: 90,
                            width: 90,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20.0),
                              image: DecorationImage(
                                image: NetworkImage(Image),
                                fit: BoxFit.cover,
                              ),
                            ),
                            margin: EdgeInsets.only(left: 20.0),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20.0),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.black87,
                          borderRadius: BorderRadius.circular(20.0),
                          boxShadow: [BoxShadow(color: Colors.black, blurRadius: 10, spreadRadius: 2)], // Shadow effect
                        ),
                        child: Column(
                          children: [
                            ListTile(
                              title: Text("Profile Information", style: TextStyle(color: Colors.white)),
                            ),
                            Divider(color: Colors.white),

                            ListTile(
                              title: Text('Name', style: TextStyle(color: Colors.white)),
                              subtitle: Text(' ${Name} ', style: TextStyle(color: Colors.white)),
                              leading: Icon(Icons.person, color: Colors.white),
                            ),
                            Divider(color: Colors.white),

                            ListTile(
                              title: Text('Email', style: TextStyle(color: Colors.white)),
                              subtitle: Text(' ${Email} ', style: TextStyle(color: Colors.white)),
                              leading: Icon(Icons.mail_outline, color: Colors.white),
                            ),

                            ListTile(
                              title: Text('Phone_no', style: TextStyle(color: Colors.white)),
                              subtitle: Text(' ${Phone_no} ', style: TextStyle(color: Colors.white)),
                              leading: Icon(Icons.phone, color: Colors.white),
                            ),

                            ListTile(
                              title: Text('Place', style: TextStyle(color: Colors.white)),
                              subtitle: Text(' ${Place} ', style: TextStyle(color: Colors.white)),
                              leading: Icon(Icons.location_city, color: Colors.white),
                            ),

                            ListTile(
                              title: Text('Pincode', style: TextStyle(color: Colors.white)),
                              subtitle: Text(' ${Pincode} ', style: TextStyle(color: Colors.white)),
                              leading: Icon(Icons.location_city, color: Colors.white),
                            ),

                            ListTile(
                              title: Text('Type', style: TextStyle(color: Colors.white)),
                              subtitle: Text(' ${Type} ', style: TextStyle(color: Colors.white)),
                              leading: Icon(Icons.phone, color: Colors.white),
                            ),

                            ListTile(
                              title: Text('Image', style: TextStyle(color: Colors.white)),
                              subtitle: Text(' ${Image} ', style: TextStyle(color: Colors.white)),
                              leading: Icon(Icons.image, color: Colors.white),
                            ),

                            SizedBox(height: 10),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 60,
                left: 20,
                child: MaterialButton(
                  minWidth: 0.2,
                  elevation: 0.2,
                  color: Colors.white,
                  child: const Icon(Icons.arrow_back_ios_outlined, color: Colors.indigo),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30.0),
                  ),
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => TurfBookingHomePage()));
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void senddata() async {
    SharedPreferences sh = await SharedPreferences.getInstance();
    String url = sh.getString('url').toString();
    String lid = sh.getString('lid').toString();
    final urls = Uri.parse(url + "/user_view_profile");
    try {
      final response = await http.post(urls, body: {
        'lid': lid,
      });
      if (response.statusCode == 200) {
        String status = jsonDecode(response.body)['status'];
        if (status == 'ok') {
          setState(() {
            Name = jsonDecode(response.body)['Name'].toString();
            Email = jsonDecode(response.body)['Email'].toString();
            Phone_no = jsonDecode(response.body)['Phone_no'].toString();
            Place = jsonDecode(response.body)['Place'].toString();
            Pincode = jsonDecode(response.body)['Pincode'].toString();
            Type = jsonDecode(response.body)['Type'].toString();
            Image = sh.getString('imgurl2').toString() + jsonDecode(response.body)['Image'];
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
