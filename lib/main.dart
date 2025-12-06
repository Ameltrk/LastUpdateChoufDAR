

// // ignore_for_file: deprecated_member_use, unused_import

// import 'dart:math';

// import 'package:booking_app/bookingowner/place_detail.dart';
// import 'package:booking_app/pages/booking.dart';
// import 'package:booking_app/pages/bottomnav.dart';
// import 'package:booking_app/pages/concierge.dart';
// import 'package:booking_app/pages/detail_page.dart';
// import 'package:booking_app/pages/discover.dart';
// import 'package:booking_app/pages/login.dart';
// import 'package:booking_app/pages/profile.dart';
// import 'package:booking_app/pages/reservation_page.dart';
// import 'package:booking_app/pages/roles.dart';
// import 'package:booking_app/pages/signup.dart';
// import 'package:booking_app/pages/transport.dart';
// import 'package:booking_app/pages/verification.dart';
// import 'package:booking_app/pages/landing_page.dart';
// import 'package:booking_app/pages/home.dart';
// import 'package:booking_app/pages/wallet.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:flutter/material.dart';

// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await Firebase.initializeApp();
//   runApp(const MyApp());
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'ChoufDAR',
//       debugShowCheckedModeBanner: false,

//       theme: ThemeData(
//         primaryColor: const Color(0xFF1E3C72),
//         scaffoldBackgroundColor: Colors.white,
//         appBarTheme: const AppBarTheme(
//           backgroundColor: Color(0xFF1E3C72),
//           foregroundColor: Colors.white,
//           elevation: 0,
//         ),
//         textTheme: const TextTheme(
//           displayLarge: TextStyle(
//             fontSize: 28,
//             fontWeight: FontWeight.bold,
//             color: Colors.black,
//           ),
//           displayMedium: TextStyle(
//             fontSize: 24,
//             fontWeight: FontWeight.bold,
//             color: Colors.black,
//           ),
//           bodyLarge: TextStyle(fontSize: 16, color: Colors.black87),
//           bodyMedium: TextStyle(fontSize: 14, color: Colors.black54),
//         ),
//         inputDecorationTheme: InputDecorationTheme(
//           filled: true,
//           fillColor: const Color(0xFFececf8),
//           contentPadding: const EdgeInsets.symmetric(
//             vertical: 16.0,
//             horizontal: 16.0,
//           ),
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(10),
//             borderSide: BorderSide.none,
//           ),
//           focusedBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(10),
//             borderSide: const BorderSide(color: Color(0xFF1E3C72), width: 2),
//           ),
//         ),
//         elevatedButtonTheme: ElevatedButtonThemeData(
//           style: ElevatedButton.styleFrom(
//             backgroundColor: const Color(0xFF1E3C72),
//             foregroundColor: Colors.white,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(10),
//             ),
//             textStyle: const TextStyle(
//               fontSize: 18,
//               fontWeight: FontWeight.bold,
//             ),
//             minimumSize: const Size(double.infinity, 55),
//           ),
//         ),
//         checkboxTheme: CheckboxThemeData(
//           fillColor: MaterialStateProperty.all(const Color(0xFF1E3C72)),
//         ),
//       ),

//       // apres nrj3o landing khlona nkmlo bhadi elajal testin brk

// // home: Login(),
//       // home: const Bottomnav(),
//       // home: const Home(),
//       //home: const BookingPage(),
//       // home: VerificationPage(onComplete: () {  },)
//       // home:  LandingPage(),
//       // home:ConciergePage()
//       // home:DiscoverPage()
//       home: Wallet()
//       // home:TransportPage()
//       // home: RoleSelectionPage()
//       //  home: const DetailPage(), hadi li fiha detail t3 chaque house
//       // home: const PlaceDetail()// hadi bsh yajouti owner placa
//       // home: const ProfilePage(),
//     );
//   }
// }



import 'package:booking_app/pages/checkSession.dart';
import 'package:booking_app/pages/wallet.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

// Import your pages
import 'package:booking_app/pages/landing_page.dart';
import 'package:booking_app/pages/verification.dart';
import 'package:booking_app/pages/home.dart';
import 'package:booking_app/pages/roles.dart';
import 'package:booking_app/pages/detail_page.dart';
import 'package:booking_app/bookingowner/place_detail.dart';
import 'package:booking_app/pages/transport.dart';
import 'package:booking_app/pages/profile.dart';
import 'package:booking_app/pages/concierge.dart';
import 'package:booking_app/pages/discover.dart';
import 'package:booking_app/pages/login.dart';
import 'package:booking_app/pages/signup.dart';
import 'package:booking_app/pages/booking.dart';
import 'package:booking_app/pages/bottomnav.dart';



import 'package:flutter_localizations/flutter_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ChoufDAR',
      debugShowCheckedModeBanner: false,

      // ⭐⭐ AJOUT OBLIGATOIRE POUR LE DATE PICKER ⭐⭐
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('fr'),
        Locale('en'),
      ],
      // ⭐⭐ FIN FIX ⭐⭐

      theme: ThemeData(
        primaryColor: const Color(0xFF1E3C72),
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1E3C72),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),

      initialRoute: '/landing',

      routes: {
        '/landing': (context) => const LandingPage(),
        '/verification': (context) => VerificationPage(onComplete: () {}),
        '/role_selection': (context) => const RoleSelectionPage(),
        '/home_simple': (context) => const Bottomnav(),
        '/home_owner': (context) => const PlaceDetail(),
        '/detail': (context) => const DetailPage(placeData: {}),
        '/place_detail': (context) => const PlaceDetail(),
        '/wallet': (context) => const Wallet(),
        '/transport': (context) => const TransportPage(),
        '/profile': (context) => const ProfilePage(),
        '/concierge': (context) => const ConciergePage(),
        '/discover': (context) => const DiscoverPage(),
        '/login': (context) => const Login(),
        '/signup': (context) => const Signup(),
        '/booking': (context) => const BookingDashboardPage(),
        '/bottomnav': (context) => const Bottomnav(),
        "/home": (context) => const Home(),
      },
    );
  }
}
