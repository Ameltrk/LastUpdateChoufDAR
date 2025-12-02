// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:booking_app/pages/transport.dart';
// import 'package:booking_app/pages/concierge.dart';

// class DiscoverPage extends StatefulWidget {
//   const DiscoverPage({super.key});

//   @override
//   State<DiscoverPage> createState() => _DiscoverPageState();
// }

// class _DiscoverPageState extends State<DiscoverPage> {
//   bool _isInitializing = true;
  
//   // Vérification si c'est l'admin
//   bool get _isAdmin {
//     final user = FirebaseAuth.instance.currentUser;
//     return user != null && user.email == "admin@gmail.com";
//   }

//   @override
//   void initState() {
//     super.initState();
//     _checkAndPopulateDatabase();
//   }

//   Future<void> _checkAndPopulateDatabase() async {
//     try {
//       final firestore = FirebaseFirestore.instance;
//       final snapshot = await firestore.collection('recommendations_v1').limit(1).get();

//       if (snapshot.docs.isEmpty) {
//         print("Base Découvrir vide. Injection des données...");
//         await _injectSampleData(firestore);
//         print("Injection Découvrir terminée !");
//       }
//     } catch (e) {
//       print("Erreur init discover: $e");
//     } finally {
//       if (mounted) {
//         setState(() => _isInitializing = false);
//       }
//     }
//   }

//   Future<void> _injectSampleData(FirebaseFirestore firestore) async {
//     final List<Map<String, dynamic>> recommendations = [
//       {
//         "type": "restaurant",
//         "name": "Restaurant El Djazair",
//         "category": "Cuisine Traditionnelle",
//         "image": "images/Restaurant El Djazair.png", 
//         "location": "Didouche Mourad, Alger",
//         "rating": 4.7,
//         "reviews": 234,
//         "price": "\$\$",
//       },
//       {
//         "type": "cafe",
//         "name": "Café Panoramique",
//         "category": "Café & Desserts",
//         "image": "images/Café Panoramique.png",
//         "location": "Ben Aknoun, Alger",
//         "rating": 4.5,
//         "reviews": 156,
//         "price": "\$",
//       },
//       {
//         "type": "transport",
//         "name": "Location de Voitures",
//         "category": "Transport",
//         "image": "images/Location de Voitures.png",
//         "location": "Aéroport Houari Boumediene",
//         "rating": 4.8,
//         "reviews": 89,
//         "price": "4500 DA/j",
//       },
//       {
//         "type": "activity",
//         "name": "Jardin d'Essai",
//         "category": "Loisirs & Nature",
//         "image": "images/Jardin d'Essai.png",
//         "location": "El Hamma, Alger",
//         "rating": 4.6,
//         "reviews": 412,
//         "price": "Gratuit",
//       },
//     ];

//     try {
//       final batch = firestore.batch();
//       for (var item in recommendations) {
//         var docRef = firestore.collection("recommendations_v1").doc();
//         batch.set(docRef, item);
//       }
//       await batch.commit();
//     } catch (e) {
//       print("Erreur lors de l'injection des données: $e");
//     }
//   }

//   // Fonction pour ajouter une nouvelle découverte (CORRIGÉE)
//   void _showAddDialog(BuildContext context) {
//     final nameController = TextEditingController();
//     final locationController = TextEditingController();
//     final priceController = TextEditingController();
//     final categoryController = TextEditingController();
//     String selectedType = 'restaurant';

