import 'dart:ui';
import 'package:booking_app/pages/wallet.dart';
import 'package:flutter/material.dart';
import '../services/booking_manager.dart';
import 'package:booking_app/services/widget_support.dart';

class DetailPage extends StatefulWidget {
  final Map<String, dynamic> placeData;

  const DetailPage({super.key, required this.placeData});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  DateTime? checkInDate;
  DateTime? checkOutDate;
  int guests = 1;
  String paymentMethod = "";

  // Dégradé bleu moderne
  final LinearGradient blueGradient = const LinearGradient(
    colors: [
      Color(0xFF004AAD),
      Color(0xFF0CA6FF),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  Color get primaryColor => const Color(0xFF004AAD);

  // ---------- PICK DATE FUNCTIONS ----------
  Future<void> pickCheckInDate() async {
    DateTime now = DateTime.now();

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: checkInDate ?? now,
      firstDate: now,
      lastDate: DateTime(now.year + 2),
      locale: const Locale("fr", "FR"),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: const Color(0xFF004AAD), // header
              onPrimary: Colors.white, // texte header
              onSurface: Colors.black87, // texte jours
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF004AAD), // boutons
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        checkInDate = picked;
        if (checkOutDate != null && checkOutDate!.isBefore(picked)) {
          checkOutDate = null;
        }
      });
    }
  }

  Future<void> pickCheckOutDate() async {
    if (checkInDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez d'abord choisir la date d'arrivée.")),
      );
      return;
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: checkOutDate ?? checkInDate!.add(const Duration(days: 1)),
      firstDate: checkInDate!.add(const Duration(days: 1)),
      lastDate: DateTime(checkInDate!.year + 2),
      locale: const Locale("fr", "FR"),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: const Color(0xFF004AAD),
              onPrimary: Colors.white,
              onSurface: Colors.black87,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF004AAD),
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        checkOutDate = picked;
      });
    }
  }

  String formatDate(DateTime date) {
    return "${date.day}/${date.month}/${date.year}";
  }

  Widget buildServiceRow(IconData icon, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: blueGradient,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          Text(label, style: AppWidget.normaltextstyle(18.0)),
        ],
      ),
    );
  }

Widget buildGradientButton({
  required String label,
  required IconData icon,
  required VoidCallback onTap,
}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      decoration: BoxDecoration(
        gradient: blueGradient,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white, size: 18),
          const SizedBox(width: 6),

          // Empêche l’overflow !
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}


  void bookNow() {
    if (checkInDate == null || checkOutDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez sélectionner les deux dates.")),
      );
      return;
    }
    if (paymentMethod.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez choisir une méthode de paiement.")),
      );
      return;
    }

    BookingManager.instance.addBooking({
      "PlaceName": widget.placeData["PlaceName"],
      "PlaceCharges": widget.placeData["PlaceCharges"],
      "CheckIn": checkInDate!,
      "CheckOut": checkOutDate!,
      "Guests": guests,
      "PaymentMethod": paymentMethod,
      "PlaceDescription": widget.placeData["PlaceDescription"],
      "Image": widget.placeData["Image"],
      "WiFi": widget.placeData["WiFi"],
      "HDTV": widget.placeData["HDTV"],
      "Kitchen": widget.placeData["Kitchen"],
      "Bathroom": widget.placeData["Bathroom"],
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Réservation ajoutée avec succès !")),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.placeData;

    return Scaffold(
      extendBodyBehindAppBar: true,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ---------- IMAGE + BOUTON RETOUR + effet blur ----------
            Stack(
              children: [
                SizedBox(
                  width: MediaQuery.of(context).size.width,
                  height: MediaQuery.of(context).size.height / 2.2,
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(50),
                      bottomRight: Radius.circular(50),
                    ),
                    child: data["Image"] != null && data["Image"].isNotEmpty
                        ? Image.network(data["Image"], fit: BoxFit.cover)
                        : Image.asset("images/hotel1.jpg", fit: BoxFit.cover),
                  ),
                ),
                Positioned(
                  top: 45,
                  left: 20,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(50),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                      child: GestureDetector(
                        onTap: () {
                          Navigator.of(context).pop();

                        },
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(50),
                          ),
                          child: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
                        ),
                      ),
                    ),
                  ),
                )
              ],
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 25),

                  // Nom du lieu
                  Text(data["PlaceName"] ?? "", style: AppWidget.headlinetextstyle(26.0)),
                  const SizedBox(height: 8),

                  // Prix
                  Text("${data["PlaceCharges"] ?? "N/A"} DA / nuit",
                      style: AppWidget.normaltextstyle(26.0).copyWith(
                        color: primaryColor,
                        fontWeight: FontWeight.bold,
                      )),
                  const SizedBox(height: 18),

                  // À propos
                  Text("À propos", style: AppWidget.headlinetextstyle(22.0)),
                  const SizedBox(height: 5),
                  Text(data["PlaceDescription"] ?? "Aucune description disponible.",
                      style: AppWidget.normaltextstyle(16.0)),
                  const SizedBox(height: 20),

                  // Équipements
                  Text("Équipements", style: AppWidget.headlinetextstyle(22.0)),
                  const SizedBox(height: 5),
                  if (data["WiFi"] == true) buildServiceRow(Icons.wifi, "Wi-Fi"),
                  if (data["HDTV"] == true) buildServiceRow(Icons.tv, "Télévision HDTV"),
                  if (data["Kitchen"] == true) buildServiceRow(Icons.kitchen, "Cuisine équipée"),
                  if (data["Bathroom"] == true) buildServiceRow(Icons.bathroom, "Salle de bain"),
                  const SizedBox(height: 20),

                  // Nombre d'invités
                  Text("Nombre d'invités", style: AppWidget.normaltextstyle(20.0)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.only(left: 18),
                    decoration: BoxDecoration(
                      gradient: blueGradient,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: TextField(
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white),
                      onChanged: (value) {
                        guests = int.tryParse(value) ?? 1;
                      },
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: "1",
                        hintStyle: TextStyle(color: Colors.white70, fontSize: 18),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Choix des dates
                  Row(
                    children: [
                      Expanded(
                        child: buildGradientButton(
                          icon: Icons.calendar_today,
                          label: checkInDate != null
                              ? "Arrivée : ${formatDate(checkInDate!)}"
                              : "Date d'arrivée",
                          onTap: pickCheckInDate,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: buildGradientButton(
                          icon: Icons.calendar_today_outlined,
                          label: checkOutDate != null
                              ? "Départ : ${formatDate(checkOutDate!)}"
                              : "Date de départ",
                          onTap: pickCheckOutDate,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Méthode de paiement
                  Container(
                    width: double.infinity,
                    height: 55,
                    decoration: BoxDecoration(
                      gradient: blueGradient,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ElevatedButton(
                      onPressed: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const Wallet()),
                        );
                        if (result != null) {
                          setState(() {
                            paymentMethod = result;
                          });
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          paymentMethod.isEmpty
                              ? "Sélectionner une méthode de paiement"
                              : "Paiement : $paymentMethod",
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),

                  // Bouton réserver
                  Container(
                    decoration: BoxDecoration(
                      gradient: blueGradient,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: bookNow,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                        child: const Text("Réserver maintenant",
                            style: TextStyle(color: Colors.white, fontSize: 20)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
