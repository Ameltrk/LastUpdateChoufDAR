import 'package:booking_app/pages/bottomnav.dart';
import 'package:booking_app/pages/home.dart';
import 'package:booking_app/pages/landing_page.dart';
import 'package:booking_app/pages/login.dart';
import 'package:booking_app/pages/verification.dart';
import 'package:booking_app/services/database.dart';
import 'package:booking_app/services/shared_perference.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:random_string/random_string.dart';

class Signup extends StatefulWidget {
  const Signup({super.key});

  @override
  State<Signup> createState() => _SignupState();
}

class _SignupState extends State<Signup> {
  final _formKey = GlobalKey<FormState>();

  bool isLoading = false;
  bool obscurePassword = true;
  bool useEmail = true;

  TextEditingController nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return "Veuillez entrer un mot de passe.";
    if (value.length < 8) return "Min. 8 caractères.";
    if (!value.contains(RegExp(r'[A-Z]'))) return "Au moins une majuscule.";
    if (!value.contains(RegExp(r'[0-9]'))) return "Au moins un chiffre.";
    if (!value.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) return "Au moins un caractère spécial.";
    return null;
  }

  Future<void> registration() async {
    if (!_formKey.currentState!.validate()) return;

    if (nameController.text.isEmpty) {
      _showError("Veuillez entrer votre nom complet.");
      return;
    }

    if (useEmail && emailController.text.isEmpty) {
      _showError("Veuillez entrer un email.");
      return;
    }

    if (!useEmail && phoneController.text.isEmpty) {
      _showError("Veuillez entrer un numéro de téléphone.");
      return;
    }

    setState(() => isLoading = true);

    try {
      String id = randomAlphaNumeric(10);

      if (useEmail) {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: emailController.text.trim(),
          password: passwordController.text.trim(),
        );
      }

      Map<String, dynamic> userInfoMap = {
        "Id": id,
        "Name": nameController.text,
        "Email": useEmail ? emailController.text : "",
        "Phone": useEmail ? "" : phoneController.text,
        "AuthType": useEmail ? "email" : "phone",
      };

      await SharedPreferenceHelper().saveUserName(nameController.text);
      await SharedPreferenceHelper().saveUserEmail(
        useEmail ? emailController.text : phoneController.text,
      );
      await SharedPreferenceHelper().saveUserId(id);
      await DatabaseMethods().addUserInfo(userInfoMap, id);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text("Inscription réussie !"),
        ),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => VerificationPage(onComplete: () {})),
      );
    } on FirebaseAuthException catch (e) {
      setState(() => isLoading = false);
      String msg = "Erreur inconnue.";

      if (e.code == "email-already-in-use") msg = "Email déjà utilisé.";
      if (e.code == "invalid-email") msg = "Email invalide.";
      if (e.code == "weak-password") msg = "Mot de passe faible.";

      _showError(msg);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(backgroundColor: Colors.redAccent, content: Text(msg)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      // 🔵 BACKGROUND BLEU DÉGRADÉ
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF2196F3),
            Color(0xFF0D47A1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: isLoading
            ? const Center(child: CircularProgressIndicator(color: Colors.white))
            : SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Column(
                    children: [
                      Align(
                        alignment: Alignment.topLeft,
                        child: IconButton(
                          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 26),
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(builder: (context) => const LandingPage()),
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 10),

                      Column(
                        children: [
                          Container(
                          height: 80,
                          width: 80,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                          ),
                          child: ClipOval(
                            child: Image.asset(
                              "images/logo.png",
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),

                          const SizedBox(height: 15),
                          const Text(
                            "choufDAR",
                            style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 5),
                          const Text("Créer un compte pour continuer", style: TextStyle(color: Colors.white70)),
                        ],
                      ),

                      const SizedBox(height: 40),

                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 30),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: const [
                            BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4)),
                          ],
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Email / téléphone
                              Container(
                                height: 45,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE3F2FD),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: () => setState(() => useEmail = true),
                                        child: Container(
                                          decoration: BoxDecoration(
                                            gradient: useEmail
                                                ? const LinearGradient(
                                                    colors: [Color(0xFF2196F3), Color(0xFF0D47A1)])
                                                : null,
                                            color: useEmail ? null : Colors.transparent,
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Center(
                                            child: Text(
                                              "Email",
                                              style: TextStyle(
                                                color: useEmail ? Colors.white : Colors.black54,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: () => setState(() => useEmail = false),
                                        child: Container(
                                          decoration: BoxDecoration(
                                            gradient: !useEmail
                                                ? const LinearGradient(
                                                    colors: [Color(0xFF2196F3), Color(0xFF0D47A1)])
                                                : null,
                                            color: !useEmail ? null : Colors.transparent,
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Center(
                                            child: Text(
                                              "Téléphone",
                                              style: TextStyle(
                                                color: !useEmail ? Colors.white : Colors.black54,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 20),

                              // Nom
                              const Text("Nom complet", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: nameController,
                                decoration: InputDecoration(
                                  prefixIcon: const Icon(Icons.person, color: Colors.blue),
                                  hintText: "Entrez votre nom",
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                validator: (v) => v!.isEmpty ? "Entrez votre nom." : null,
                              ),

                              const SizedBox(height: 20),

                              // Email / téléphone champs
                              useEmail
                                  ? Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text("Adresse email",
                                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                                        const SizedBox(height: 8),
                                        TextFormField(
                                          controller: emailController,
                                          keyboardType: TextInputType.emailAddress,
                                          decoration: InputDecoration(
                                            prefixIcon:
                                                Icon(Icons.email, color: Colors.blue.shade700),
                                            hintText: "exemple@email.com",
                                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                          ),
                                          validator: (value) {
                                            if (value == null || value.isEmpty) return "Email obligatoire.";
                                            if (!value.contains("@") || !value.contains(".")) {
                                              return "Email invalide.";
                                            }
                                            return null;
                                          },
                                        ),
                                      ],
                                    )
                                  : Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text("Numéro de téléphone",
                                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                                        const SizedBox(height: 8),
                                        TextFormField(
                                          controller: phoneController,
                                          keyboardType: TextInputType.phone,
                                          decoration: InputDecoration(
                                            prefixIcon: Icon(Icons.phone, color: Colors.blue.shade700),
                                            hintText: "Votre numéro",
                                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                          ),
                                          validator: (value) => value!.isEmpty ? "Numéro requis." : null,
                                        ),
                                      ],
                                    ),

                              const SizedBox(height: 20),

                              // Mot de passe
                              const Text("Mot de passe",
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: passwordController,
                                obscureText: obscurePassword,
                                decoration: InputDecoration(
                                  prefixIcon: Icon(Icons.lock, color: Colors.blue.shade700),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      obscurePassword ? Icons.visibility_off : Icons.visibility,
                                      color: Colors.grey,
                                    ),
                                    onPressed: () => setState(() => obscurePassword = !obscurePassword),
                                  ),
                                  hintText: "Entrez votre mot de passe",
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                validator: _validatePassword,
                              ),

                              const SizedBox(height: 30),

                              // 🔵 BOUTON GRADIENT
                              GestureDetector(
                                onTap: registration,
                                child: Container(
                                  height: 55,
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color.fromARGB(255, 24, 114, 187),
                                        Color.fromARGB(255, 10, 66, 150),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Center(
                                    child: Text(
                                      "S'inscrire",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 20),

                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Text("Déjà un compte ? ", style: TextStyle(fontSize: 15)),
                                  GestureDetector(
                                    onTap: () {
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(builder: (context) => const Login()),
                                      );
                                    },
                                    child: const Text(
                                      "Se connecter",
                                      style: TextStyle(
                                        color: Color(0xFF0D47A1),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 60),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