//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       builder: (context) => Padding(
//         padding: EdgeInsets.only(
//           top: 20,
//           left: 20,
//           right: 20,
//           bottom: MediaQuery.of(context).viewInsets.bottom + 20
//         ),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             const Text(
//               "Ajouter une découverte", 
//               style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)
//             ),
//             const SizedBox(height: 15),
//             TextField(
//               controller: nameController, 
//               decoration: const InputDecoration(labelText: "Nom du lieu")
//             ),
//             TextField(
//               controller: categoryController, 
//               decoration: const InputDecoration(labelText: "Catégorie (ex: Cuisine Traditionnelle)")
//             ),
//             TextField(
//               controller: locationController, 
//               decoration: const InputDecoration(labelText: "Localisation")
//             ),
//             TextField(
//               controller: priceController, 
//               decoration: const InputDecoration(labelText: "Prix (ex: \$\$)")
//             ),
//             const SizedBox(height: 10),
//             DropdownButton<String>(
//               value: selectedType,
//               isExpanded: true,
//               items: ['restaurant', 'cafe', 'activity', 'transport'].map((String value) {
//                 return DropdownMenuItem<String>(
//                   value: value, 
//                   child: Text(value.toUpperCase())
//                 );
//               }).toList(),
//               onChanged: (val) => setState(() => selectedType = val!),
//             ),
//             const SizedBox(height: 20),
//             ElevatedButton(
//               onPressed: () async {
//                 if (nameController.text.isNotEmpty) {
//                   await FirebaseFirestore.instance.collection('recommendations_v1').add({
//                     "name": nameController.text,
//                     "category": categoryController.text,
//                     "location": locationController.text,
//                     "price": priceController.text,
//                     "type": selectedType,
//                     "image": "images/Restaurant El Djazair.png",
//                     "rating": 5.0,
//                     "reviews": 0,
//                   });
//                   Navigator.pop(context);
//                 }
//               },
//               child: const Text("Ajouter"),
//             )
//           ],
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.grey[50],
//       floatingActionButton: _isAdmin 
//           ? FloatingActionButton(
//               backgroundColor: const Color(0xFF1D4ED8),
//               onPressed: () => _showAddDialog(context),
//               child: const Icon(Icons.add, color: Colors.white),
//             )
//           : null,
//       body: _isInitializing
//           ? const Center(child: CircularProgressIndicator())
//           : SingleChildScrollView(
//               padding: const EdgeInsets.only(bottom: 80),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   _buildHeader(),
//                   _buildQuickServices(context),
//                   _buildRecommendationsList(),
//                   _buildTipsSection(),
//                 ],
//               ),
//             ),
//     );
//   }

//   Widget _buildHeader() {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.fromLTRB(20, 60, 20, 30),
//       decoration: const BoxDecoration(
//         gradient: LinearGradient(
//           colors: [Color(0xFF1D4ED8), Color(0xFF1E3A8A)],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         borderRadius: BorderRadius.only(
//           bottomLeft: Radius.circular(24),
//           bottomRight: Radius.circular(24),
//         ),
//       ),
//       child: const Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             "Découvrir",
//             style: TextStyle(
//               fontSize: 28, 
//               fontWeight: FontWeight.bold, 
//               color: Colors.white
//             ),
//           ),
//           SizedBox(height: 4),
//           Text(
//             "Les meilleurs endroits près de vous",
//             style: TextStyle(color: Colors.white70),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildQuickServices(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.all(20),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text(
//             "Services rapides", 
//             style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)
//           ),
//           const SizedBox(height: 15),
//           Row(
//             children: [
//               Expanded(
//                 child: _buildServiceButton(
//                   icon: Icons.directions_car,
//                   label: "Transport",
//                   onTap: () {
//                     Navigator.push(
//                       context, 
//                       MaterialPageRoute(builder: (context) => const TransportPage())
//                     );
//                   },
//                 ),
//               ),
//               const SizedBox(width: 15),
//               Expanded(
//                 child: _buildServiceButton(
//                   icon: Icons.cleaning_services,
//                   label: "Conciergerie",
//                   onTap: () {
//                     Navigator.push(
//                       context, 
//                       MaterialPageRoute(builder: (context) => const ConciergePage())
//                     );
//                   },
//                 ),
//               ),
//             ],
//           )
//         ],
//       ),
//     );
//   }

