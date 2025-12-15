import 'package:flutter/material.dart';

/// ------------------------------------------------------------
///  COMPANY DASHBOARD PAGE
///  Esta pantalla será el panel principal de la empresa.
///  Aquí el usuario podrá subir imágenes, logo, editar texto, etc.
/// ------------------------------------------------------------
class CompanyDashboardPage extends StatelessWidget {
  final String userId;

  /// userId = ID del documento de Firestore de la empresa
  const CompanyDashboardPage({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Panel de empresa"),
        backgroundColor: Colors.orange,
      ),

      /// El contenido está dentro de un ScrollView
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              //----------------------------------------------------
              // SECCIÓN 1: BIENVENIDA
              //----------------------------------------------------
              const Text(
                "Bienvenido al panel de administración",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),

              Text(
                "Usuario: $userId",
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),

              const SizedBox(height: 25),

              //----------------------------------------------------
              // SECCIÓN 2: EDITAR LOGO
              //----------------------------------------------------
              _buildSectionButton(
                icon: Icons.image,
                text: "Cambiar logo",
                onTap: () {
                  // Aquí agregaremos la función de subir logo
                },
              ),

              //----------------------------------------------------
              // SECCIÓN 3: EDITAR INFORMACIÓN BÁSICA
              //----------------------------------------------------
              _buildSectionButton(
                icon: Icons.text_fields,
                text: "Editar descripción del negocio",
                onTap: () {
                  // Aquí agregaremos formulario de edición
                },
              ),

              //----------------------------------------------------
              // SECCIÓN 4: GALERÍA DE IMÁGENES
              //----------------------------------------------------
              _buildSectionButton(
                icon: Icons.photo_library,
                text: "Administrar imágenes de la galería",
                onTap: () {
                  // Aquí abriremos la pantalla para subir imagenes
                },
              ),

              //----------------------------------------------------
              // SECCIÓN 5: UBICACIÓN DEL NEGOCIO
              //----------------------------------------------------
              _buildSectionButton(
                icon: Icons.location_on,
                text: "Editar ubicación",
                onTap: () {
                  // Aquí agregaremos Google Maps
                },
              ),

              //----------------------------------------------------
              // SECCIÓN 6: VIDEO (SOLO PREMIUM)
              //----------------------------------------------------
              _buildSectionButton(
                icon: Icons.video_call,
                text: "Subir video promocional (Premium)",
                onTap: () {
                  // Aquí subiremos video a Firebase Storage
                },
              ),

            ],
          ),
        ),
      ),
    );
  }

  /// ------------------------------------------------------------
  /// WIDGET REUTILIZABLE PARA LOS BOTONES DEL PANEL
  /// ------------------------------------------------------------
  Widget _buildSectionButton({
    required IconData icon,
    required String text,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 15),
      
      child: ListTile(
        leading: Icon(icon, size: 30, color: Colors.orange),
        title: Text(text, style: const TextStyle(fontSize: 16)),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: onTap,
      ),
    );
  }
}
