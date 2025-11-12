// import 'dart:convert';
//
// import 'package:animate_do/animate_do.dart';
// import 'package:flutter/material.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:http/http.dart' as http;
//
// import '../main.dart';
// import 'login.dart';
//
//
// void main() {
//   runApp(const MainApp());
// }
//
// class MainApp extends StatelessWidget {
//   const MainApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       theme: ThemeData.from(
//         colorScheme: ColorScheme.fromSeed(
//           seedColor: const Color.fromRGBO(32, 63, 129, 1.0),
//         ),
//       ),
//       home: const iphome(),
//     );
//   }
// }
//
// class iphome extends StatefulWidget {
//   const iphome({Key? key}) : super(key: key);
//
//   @override
//   State<iphome> createState() => _LoginState();
// }
//
// class _LoginState extends State<iphome> {
//   final FocusNode _focusNodePassword = FocusNode();
//   final TextEditingController _controllerUsername = TextEditingController();
//   final TextEditingController _controllerPassword = TextEditingController();
//   final _formkey = GlobalKey<FormState>();
//
//   bool _obscurePassword = true;
//
//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: () async {
//         Navigator.push(
//           context,
//           MaterialPageRoute(builder: (context) => const iphome()),
//         );
//
//         return false;
//       },
//       child: Scaffold(
//         body: SingleChildScrollView(
//           child: Container(
//             width: double.infinity,
//             height: MediaQuery.of(context).size.height,
//             decoration: BoxDecoration(
//               image: DecorationImage(
//                 image: AssetImage('assets/background_image.jpg'),
//                 fit: BoxFit.cover,
//               ),
//             ),
//             child: Form(
//               key: _formkey,
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: <Widget>[
//                   SizedBox(height: 80,),
//                   Padding(
//                     padding: EdgeInsets.all(20),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: <Widget>[
//                         FadeInUp(duration: Duration(milliseconds: 1000), child: Text("VEG PEDIA", style: TextStyle(color: Colors.white, fontSize: 40),)),
//                         SizedBox(height: 10,),
//                         FadeInUp(duration: Duration(milliseconds: 1300), child: Text("Welcome Back", style: TextStyle(color: Colors.white, fontSize: 18),)),
//                       ],
//                     ),
//                   ),
//                   SizedBox(height: 20),
//                   Expanded(
//                     child: Container(
//                       decoration: BoxDecoration(
//                         color: Colors.white,
//                         borderRadius: BorderRadius.only(topLeft: Radius.circular(60), topRight: Radius.circular(60)),
//                       ),
//                       child: Padding(
//                         padding: EdgeInsets.all(30),
//                         child: Column(
//                           children: <Widget>[
//                             SizedBox(height: 60,),
//                             FadeInUp(duration: Duration(milliseconds: 1400), child: Container(
//                               decoration: BoxDecoration(
//                                 color: Colors.white,
//                                 borderRadius: BorderRadius.circular(10),
//                                 boxShadow: [BoxShadow(
//                                   color: Color.fromRGBO(225, 95, 27, .3),
//                                   blurRadius: 20,
//                                   offset: Offset(0, 10),
//                                 )],
//                               ),
//                               child: Column(
//                                 children: <Widget>[
//                                   Container(
//                                     padding: EdgeInsets.all(10),
//                                     decoration: BoxDecoration(
//                                       border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
//                                     ),
//                                     child: TextFormField(
//                                       controller: _controllerUsername,
//                                       decoration: InputDecoration(
//                                         hintText: "IP",
//                                         hintStyle: TextStyle(color: Colors.grey),
//                                         border: InputBorder.none,
//                                       ),
//                                       onEditingComplete: () => _focusNodePassword.requestFocus(),
//                                       validator: (String? value) {
//                                         if (value == null || value.isEmpty) {
//                                           return "Ip Address.";
//                                         }
//
//                                         return null;
//                                       },
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             )),
//
//                             SizedBox(height: 40,),
//                             FadeInUp(duration: Duration(milliseconds: 1600), child: MaterialButton(
//                               onPressed: () {
//                                 if(_formkey.currentState!.validate()){
//                                   senddata();
//                                 }
//                               },
//                               height: 50,
//                               color: Colors.orange[900],
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(50),
//                               ),
//                               child: Center(
//                                 child: Text("Connect", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),),
//                               ),
//                             )),
//                           ],
//                         ),
//                       ),
//                     ),
//                   )
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   @override
//   void dispose() {
//     _focusNodePassword.dispose();
//     _controllerUsername.dispose();
//     _controllerPassword.dispose();
//     super.dispose();
//   }
//
//   void senddata() async {
//     String ip = _controllerUsername.text.toString();
//
//     //stable ip address settings second
//     print(ip);
//     SharedPreferences sh = await SharedPreferences.getInstance();
//
//     //stable ip address settings first
//     sh.setString('ip', ip);
//     sh.setString('url', 'http://$ip:8000/myapp');
//     sh.setString('imgurl', 'http://$ip:8000');
//     sh.setString('imgurl2', 'http://$ip:8000');
//
//
//     Navigator.push(
//       context,
//       MaterialPageRoute(builder: (context) =>  LoginPage()),
//     );
//   }
//
//   String? validateUsername(String value) {
//     if (value.isEmpty) {
//       return 'Please enter Ip';
//     }
//     return null;
//   }
// }


import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

import '../main.dart';
import 'login.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.teal,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const iphome(),
    );
  }
}

class iphome extends StatefulWidget {
  const iphome({Key? key}) : super(key: key);

  @override
  State<iphome> createState() => _iphomeState();
}

class _iphomeState extends State<iphome> {
  final TextEditingController _controllerUsername = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const SizedBox(height: 80),
                const Text(
                  "VEG PEDIA",
                  style: TextStyle(
                    color: Colors.teal,
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  "Welcome Back",
                  style: TextStyle(
                    color: Colors.teal,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 40),
                TextFormField(
                  controller: _controllerUsername,
                  decoration: InputDecoration(
                    labelText: "Enter IP Address",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    filled: true,
                    fillColor: Colors.grey[200],
                  ),
                  validator: (String? value) {
                    if (value == null || value.isEmpty) {
                      return "Please enter IP Address.";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      sendData();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    "Connect",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controllerUsername.dispose();
    super.dispose();
  }

  void sendData() async {
    String ip = _controllerUsername.text.toString();

    SharedPreferences sh = await SharedPreferences.getInstance();
    sh.setString('ip', ip);
    sh.setString('url', 'http://$ip:8000/myapp');
    sh.setString('imgurl', 'http://$ip:8000');
    sh.setString('imgurl2', 'http://$ip:8000');

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => LoginPage()),
    );
  }
}
