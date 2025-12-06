import 'package:booking_app/pages/booking.dart';
import 'package:booking_app/pages/discover.dart';
import 'package:booking_app/pages/home.dart';
import 'package:booking_app/pages/profile.dart';
import 'package:booking_app/pages/detail_page.dart';
import 'package:flutter/material.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';

class Bottomnav extends StatefulWidget {
  const Bottomnav({super.key});

  @override
  State<Bottomnav> createState() => _BottomnavState();
}

class _BottomnavState extends State<Bottomnav> {
  late List<Widget> pages;
  late Home homePage;
  late BookingDashboardPage bookingPage;
  late ProfilePage profilePage;
  late DiscoverPage discoverPage;

  int currentTabIndex = 0;

  // Page full-screen superposée (comme DetailPage)
  Widget? overlayPage;

  @override
  void initState() {
    super.initState();
    homePage = Home(
      // Callback pour ouvrir DetailPage depuis Home
      key: const ValueKey('home'),
    );
    bookingPage = const BookingDashboardPage();
    profilePage = const ProfilePage();
    discoverPage = DiscoverPage();

    pages = [homePage, bookingPage, discoverPage, profilePage];
  }

  void openOverlayPage(Widget page) {
    setState(() {
      overlayPage = page;
    });
  }

  void closeOverlayPage() {
    setState(() {
      overlayPage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Utilisation d'un Stack pour superposer une page full-screen si besoin
      body: Stack(
        children: [
          IndexedStack(
            index: currentTabIndex,
            children: pages,
          ),

          // Si overlayPage existe, on l'affiche par-dessus
          if (overlayPage != null)
            Positioned.fill(
              child: Material(
                color: Colors.white,
                child: overlayPage,
              ),
            ),
        ],
      ),

      // Bottom Navigation toujours visible
      bottomNavigationBar: CurvedNavigationBar(
        height: 70,
        backgroundColor: Colors.white,
        color: const Color(0xFF1E3A8A),
        animationDuration: const Duration(milliseconds: 500),
        onTap: (int index) {
          setState(() {
            currentTabIndex = index;
          });
        },
        items: const [
          Icon(Icons.home, color: Colors.white, size: 30.0),
          Icon(Icons.shopping_bag, color: Colors.white, size: 30.0),
          Icon(Icons.wallet, color: Colors.white, size: 30.0),
          Icon(Icons.person, color: Colors.white, size: 30.0),
        ],
      ),
    );
  }
}
