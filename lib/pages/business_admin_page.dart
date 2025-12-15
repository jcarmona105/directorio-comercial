// ===============================================================
//  BUSINESS ADMIN PAGE (Panel de administración)
//  Explicado paso a paso para que aprendas todo.
// ===============================================================

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class BusinessAdminPage extends StatefulWidget {
  final String? userId;

  // userId es opcional porque en modo demo vale null
  const BusinessAdminPage({super.key, this.userId});

  @override
  State<BusinessAdminPage> createState() => _BusinessAdminPageState();
}

class _BusinessAdminPageState extends State<BusinessAdminPage> {
  Map<String, dynamic>? companyData; // Datos del negocio cargados desde Firestore
  bool loading = true;



  // =============================================================
  //  FUNCIÓN: OBTENER DATOS DE FIRESTORE (negocio)
  // =============================================================
  Future<void> loadCompanyData() async {
    if (widget.userId == null) {
      setState(() => loading = false);
      return;
    }

    try {
      DocumentSnapshot snap = await FirebaseFirestore.instance
          .collection("companies")
          .doc(widget.userId)
          .get();

      if (snap.exists) {
        companyData = snap.data() as Map<String, dynamic>;
      }
    } catch (e) {
      print("Error cargando datos de empresa: $e");
    }

    setState(() => loading = false);
  }



  @override
  void initState() {
    super.initState();
    loadCompanyData();
  }



  // =============================================================
  //  INTERFAZ DEL PANEL DE ADMINISTRACIÓN
  // =============================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Panel de administración"),
        backgroundColor: Colors.orange,
      ),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : buildContent(),
    );
  }



  // =============================================================
  // CONTENIDO DEL PANEL
  // =============================================================
  Widget buildContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // ---------------------------------------------------------
          // TITULO
          // ---------------------------------------------------------
          const Text(
            "Bienvenido al panel de empresas",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 10),

          // ---------------------------------------------------------
          // ID DEL USUARIO
          // ---------------------------------------------------------
          Text(
            "ID del usuario: ${widget.userId ?? 'Modo demo'}",
            style: const TextStyle(fontSize: 14),
          ),

          const SizedBox(height: 20),

          // ---------------------------------------------------------
          // MOSTRAR EL PLAN DEL NEGOCIO
          // ---------------------------------------------------------
          if (companyData != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.shade100,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                "Plan actual: ${companyData!['plan'] == 'premium' ? "Premium" : "Básico"}",
                style: const TextStyle(fontSize: 16),
              ),
            ),

            const SizedBox(height: 20),
          ],

          // ---------------------------------------------------------
          // BOTÓN: Subir imágenes
          // ---------------------------------------------------------
          ElevatedButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Aquí se agregará la función de subir imágenes."),
                ),
              );
            },
            child: const Text("Subir imágenes del negocio"),
          ),

          const SizedBox(height: 15),

          // ---------------------------------------------------------
          // BOTÓN: Subir video (solo premium)
          // ---------------------------------------------------------
          ElevatedButton(
            onPressed: companyData?['videoAllowed'] == true
                ? () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Aquí se agregará la función de subir video."),
                      ),
                    );
                  }
                : null, // Si NO es premium queda deshabilitado
            style: ElevatedButton.styleFrom(
              backgroundColor: companyData?['videoAllowed'] == true
                  ? Colors.orange
                  : Colors.grey,
            ),
            child: const Text("Subir video (Premium)"),
          ),

          const SizedBox(height: 15),

          // ---------------------------------------------------------
          // BOTÓN: Editar información del negocio
          // ---------------------------------------------------------
          ElevatedButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Aquí se agregará la edición del negocio."),
                ),
              );
            },
            child: const Text("Editar información del negocio"),
          ),

          const SizedBox(height: 30),

          // ---------------------------------------------------------
          // MOSTRAR INFO COMPLETA (para verificar)
          // ---------------------------------------------------------
          if (companyData != null) ...[
            const Text(
              "Datos del negocio:",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            Text("Nombre: ${companyData!['businessName']}"),
            Text("Email: ${companyData!['email']}"),
            Text("Teléfono: ${companyData!['phone']}"),
            Text("Dirección: ${companyData!['address']}"),
            Text("Descripción: ${companyData!['description']}"),
            Text("Imágenes permitidas: ${companyData!['maxImages']}"),
          ],
        ],
      ),
    );
  }
}
