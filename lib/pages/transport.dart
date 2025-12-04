import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:booking_app/pages/reservation_page.dart';

class TransportPage extends StatefulWidget {
  const TransportPage({super.key});

  @override
  State<TransportPage> createState() => _TransportPageState();
}

class _TransportPageState extends State<TransportPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String selectedCategory = "all";

  // Noms des collections
  final String collectionVehicles = 'vehicles_final';
  final String collectionDrivers = 'drivers_final';

  // --- 1. LISTE DES IMAGES DE VOITURES (ASSETS) ---
  // Assurez-vous que ces fichiers existent dans votre dossier images/
  final List<String> projectImages = [
    "images/Hyundai_Accent.jpg",
    "images/Toyota_Prado.jpg",
    "images/Kia_Picanto.jpg",
    "images/Hyundai H1.jpg",
    "images/Mercedes-Benz Classe E.jpg",
    "images/Renault Clio.jpg",
    "images/Golf 8.jpg",
    "images/Range Rover.jpg",
  ];

  bool get _isAdmin {
    final user = FirebaseAuth.instance.currentUser;
    return user != null && user.email == "admin@gmail.com";
  }

  final categories = [
    {"id": "all", "label": "Tous"},
    {"id": "Économique", "label": "Économique"},
    {"id": "SUV", "label": "SUV"},
    {"id": "Luxe", "label": "Luxe"},
    {"id": "Van", "label": "Van"},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  // --- 2. AFFICHAGE INTELLIGENT DES IMAGES ---
  Widget _buildSmartImage(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) {
      return Container(color: Colors.grey[200], child: const Icon(Icons.directions_car, color: Colors.grey));
    }

    // A. Web (http)
    if (imagePath.startsWith("http")) {
      return Image.network(
        imagePath,
        fit: BoxFit.cover,
        width: double.infinity, height: double.infinity,
        errorBuilder: (c, e, s) => Container(color: Colors.grey[200]),
      );
    }

    // B. Base64 (si jamais utilisé via galerie)
    if (!imagePath.startsWith("images/") && imagePath.length > 200) {
      try {
        return Image.memory(base64Decode(imagePath), fit: BoxFit.cover, width: double.infinity, height: double.infinity);
      } catch (e) {
        return Container(color: Colors.grey[200]);
      }
    }

    // C. Asset Local (Priorité ici)
    return Image.asset(
      imagePath,
      fit: BoxFit.cover,
      width: double.infinity, height: double.infinity,
      errorBuilder: (c, e, s) => Container(
        color: Colors.grey[200], 
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.broken_image, color: Colors.grey),
            // Affiche le nom du fichier pour aider au débogage
            Text(imagePath.split('/').last, style: const TextStyle(fontSize: 10), textAlign: TextAlign.center),
          ],
        )
      ),
    );
  }

  // --- 3. SÉLECTEUR D'IMAGES DU PROJET ---
  void _showAssetPicker(BuildContext context, Function(String) onSelect) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16),
          height: 400,
          child: Column(
            children: [
              const Text("Choisir une voiture", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3, 
                    crossAxisSpacing: 10, 
                    mainAxisSpacing: 10
                  ),
                  itemCount: projectImages.length,
                  itemBuilder: (context, index) {
                    final imgPath = projectImages[index];
                    return GestureDetector(
                      onTap: () {
                        onSelect(imgPath); // Renvoie le chemin
                        Navigator.pop(context); // Ferme la fenêtre
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.asset(imgPath, fit: BoxFit.cover),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // --- DIALOGUES ---
  void _showAddSelectionDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        height: 200,
        child: Column(
          children: [
            const Text("Que voulez-vous ajouter ?", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(child: _buildAddOption(Icons.directions_car, "Véhicule", () { Navigator.pop(context); _showAddVehicleForm(context); })),
                const SizedBox(width: 15),
                Expanded(child: _buildAddOption(Icons.person, "Chauffeur", () { Navigator.pop(context); _showAddDriverForm(context); })),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildAddOption(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(border: Border.all(color: Colors.blue.shade100), borderRadius: BorderRadius.circular(12), color: Colors.blue.shade50),
        child: Column(children: [Icon(icon, size: 30, color: Colors.blue.shade800), const SizedBox(height: 8), Text(label, style: TextStyle(color: Colors.blue.shade900, fontWeight: FontWeight.bold))]),
      ),
    );
  }

  void _showAddVehicleForm(BuildContext context) {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final passengersCtrl = TextEditingController();
    
    String category = 'Économique';
    String fuel = 'Essence';
    String transmission = 'Automatique';
    
    String? selectedImage; 
    bool imageSelected = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (context) => StatefulBuilder(
        // IMPORTANT: 'setModalState' permet de mettre à jour l'image DANS la fenêtre
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(top: 20, left: 20, right: 20, bottom: MediaQuery.of(context).viewInsets.bottom + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Ajouter un véhicule", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),
              
              // --- SÉLECTION IMAGE ---
              GestureDetector(
                onTap: () {
                  _showAssetPicker(context, (path) {
                    // C'est ici que la magie opère pour l'affichage immédiat
                    setModalState(() {
                      selectedImage = path;
                      imageSelected = true;
                    });
                  });
                },
                child: Container(
                  height: 140,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: imageSelected 
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(selectedImage!, fit: BoxFit.cover),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.photo_library, size: 40, color: Colors.blue.shade700),
                          const SizedBox(height: 8),
                          const Text("Choisir une voiture", style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                ),
              ),
              // -----------------------

              const SizedBox(height: 15),
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: "Nom (ex: Hyundai Accent)", border: OutlineInputBorder())),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: TextField(controller: priceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Prix (DA)", border: OutlineInputBorder()))),
                const SizedBox(width: 10),
                Expanded(child: TextField(controller: passengersCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Places", border: OutlineInputBorder()))),
              ]),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: DropdownButtonFormField<String>(value: category, items: ['Économique', 'SUV', 'Luxe', 'Van'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setModalState(() => category = v!))),
                const SizedBox(width: 10),
                Expanded(child: DropdownButtonFormField<String>(value: transmission, items: ['Automatique', 'Manuelle'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setModalState(() => transmission = v!))),
              ]),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1D4ED8), padding: const EdgeInsets.symmetric(vertical: 15)),
                  onPressed: () async {
                    if (nameCtrl.text.isNotEmpty && priceCtrl.text.isNotEmpty) {
                      await FirebaseFirestore.instance.collection(collectionVehicles).add({
                        "name": nameCtrl.text,
                        "category": category,
                        "price": int.tryParse(priceCtrl.text) ?? 0,
                        "passengers": int.tryParse(passengersCtrl.text) ?? 5,
                        "transmission": transmission,
                        "fuel": fuel,
                        // Sauvegarde le chemin "images/..."
                        "image": selectedImage ?? "images/Hyundai Accent.jpg", 
                        "rating": 5.0,
                        "reviews": 0,
                        "available": true,
                      });
                      Navigator.pop(context);
                    }
                  },
                  child: const Text("Enregistrer", style: TextStyle(color: Colors.white)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  void _showAddDriverForm(BuildContext context) {
      final nameCtrl = TextEditingController();
      final descCtrl = TextEditingController();
      final priceCtrl = TextEditingController();
      final durationCtrl = TextEditingController();

      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.white,
        builder: (context) => Padding(
          padding: EdgeInsets.only(top: 20, left: 20, right: 20, bottom: MediaQuery.of(context).viewInsets.bottom + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Ajouter Chauffeur", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: "Nom", border: OutlineInputBorder())),
              const SizedBox(height: 10),
              TextField(controller: descCtrl, decoration: const InputDecoration(labelText: "Description", border: OutlineInputBorder())),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: TextField(controller: priceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Prix", border: OutlineInputBorder()))),
                const SizedBox(width: 10),
                Expanded(child: TextField(controller: durationCtrl, decoration: const InputDecoration(labelText: "Durée", border: OutlineInputBorder()))),
              ]),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1D4ED8), padding: const EdgeInsets.symmetric(vertical: 15)),
                onPressed: () async {
                  if (nameCtrl.text.isNotEmpty) {
                    await FirebaseFirestore.instance.collection(collectionDrivers).add({
                      "name": nameCtrl.text, "description": descCtrl.text, "price": int.tryParse(priceCtrl.text) ?? 0, "duration": durationCtrl.text, "rating": 5.0, "reviews": 0
                    });
                    Navigator.pop(context);
                  }
                },
                child: const Text("Enregistrer", style: TextStyle(color: Colors.white)),
              )
            ],
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      floatingActionButton: _isAdmin
          ? FloatingActionButton(backgroundColor: const Color(0xFF1D4ED8), onPressed: () => _showAddSelectionDialog(context), child: const Icon(Icons.add, color: Colors.white))
          : null,
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 60, 20, 30),
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [Color(0xFF1D4ED8), Color(0xFF1E3A8A)]),
              borderRadius: BorderRadius.only(bottomLeft: Radius.circular(24), bottomRight: Radius.circular(24)),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
                const Text("Transport", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
              ]),
              const Padding(padding: EdgeInsets.only(left: 48), child: Text("Location de véhicules et services de chauffeur", style: TextStyle(color: Color(0xFFEFF6FF)))),
            ]),
          ),
          Container(
            color: const Color(0xFFF9FAFB),
            child: TabBar(
              controller: _tabController,
              labelColor: const Color(0xFF1D4ED8),
              unselectedLabelColor: Colors.grey,
              indicatorColor: const Color(0xFF1D4ED8),
              tabs: const [Tab(text: "Véhicules"), Tab(text: "Chauffeurs")],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [_buildVehiclesTab(), _buildDriversTab()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVehiclesTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection(collectionVehicles).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final vehicles = snapshot.data!.docs.map((doc) => doc.data() as Map<String, dynamic>).toList();
        
        // Filtre selon la catégorie
        final filtered = vehicles.where((v) => selectedCategory == "all" || v['category'] == selectedCategory).toList();

        if (filtered.isEmpty && vehicles.isNotEmpty) {
             return const Center(child: Text("Aucun véhicule dans cette catégorie"));
        } else if (vehicles.isEmpty) {
             return const Center(child: Text("Aucun véhicule disponible"));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: filtered.length,
          itemBuilder: (context, index) => _buildVehicleCard(filtered[index]),
        );
      },
    );
  }

  Widget _buildVehicleCard(Map<String, dynamic> vehicle) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)]),
      child: Column(
        children: [
          SizedBox(
            height: 180, width: double.infinity,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              // Utilise la fonction intelligente pour afficher l'image choisie
              child: _buildSmartImage(vehicle['image']),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(vehicle['name'] ?? "", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                   Text("${vehicle['price']} DA/jour", style: const TextStyle(color: Color(0xFF1D4ED8), fontWeight: FontWeight.bold)),
                   ElevatedButton(onPressed: (){ Navigator.push(context, MaterialPageRoute(builder: (c)=> ReservationPage(item: vehicle, type: "vehicle"))); }, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1D4ED8)), child: const Text("Réserver", style: TextStyle(color: Colors.white)))
                ]),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildDriversTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection(collectionDrivers).snapshots(),
      builder: (context, snapshot) {
         if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
         final drivers = snapshot.data!.docs.map((doc) => doc.data() as Map<String, dynamic>).toList();
         return ListView.builder(
           padding: const EdgeInsets.all(16),
           itemCount: drivers.length,
           itemBuilder: (context, index) {
             final d = drivers[index];
             return Card(
               margin: const EdgeInsets.only(bottom: 10),
               child: ListTile(
                 title: Text(d['name'] ?? "", style: const TextStyle(fontWeight: FontWeight.bold)),
                 subtitle: Text(d['description'] ?? ""),
                 trailing: Column(
                   mainAxisAlignment: MainAxisAlignment.center,
                   crossAxisAlignment: CrossAxisAlignment.end,
                   children: [
                     Text("${d['price']} DA", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
                     Text(d['duration'] ?? "", style: const TextStyle(fontSize: 10, color: Colors.grey)),
                   ],
                 ),
                 onTap: () => Navigator.push(context, MaterialPageRoute(builder: (c) => ReservationPage(item: d, type: "driver"))),
               ),
             );
           }
         );
      }
    );
  }
}