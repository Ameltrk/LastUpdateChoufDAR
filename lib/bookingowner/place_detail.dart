
import 'dart:io';
import 'package:booking_app/pages/bottomnav.dart';
import 'package:booking_app/pages/home.dart';
import 'package:booking_app/services/database.dart';
import 'package:booking_app/services/widget_support.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:random_string/random_string.dart';
import 'package:cloudinary_public/cloudinary_public.dart';

class PlaceDetail extends StatefulWidget {
  const PlaceDetail({super.key});

  @override
  State<PlaceDetail> createState() => _PlaceDetailState();
}

class _PlaceDetailState extends State<PlaceDetail> {
  bool isChecked = false;
  bool isChecked1 = false;
  bool isChecked2 = false;
  bool isChecked3 = false;

  File? selectedImage;
  final ImagePicker _picker = ImagePicker();

  TextEditingController placenamecontroller = TextEditingController();
  TextEditingController placechargescontroller = TextEditingController();
  TextEditingController placeaddresscontroller = TextEditingController();
  TextEditingController placedesccontroller = TextEditingController();
  TextEditingController externalImageController = TextEditingController();

  final cloudinary =
      CloudinaryPublic('dzoggzlah', 'choufDARimages', cache: false);

  Future getImage() async {
    var image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        selectedImage = File(image.path);
      });
    }
  }

  Future uploadPlaceDetails() async {
    if (placenamecontroller.text.isEmpty ||
        placechargescontroller.text.isEmpty ||
        placeaddresscontroller.text.isEmpty ||
        placedesccontroller.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.redAccent,
          content: Text("⚠️ Merci de remplir tous les champs !",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      String addId = randomAlphaNumeric(10);
      String? imageUrl;

      if (selectedImage != null) {
        CloudinaryResponse response = await cloudinary.uploadFile(
          CloudinaryFile.fromFile(selectedImage!.path,
              resourceType: CloudinaryResourceType.Image),
        );
        imageUrl = response.secureUrl;
      } else if (externalImageController.text.isNotEmpty) {
        imageUrl = externalImageController.text;
      }

      Map<String, dynamic> addPlace = {
        "Id": addId,
        "Image": imageUrl ?? "",
        "PlaceName": placenamecontroller.text,
        "PlaceCharges": placechargescontroller.text,
        "PlaceAddress": placeaddresscontroller.text,
        "PlaceDescription": placedesccontroller.text,
        "WiFi": isChecked,
        "HDTV": isChecked1,
        "Kitchen": isChecked2,
        "Bathroom": isChecked3,
        "CreatedAt": FieldValue.serverTimestamp(),
      };

      await DatabaseMethods().addPlaceInfo(addPlace, addId);

      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text("✅ Ajouter avec succès !",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
      );

Navigator.pushAndRemoveUntil(
  context,
  MaterialPageRoute(
    builder: (context) => const Bottomnav(), // ⬅️ très important !
  ),
  (route) => false,
);

    } catch (e) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text("❌ Erreur : $e",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF1E3C72),
              Color(0xFF2A5298),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Text(
                "Ajouter un Hébergement",
                style: AppWidget.boldtextstyle(26.0)
                    .copyWith(color: Colors.white),
              ),
              const SizedBox(height: 20),

              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(35)),
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: selectedImage != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(18),
                                  child: Image.file(
                                    selectedImage!,
                                    height: 200,
                                    width: 200,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : GestureDetector(
                                  onTap: getImage,
                                  child: Container(
                                    height: 200,
                                    width: 200,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(18),
                                      border: Border.all(
                                          color: Colors.blueAccent, width: 2),
                                      color: Colors.blue.withOpacity(.05),
                                    ),
                                    child: const Icon(Icons.camera_alt,
                                        color: Colors.blue, size: 35),
                                  ),
                                ),
                        ),

                        const SizedBox(height: 15),
                        Text("Ou URL de l'image :", style: titleStyle()),
                        buildTextField(externalImageController,
                            "https://exemple.com/image.jpg"),

                        const SizedBox(height: 20),
                        Text("Nom du lieu", style: titleStyle()),
                        buildTextField(placenamecontroller, "Entrez le nom"),

                        const SizedBox(height: 20),
                        Text("Prix / Nuit", style: titleStyle()),
                        buildTextField(placechargescontroller, "Ex : 250"),

                        const SizedBox(height: 20),
                        Text("Adresse", style: titleStyle()),
                        buildTextField(placeaddresscontroller, "Entrez l'adresse"),

                        const SizedBox(height: 20),
                        Text("Services inclus", style: titleStyle()),
                        serviceTile("WiFi", Icons.wifi, isChecked,
                            (v) => setState(() => isChecked = v!)),
                        serviceTile("HDTV", Icons.tv, isChecked1,
                            (v) => setState(() => isChecked1 = v!)),
                        serviceTile("Cuisine", Icons.kitchen, isChecked2,
                            (v) => setState(() => isChecked2 = v!)),
                        serviceTile("Salle de bain", Icons.bathroom, isChecked3,
                            (v) => setState(() => isChecked3 = v!)),

                        const SizedBox(height: 20),
                        Text("Description", style: titleStyle()),
                        Container(
                          padding: const EdgeInsets.all(15),
                          decoration: fieldDecoration(),
                          child: TextField(
                            controller: placedesccontroller,
                            maxLines: 5,
                            decoration: const InputDecoration(
                              border: InputBorder.none,
                              hintText: "Décrivez le lieu...",
                            ),
                          ),
                        ),

                        const SizedBox(height: 25),
                        GestureDetector(
                          onTap: uploadPlaceDetails,
                          child: Container(
                            height: 60,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(15),
                              gradient: const LinearGradient(
                                colors: [Color(0xFF1E3C72), Color(0xFF2A5298)],
                              ),
                            ),
                            child: Center(
                              child: Text(
                                "Soumettre",
                                style: AppWidget.boldtextstyle(24)
                                    .copyWith(color: Colors.white),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  TextStyle titleStyle() =>
      AppWidget.normaltextstyle(20).copyWith(color: Colors.black87);

  BoxDecoration fieldDecoration() => BoxDecoration(
        color: const Color(0xFFF5F7FA),
        borderRadius: BorderRadius.circular(12),
      );

  Widget buildTextField(TextEditingController c, String hint) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: fieldDecoration(),
      child: TextField(
        controller: c,
        decoration: InputDecoration(
            border: InputBorder.none, hintText: hint, hintStyle: const TextStyle(fontSize: 16)),
      ),
    );
  }

  Widget serviceTile(String label, IconData icon, bool value, Function(bool?) onChanged) {
    return Row(
      children: [
        Checkbox(value: value, onChanged: onChanged, activeColor: Colors.blue),
        Icon(icon, color: Colors.blue, size: 28),
        const SizedBox(width: 10),
        Text(label, style: AppWidget.normaltextstyle(20)),
      ],
    );
  }
}
