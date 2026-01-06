import 'package:flutter/material.dart';
import 'package:salomon_bottom_bar/salomon_bottom_bar.dart';

import 'home_screen.dart';
import 'cart_screen.dart';
import 'orders_screen.dart';
import 'profile_screen.dart';

class MainScreen extends StatefulWidget {
  @override
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  // 🔥 ORDER FIXED HERE
  final List<Widget> _screens = [
    HomeScreen(),     // 0
    CartScreen(),     // 1  ← Home ni baju ma Cart
    OrdersScreen(),   // 2
    ProfileScreen(),  // 3
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: SalomonBottomBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        itemPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        selectedItemColor: Colors.deepOrange,
        unselectedItemColor: Colors.grey,

        // 🔥 SAME ORDER AS _screens
        items: [
          SalomonBottomBarItem(
            icon: Icon(Icons.home),
            title: Text("Home"),
            selectedColor: Colors.deepOrange,
          ),
          SalomonBottomBarItem(
            icon: Icon(Icons.shopping_cart),
            title: Text("Cart"),
            selectedColor: Colors.deepOrange,
          ),
          SalomonBottomBarItem(
            icon: Icon(Icons.list_alt),
            title: Text("Orders"),
            selectedColor: Colors.deepOrange,
          ),
          SalomonBottomBarItem(
            icon: Icon(Icons.person),
            title: Text("Profile"),
            selectedColor: Colors.deepOrange,
          ),
        ],
      ),
    );
  }
}