//   Widget _buildServiceButton({
//     required IconData icon, 
//     required String label, 
//     required VoidCallback onTap
//   }) {
//     return InkWell(
//       onTap: onTap,
//       borderRadius: BorderRadius.circular(12),
//       child: Container(
//         padding: const EdgeInsets.symmetric(vertical: 20),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           border: Border.all(color: Colors.blue.shade100, width: 2),
//           borderRadius: BorderRadius.circular(12),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.blue.shade50, 
//               blurRadius: 5, 
//               offset: const Offset(0, 2)
//             ),
//           ],
//         ),
//         child: Column(
//           children: [
//             Icon(icon, size: 32, color: const Color(0xFF1D4ED8)),
//             const SizedBox(height: 8),
//             Text(
//               label, 
//               style: const TextStyle(
//                 fontWeight: FontWeight.w600,
//                 fontSize: 14,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildRecommendationsList() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const Padding(
//           padding: EdgeInsets.symmetric(horizontal: 20),
//           child: Text(
//             "Recommandations locales", 
//             style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)
//           ),
//         ),
//         const SizedBox(height: 10),
//         StreamBuilder<QuerySnapshot>(
//           stream: FirebaseFirestore.instance
//               .collection('recommendations_v1')
//               .snapshots(),
//           builder: (context, snapshot) {
//             if (snapshot.connectionState == ConnectionState.waiting) {
//               return const Center(child: CircularProgressIndicator());
//             }

//             if (snapshot.hasError) {
//               return Padding(
//                 padding: const EdgeInsets.all(20),
//                 child: Text(
//                   "Erreur: ${snapshot.error}",
//                   style: const TextStyle(color: Colors.red),
//                 ),
//               );
//             }

//             if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//               return const Padding(
//                 padding: EdgeInsets.all(20),
//                 child: Text("Aucune recommandation disponible"),
//               );
//             }

//             final places = snapshot.data!.docs;

//             return ListView.builder(
//               padding: const EdgeInsets.symmetric(horizontal: 20),
//               shrinkWrap: true,
//               physics: const NeverScrollableScrollPhysics(),
//               itemCount: places.length,
//               itemBuilder: (context, index) {
//                 final place = places[index].data() as Map<String, dynamic>;
//                 return _buildPlaceCard(place);
//               },
//             );
//           },
//         ),
//       ],
//     );
//   }

