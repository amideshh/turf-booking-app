import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:turf/bonous.dart';
import 'package:turf/complaints.dart';
import 'package:turf/view my complaints.dart';
import 'package:turf/edit_profile.dart';
import 'package:turf/login.dart';
import 'package:turf/tournament.dart';
import 'package:turf/user_view_prof_new.dart';
import 'package:turf/view_booking_status.dart';
import 'package:turf/view_my_matchs.dart';
import 'package:turf/view_other_matchs.dart';
import 'package:turf/view_turf.dart';
import 'package:turf/view_users.dart';
import 'package:turf/viewtournament.dart';


void main() {
  runApp(MaterialApp(
    home: TurfBookingHomePage(),
    debugShowCheckedModeBanner: false,
  ));
}

class TurfBookingHomePage extends StatefulWidget {
  @override
  _TurfBookingHomePageState createState() => _TurfBookingHomePageState();
}

class _TurfBookingHomePageState extends State<TurfBookingHomePage> {
  final List<String> carouselImages = [
    'assets/1.jpg',
    'assets/2.jpg',
    'assets/3.jpg',
    'assets/4.jpg',
  ];

  List<int> id_ = [];
  List<String> name_ = [];
  List<String> SHOP_ = [];
  List<String> type_ = [];
  List<String> price_ = [];
  List<String> photo_ = [];
  List<String> category_ = [];
  List<String> details_ = [];

  @override
  void initState() {
    super.initState();
    view_pets();
  }

  Future<void> view_pets() async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String urls = sh.getString('url') ?? '';
      String url = '$urls/view_plant_details';

      var data = await http.post(Uri.parse(url), body: {});
      var jsondata = json.decode(data.body);
      var arr = jsondata["data"];

      setState(() {
        id_ = arr.map<int>((item) => item['id']).toList();
        name_ = arr.map<String>((item) => item['name'].toString()).toList();
        SHOP_ = arr.map<String>((item) => item['SHOP'].toString()).toList();
        type_ = arr.map<String>((item) => item['type'].toString()).toList();
        price_ = arr.map<String>((item) => item['price'].toString()).toList();
        category_ = arr.map<String>((item) => item['category'].toString()).toList();
        details_ = arr.map<String>((item) => item['details'].toString()).toList();
        photo_ = arr.map<String>((item) => sh.getString('imgurl').toString() + item['image']).toList();
      });
    } catch (e) {
      print("Error: " + e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: ()async{
        Navigator.push(context, MaterialPageRoute(builder: (context) => TurfBookingHomePage(),));
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.red[900], // Dark Red for a premium look
          elevation: 0,
          title: Text(
            'Turf Booking',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 24,
            ),
          ),
        ),
        drawer: _buildDrawer(context),
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCarouselSlider(),
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCarouselSlider() {
    return CarouselSlider(
      items: carouselImages.map((image) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.asset(
            image,
            fit: BoxFit.cover,
            width: double.infinity,
          ),
        );
      }).toList(),
      options: CarouselOptions(
        height: 200,
        autoPlay: true,
        enlargeCenterPage: true,
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          DrawerHeader(
            decoration: BoxDecoration(
              color: Colors.black,
              image: DecorationImage(
                image: AssetImage('assets/macaw.jpg'),
                fit: BoxFit.cover,
              ),
            ),
            child: Text(
              'Turf Booking',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
                shadows: [
                  Shadow(
                    offset: Offset(1.5, 1.5),
                    blurRadius: 3.0,
                    color: Colors.black45,
                  ),
                ],
              ),
            ),
          ),
          _buildDrawerItem(Icons.person, 'Manage Profile', () => user_profile(title: "title")),
          _buildDrawerItem(Icons.book_online, 'View Turf & Booking', () => ViewTurf()),
          _buildDrawerItem(Icons.timelapse, 'View Booking Status', () => ViewBookingStatus()),
          // _buildDrawerItem(Icons.point_of_sale_rounded, 'Bonus Point', () => BonusPoint()),
          _buildDrawerItem(Icons.my_library_add, 'My Matches', () => MatchesView()),
          _buildDrawerItem(Icons.sports_soccer_rounded, 'Other Matches', () => MatchesOtherView()),
          _buildDrawerItem(Icons.sports_esports, 'Register Tournament', () => TournamentListPage()),
          _buildDrawerItem(Icons.app_registration, 'Manage Tournament', () => TournamentPage()),
          _buildDrawerItem(Icons.chat, 'Chatting With Players', () => ViewUsers(userId: 1)),
          _buildDrawerItem(Icons.feedback, 'Send App Feedback', () => ComplaintPage()),
          // _buildDrawerItem(Icons.view_agenda, 'View My Complaints', () => ComplaintsScreen()),
          _buildDrawerItem(Icons.logout, 'Logout', () => LoginPage()),
        ],
      ),
    );

  }

  Widget _buildDrawerItem(IconData icon, String title, Widget Function() page) {
    return ListTile(
      leading: Icon(icon, color: Colors.red[900]),
      title: Text(
        title,
        style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
      ),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => page()),
        );
      },
    );
  }
}
