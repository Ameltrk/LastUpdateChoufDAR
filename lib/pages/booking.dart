
import 'package:flutter/material.dart';
import '../services/booking_manager.dart';
import 'detail_page.dart';

class BookingDashboardPage extends StatefulWidget {
  const BookingDashboardPage({super.key});

  @override
  State<BookingDashboardPage> createState() => _BookingDashboardPageState();
}

class _BookingDashboardPageState extends State<BookingDashboardPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    // Load saved bookings
    BookingManager.instance.loadBookings().then((_) {
      setState(() {
        _isLoading = false;
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    DateTime now = DateTime.now();

    // Filter bookings dynamically
    List<Map<String, dynamic>> upcomingBookings = BookingManager.instance.bookings
        .where((b) => (b["CheckOut"] as DateTime).isAfter(now))
        .toList();

    List<Map<String, dynamic>> pastBookings = BookingManager.instance.bookings
        .where((b) => (b["CheckOut"] as DateTime).isBefore(now))
        .toList();

    return Scaffold(
     appBar: AppBar(
  title: const Text("My Bookings"),
  elevation: 0,
  flexibleSpace: Container(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        colors: [
          Color(0xFF1E3A8A),
          Color(0xFF3B82F6),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ),
    ),
  ),
  bottom: TabBar(
    controller: _tabController,
    labelColor: Colors.white,
    unselectedLabelColor: Colors.white70,
    indicatorColor: Colors.white,
    tabs: const [
      Tab(icon: Icon(Icons.calendar_today), text: "Upcoming"),
      Tab(icon: Icon(Icons.history), text: "Past"),
    ],
  ),
),

      body: TabBarView(
        controller: _tabController,
        children: [
          bookingsList(upcomingBookings, "No upcoming bookings."),
          bookingsList(pastBookings, "No past bookings."),
        ],
      ),
    );
  }

  Widget bookingsList(List<Map<String, dynamic>> list, String emptyMessage) {
    if (list.isEmpty) {
      return Center(child: Text(emptyMessage, style: const TextStyle(fontSize: 18)));
    }

    // Sort upcoming by nearest Check-in, past by most recent Check-out
    list.sort((a, b) {
      DateTime dateA = a["CheckIn"] ?? a["CheckOut"];
      DateTime dateB = b["CheckIn"] ?? b["CheckOut"];
      return dateA.compareTo(dateB);
    });

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final booking = list[index];
        return Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          elevation: 4,
          margin: const EdgeInsets.symmetric(vertical: 10),
          child: ListTile(
            leading: booking["Image"] != null
                ? Image.network(booking["Image"], width: 60, height: 60, fit: BoxFit.cover)
                : null,
            title: Text(
              booking["PlaceName"],
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              "Check-in: ${formatDate(booking["CheckIn"])}\n"
              "Check-out: ${formatDate(booking["CheckOut"])}\n"
              "Guests: ${booking["Guests"] ?? 1}\n"
              "Charges: \$${booking["PlaceCharges"]}\n"
              "Payment: ${booking["PaymentMethod"] ?? "N/A"}",
              style: const TextStyle(fontSize: 16),
            ),
            isThreeLine: true,
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => DetailPage(placeData: booking)),
              );
            },
          ),
        );
      },
    );
  }

  String formatDate(DateTime date) {
    return "${date.day.toString().padLeft(2,'0')}, ${date.month}, ${date.year}";
  }
}
