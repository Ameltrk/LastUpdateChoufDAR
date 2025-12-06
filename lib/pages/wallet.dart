import 'dart:ui';
import 'package:flutter/material.dart';

class Wallet extends StatefulWidget {
  const Wallet({super.key});

  @override
  State<Wallet> createState() => _WalletPageState();
}

class _WalletPageState extends State<Wallet> {
  String selectedMethod = "";

  // Dégradé bleu moderne (même design que DetailPage)
  final LinearGradient blueGradient = const LinearGradient(
    colors: [
      Color(0xFF004AAD),
      Color(0xFF0CA6FF),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),

      // ---------- APPBAR AVEC BLUR + DÉGRADÉ RESPONSIVE ----------
      extendBodyBehindAppBar: true,
appBar: PreferredSize(
  preferredSize: const Size.fromHeight(90),
  child: ClipRRect(
    borderRadius: const BorderRadius.only(
      bottomLeft: Radius.circular(30),
      bottomRight: Radius.circular(30),
    ),
    child: AppBar(
      automaticallyImplyLeading: false,
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: blueGradient,
        ),
      ),
      elevation: 0,
      title: const Text(
        "Méthodes de paiement",
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      centerTitle: true,
    ),
  ),
),



      // ---------- CONTENU ----------
          body: Padding(
            padding: const EdgeInsets.only(top: 180, left: 18, right: 18),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            buildPaymentCard(
              "Carte Dahabia",
              "Payer avec votre carte Dahabia",
              "images/dahabia_logo.png",
            ),
            const SizedBox(height: 25),
            buildPaymentCard(
              "Paiement à l'arrivée",
              "Payer directement sur place",
              "images/cash_icon.png",
            ),
          ],
        ),
      ),
    );
  }

  // ---------- CARD DE PAIEMENT ----------
  Widget buildPaymentCard(String title, String subtitle, String logo) {
    bool isSelected = selectedMethod == title;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedMethod = title;
        });

        // petit délai avant retour
        Future.delayed(const Duration(milliseconds: 180), () {
          Navigator.pop(context, title);
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        height: 170,
        decoration: BoxDecoration(
          gradient: isSelected ? blueGradient : null,
          color: isSelected ? null : Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            // ---------- LOGO ----------
            Container(
              width: 75,
              height: 75,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Image.asset(logo, fit: BoxFit.contain),
            ),

            const SizedBox(width: 18),

            // ---------- TEXTES ----------
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: isSelected ? Colors.white : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 15,
                      color: isSelected
                          ? Colors.white.withOpacity(0.9)
                          : Colors.black54,
                    ),
                  ),
                ],
              ),
            ),

            // ---------- ICÔNE SELECTION ----------
            Icon(
              isSelected ? Icons.check_circle : Icons.radio_button_off,
              size: 35,
              color: isSelected ? Colors.white : Colors.grey,
            ),
          ],
        ),
      ),
    );
  }
}