//   Widget _buildPlaceCard(Map<String, dynamic> place) {
//     return Card(
//       margin: const EdgeInsets.only(bottom: 16),
//       elevation: 2,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//       child: SizedBox(
//         height: 120,
//         child: Row(
//           children: [
//             ClipRRect(
//               borderRadius: const BorderRadius.horizontal(
//                 left: Radius.circular(16),
//               ),
//               child: Image.asset(
//                 place['image'] ?? "",
//                 width: 120,
//                 height: 120,
//                 fit: BoxFit.cover,
//                 errorBuilder: (context, error, stackTrace) => Container(
//                   width: 120,
//                   color: Colors.grey[300],
//                   child: const Icon(Icons.image, color: Colors.grey),
//                 ),
//               ),
//             ),
//             Expanded(
//               child: Padding(
//                 padding: const EdgeInsets.all(12),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Container(
//                       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
//                       decoration: BoxDecoration(
//                         color: Colors.grey[200],
//                         borderRadius: BorderRadius.circular(4),
//                       ),
//                       child: Text(
//                         place['category'] ?? "",
//                         style: const TextStyle(
//                           fontSize: 10, 
//                           fontWeight: FontWeight.bold
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 6),
//                     Text(
//                       place['name'] ?? "",
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                       style: const TextStyle(
//                         fontSize: 16, 
//                         fontWeight: FontWeight.bold
//                       ),
//                     ),
//                     const SizedBox(height: 4),
//                     Row(
//                       children: [
//                         const Icon(Icons.location_on, size: 14, color: Colors.grey),
//                         const SizedBox(width: 2),
//                         Expanded(
//                           child: Text(
//                             place['location'] ?? "",
//                             maxLines: 1,
//                             overflow: TextOverflow.ellipsis,
//                             style: const TextStyle(fontSize: 12, color: Colors.grey),
//                           ),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 6),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Row(
//                           children: [
//                             const Icon(Icons.star, size: 14, color: Colors.amber),
//                             const SizedBox(width: 4),
//                             Text(
//                               "${place['rating']} (${place['reviews']})",
//                               style: const TextStyle(
//                                 fontSize: 12, 
//                                 fontWeight: FontWeight.bold
//                               ),
//                             ),
//                           ],
//                         ),
//                         Text(
//                           place['price'] ?? "",
//                           style: const TextStyle(
//                             fontSize: 12, 
//                             color: Color(0xFF1D4ED8), 
//                             fontWeight: FontWeight.bold
//                           ),
//                         ),
//                       ],
//                     )
//                   ],
//                 ),
//               ),
//             )
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildTipsSection() {
//     return Padding(
//       padding: const EdgeInsets.all(20),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text(
//             "Conseils de voyage", 
//             style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)
//           ),
//           const SizedBox(height: 10),
//           Container(
//             padding: const EdgeInsets.all(16),
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 colors: [Colors.amber.shade50, Colors.orange.shade50],
//                 begin: Alignment.topLeft,
//                 end: Alignment.bottomRight,
//               ),
//               border: Border.all(color: Colors.amber.shade200),
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   "💡 Bon à savoir", 
//                   style: TextStyle(
//                     color: Colors.amber.shade900, 
//                     fontWeight: FontWeight.bold
//                   ),
//                 ),
//                 const SizedBox(height: 8),
//                 _buildTipItem("Les taxis sont disponibles 24/7 dans le centre-ville"),
//                 _buildTipItem("La plupart des restaurants acceptent les cartes CIB"),
//                 _buildTipItem("Essayez le couscous le vendredi - c'est une tradition!"),
//               ],
//             ),
//           )
//         ],
//       ),
//     );
//   }

//   Widget _buildTipItem(String text) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 4),
//       child: Text(
//         "• $text", 
//         style: TextStyle(fontSize: 13, color: Colors.amber.shade900),
//       ),
//     );
//   }
// }



import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:booking_app/pages/transport.dart'; // Assurez-vous d'importer vos pages
import 'package:booking_app/pages/concierge.dart';

class DiscoverPage extends StatefulWidget {
  const DiscoverPage({super.key});

  @override
  State<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage> {
  // Liste qui contiendra le mélange (Static + Firebase)
  late Future<List<Map<String, dynamic>>> _mixedDataFuture;

  @override
  void initState() {
    super.initState();
    _mixedDataFuture = _fetchMixedData();
  }

  // Fonction pour récupérer et mélanger les données
  Future<List<Map<String, dynamic>>> _fetchMixedData() async {
    List<Map<String, dynamic>> mixedList = [];

    // 1. Ajouter les données statiques (Restaurants/Cafés du design React)
    mixedList.add({
      "type": "restaurant",
      "name": "Restaurant El Djazair",
      "category": "Cuisine Traditionnelle",
      "image": "https://images.unsplash.com/photo-1705147216629-3543711abff6?w=500&q=80",
      "location": "Didouche Mourad, Alger",
      "rating": 4.7,
      "reviews": 234,
      "price": "2500 DA",
    });

    mixedList.add({
      "type": "cafe",
      "name": "Café Panoramique",
      "category": "Café & Desserts",
      "image": "https://images.unsplash.com/photo-1554118811-1e0d58224f24?w=500&q=80",
      "location": "Ben Aknoun, Alger",
      "rating": 4.5,
      "reviews": 156,
      "price": "800 DA",
    });

    try {
      // 2. Récupérer 2 Véhicules depuis Firebase
      final vehiclesSnapshot = await FirebaseFirestore.instance
          .collection('vehicles_final')
          .limit(2)
          .get();

      for (var doc in vehiclesSnapshot.docs) {
        final data = doc.data();
        mixedList.add({
          "type": "transport",
          "name": data['name'] ?? "Véhicule",
          "category": data['category'] ?? "Transport",
          "image": data['image'] ?? "",
          "location": "Disponible maintenant", // Info générique pour véhicule
          "rating": data['rating'] ?? 5.0,
          "reviews": data['reviews'] ?? 0,
          "price": "${data['price']} DA/j",
        });
      }

      // 3. Récupérer 2 Services Conciergerie depuis Firebase
      final conciergeSnapshot = await FirebaseFirestore.instance
          .collection('concierge_services_final')
          .limit(2)
          .get();

      for (var doc in conciergeSnapshot.docs) {
        final data = doc.data();
        mixedList.add({
          "type": "concierge",
          "name": data['name'] ?? "Service",
          "category": data['category'] ?? "Conciergerie",
          "image": data['image'] ?? "",
          "location": "Service à la demande",
          "rating": data['rating'] ?? 5.0,
          "reviews": data['reviews'] ?? 0,
          "price": data['price'] ?? "Sur devis",
        });
      }
    } catch (e) {
      print("Erreur lors du chargement des données mixtes: $e");
    }

    // Mélanger aléatoirement la liste pour faire naturel
    mixedList.shuffle();
    
    return mixedList;
  }

  // --- IMAGE INTELLIGENTE (Base64 / Web) ---
  Widget _buildSmartImage(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) {
      return Container(color: Colors.grey[200], child: const Icon(Icons.broken_image, color: Colors.grey));
    }
    // Base64
    if (!imagePath.startsWith("http") && imagePath.length > 200) {
      try {
        return Image.memory(base64Decode(imagePath), fit: BoxFit.cover, width: double.infinity, height: double.infinity);
      } catch (e) {
        return Container(color: Colors.grey);
      }
    }
    // Web
    return Image.network(
      imagePath,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (c, e, s) => Container(color: Colors.grey[200]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB), // gray-50
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 80),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            _buildQuickServices(context),
            _buildRecommendationsSection(),
            _buildTipsSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 30),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1D4ED8), Color(0xFF1E3A8A)], // blue-700 to blue-900
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Découvrir",
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          SizedBox(height: 4),
          Text(
            "Les meilleurs endroits près de vous",
            style: TextStyle(color: Color(0xFFEFF6FF)), // blue-50
          ),
        ],
      ),
    );
  }

  Widget _buildQuickServices(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Services rapides", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: _buildServiceButton(
                  context,
                  icon: Icons.directions_car,
                  label: "Transport",
                  onTap: () {
                    // Navigation vers la page Transport complète
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const TransportPage()));
                  },
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: _buildServiceButton(
                  context,
                  icon: Icons.auto_awesome, // Sparkles
                  label: "Conciergerie",
                  onTap: () {
                    // Navigation vers la page Conciergerie complète
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const ConciergePage()));
                  },
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildServiceButton(BuildContext context, {required IconData icon, required String label, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.blue.shade100, width: 2),
          boxShadow: [
            BoxShadow(color: Colors.blue.shade50, blurRadius: 4, offset: const Offset(0, 2))
          ],
        ),
        child: Column(
          children: [
            Icon(icon, size: 32, color: const Color(0xFF1D4ED8)),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black87)),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendationsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text("Recommandations locales", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 10),
        
        // FutureBuilder pour charger le mélange de données
        FutureBuilder<List<Map<String, dynamic>>>(
          future: _mixedDataFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator()));
            }
            
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Padding(padding: EdgeInsets.all(20), child: Text("Aucune recommandation disponible."));
            }

            final items = snapshot.data!;

            return ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              itemBuilder: (context, index) {
                return _buildPlaceCard(items[index]);
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildPlaceCard(Map<String, dynamic> place) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 2, offset: Offset(0, 1))],
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          // Image Carrée à gauche
          SizedBox(
            width: 120,
            height: 120,
            child: _buildSmartImage(place['image']),
          ),
          
          // Info à droite
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    margin: const EdgeInsets.only(bottom: 6),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      place['category'] ?? "",
                      style: TextStyle(fontSize: 10, color: Colors.grey[800], fontWeight: FontWeight.bold),
                      maxLines: 1, overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    place['name'] ?? "",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.location_on, size: 14, color: Colors.grey.shade600),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          place['location'] ?? "",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.star, size: 14, color: Colors.amber),
                          const SizedBox(width: 4),
                          Text(
                            "${place['rating']} (${place['reviews']})",
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      Text(
                        place['price'] ?? "",
                        style: const TextStyle(fontSize: 12, color: Color(0xFF1D4ED8), fontWeight: FontWeight.bold),
                      ),
                    ],
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildTipsSection() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Conseils de voyage", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.amber.shade50, Colors.orange.shade50],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(color: Colors.amber.shade200),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("💡 Bon à savoir", style: TextStyle(color: Colors.amber.shade900, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                _buildTipItem("Les taxis sont disponibles 24/7 dans le centre-ville"),
                _buildTipItem("La plupart des restaurants acceptent les cartes CIB"),
                _buildTipItem("Essayez le couscous le vendredi - c'est une tradition!"),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildTipItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        "• $text", 
        style: TextStyle(fontSize: 13, color: Colors.amber.shade900),
      ),
    );
  }
}