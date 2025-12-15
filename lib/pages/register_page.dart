// ===============================================================
//  REGISTRO DE EMPRESAS - register_page.dart
//  Flutter + Firebase (Auth + Firestore)
// ===============================================================

// ---------------------------------------------------------------
// 📦 IMPORTS
// ---------------------------------------------------------------
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Página destino luego del registro
import 'business_admin_page.dart';

// ===============================================================
//  WIDGET PRINCIPAL
// ===============================================================
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

// ===============================================================
//  STATE
// ===============================================================
class _RegisterPageState extends State<RegisterPage> {
  // -------------------------------------------------------------
  // 📝 CONTROLADORES
  // -------------------------------------------------------------
  final TextEditingController businessNameCtrl = TextEditingController();
  final TextEditingController emailCtrl = TextEditingController();
  final TextEditingController passwordCtrl = TextEditingController();
  final TextEditingController phoneCtrl = TextEditingController();
  final TextEditingController addressCtrl = TextEditingController();
  final TextEditingController descriptionCtrl = TextEditingController();

  // Plan seleccionado
  String selectedPlan = "basic"; // basic | premium

  bool loading = false;

  // =============================================================
  // 🚀 REGISTRO DE EMPRESA
  // =============================================================
  Future<void> registerCompany() async {
    // ---------------- VALIDACIONES ----------------
    if (businessNameCtrl.text.trim().isEmpty ||
        emailCtrl.text.trim().isEmpty ||
        passwordCtrl.text.length < 6 ||
        phoneCtrl.text.trim().isEmpty ||
        addressCtrl.text.trim().isEmpty) {
      _showMessage("❌ Completa todos los campos (contraseña mínimo 6)");
      return;
    }

    setState(() => loading = true);

    try {
      // ---------------------------------------------------------
      // 1️⃣ CREAR USUARIO EN FIREBASE AUTH
      // ---------------------------------------------------------
      UserCredential credential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailCtrl.text.trim(),
        password: passwordCtrl.text.trim(),
      );

      final String userId = credential.user!.uid;

      // ---------------------------------------------------------
      // 2️⃣ GUARDAR PERFIL DE EMPRESA EN FIRESTORE
      // ---------------------------------------------------------
      await FirebaseFirestore.instance
          .collection("companies")
          .doc(userId)
          .set({
        "userId": userId,
        "businessName": businessNameCtrl.text.trim(),
        "email": emailCtrl.text.trim(),
        "phone": phoneCtrl.text.trim(),
        "address": addressCtrl.text.trim(),
        "description": descriptionCtrl.text.trim(),
        "plan": selectedPlan,

        // Permisos por plan
        "maxImages": selectedPlan == "basic" ? 5 : 10,
        "videoAllowed": selectedPlan == "premium",

        // Metadata
        "createdAt": FieldValue.serverTimestamp(),
        "active": true,
      });

      // ---------------------------------------------------------
      // 3️⃣ IR AL PANEL DE ADMINISTRACIÓN
      // ---------------------------------------------------------
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => BusinessAdminPage(userId: userId),
        ),
      );
    } on FirebaseAuthException catch (e) {
      // Errores comunes controlados
      String msg = "Error al registrar";

      if (e.code == "email-already-in-use") {
        msg = "❌ El correo ya está registrado";
      } else if (e.code == "invalid-email") {
        msg = "❌ Correo inválido";
      } else if (e.code == "weak-password") {
        msg = "❌ Contraseña muy débil";
      }

      _showMessage(msg);
    } catch (e) {
      _showMessage("❌ Error inesperado: $e");
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  // =============================================================
  // 🧠 MENSAJES
  // =============================================================
  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  // =============================================================
  // 🖥️ UI
  // =============================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Registrar empresa"),
        backgroundColor: Colors.orange,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Registro de empresas",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 25),

            _input("Nombre del negocio", businessNameCtrl),
            _input("Correo electrónico", emailCtrl,
                type: TextInputType.emailAddress),
            _input("Contraseña (mín. 6)", passwordCtrl, obscure: true),
            _input("Teléfono", phoneCtrl, type: TextInputType.phone),
            _input("Dirección", addressCtrl),
            _input("Descripción", descriptionCtrl, maxLines: 3),

            const SizedBox(height: 20),

            const Text(
              "Selecciona un plan",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            RadioListTile<String>(
              title: const Text("Plan Básico (5 imágenes)"),
              value: "basic",
              groupValue: selectedPlan,
              onChanged: (v) => setState(() => selectedPlan = v!),
            ),

            RadioListTile<String>(
              title: const Text("Plan Premium (10 imágenes + video)"),
              value: "premium",
              groupValue: selectedPlan,
              onChanged: (v) => setState(() => selectedPlan = v!),
            ),

            const SizedBox(height: 25),

            loading
                ? const Center(child: CircularProgressIndicator())
                : SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: registerCompany,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                      child: const Text(
                        "Registrar empresa",
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }

  // =============================================================
  // 🔁 CAMPO REUTILIZABLE
  // =============================================================
  Widget _input(
    String label,
    TextEditingController controller, {
    bool obscure = false,
    int maxLines = 1,
    TextInputType type = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          obscureText: obscure,
          maxLines: maxLines,
          keyboardType: type,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 15),
      ],
    );
  }
}

