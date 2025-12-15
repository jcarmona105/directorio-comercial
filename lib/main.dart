import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:url_launcher/url_launcher_string.dart';

// PÁGINAS
import 'package:directorio_comercial/pages/login_page.dart';
import 'package:directorio_comercial/pages/register_page.dart'; // empresas (planes)
import 'package:directorio_comercial/pages/user_register_page.dart'; // usuario clasificados gratis
import 'package:directorio_comercial/pages/classifieds_page.dart';
import 'package:directorio_comercial/pages/business_admin_page.dart';


// ===========================================================
// MAIN - INICIALIZACIÓN FIREBASE
// ===========================================================
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const DirectorioComercialApp());
}


// ===========================================================
// APP PRINCIPAL
// ===========================================================
class DirectorioComercialApp extends StatelessWidget {
  const DirectorioComercialApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Directorio Comercial',
      debugShowCheckedModeBanner: false,

      // RUTAS CLARAS
      routes: {
        '/login': (_) => const LoginPage(),
        '/register': (_) => const UserRegisterPage(), // usuarios clasificados gratis
        '/company-register': (_) => const RegisterPage(), // empresas (elige plan)
        '/classifieds': (_) => const ClassifiedsPage(),
        '/business-panel': (_) => const BusinessAdminPage(),
      },

      home: const HomePage(),
    );
  }
}


// ===========================================================
// HOME PAGE
// ===========================================================
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  double opacity = 0;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 300), () {
      setState(() => opacity = 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff7f1f6),
      body: SingleChildScrollView(
        child: Column(
          children: [
            buildTopBar(),
            buildHeader(),
            buildHeroSection(),
            const SizedBox(height: 20),
            buildBusinessCards(),
            const SizedBox(height: 40),
            buildFooter(),
          ],
        ),
      ),
    );
  }

  // ===========================================================
  // TOP BAR
  // ===========================================================
  Widget buildTopBar() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 960;
        final double searchWidth =
            isCompact ? constraints.maxWidth : constraints.maxWidth * 0.45;

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          color: Colors.white,
          child: Wrap(
            spacing: 16,
            runSpacing: 14,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment:
                isCompact ? WrapAlignment.start : WrapAlignment.spaceBetween,
            children: [
              _buildLogoSection(),
              _buildSearchSection(
                isMobile: isCompact,
                maxWidth: searchWidth,
              ),
              _buildLoginButtons(isMobile: isCompact),
            ],
          ),
        );
      },
    );
  }

  // LOGO
  Widget _buildLogoSection() {
    return Row(
      children: [
        Image.asset(
          "assets/images/logo.jpg",
          height: 60,
        ),
        const SizedBox(width: 15),
        const Text(
          "Directorio Comercial",
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  // BUSCADOR
  Widget _buildSearchSection(
      {required bool isMobile, required double maxWidth}) {
    double width = maxWidth;
    if (!isMobile) {
      if (width < 320) width = 320;
      if (width > 640) width = 640;
    }

    return SizedBox(
      width: width,
      child: Row(
        children: [
          const Expanded(
            child: TextField(
              decoration: InputDecoration(
                hintText: "Buscar negocio o servicio",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(25)),
                ),
                suffixIcon: Icon(Icons.search),
              ),
            ),
          ),
          const SizedBox(width: 10),
          ElevatedButton(
            onPressed: () {},
            child: const Text("Buscar"),
          ),
        ],
      ),
    );
  }

  // BOTONES
  Widget _buildLoginButtons({required bool isMobile}) {
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      alignment: isMobile ? WrapAlignment.start : WrapAlignment.end,
      children: [
        OutlinedButton(
          onPressed: () => Navigator.pushNamed(context, '/login'),
          child: const Text("Iniciar sesión"),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pushNamed(context, '/register'),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
          child: const Text("Registrarme (Clasificados Gratis)"),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pushNamed(context, '/company-register'),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade50),
          child: const Text("Registrar mi empresa"),
        ),
        OutlinedButton(
          onPressed: () => Navigator.pushNamed(context, '/classifieds'),
          child: const Text("Ver clasificados"),
        ),
      ],
    );
  }

  // HEADER
  Widget buildHeader() {
    return Container(
      padding: const EdgeInsets.all(12),
      color: const Color(0xffff9662),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          MenuButton("Inicio"),
          MenuButton("Categorías"),
          MenuButton("Ofertas"),
          MenuButton("Contacto"),
        ],
      ),
    );
  }

  // HERO
  Widget buildHeroSection() {
    return Container(
      height: 300,
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage("assets/images/yumbo-valle-del-cauca.webp"),
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        alignment: Alignment.center,
        color: Colors.black54,
        child: AnimatedOpacity(
          duration: const Duration(seconds: 2),
          opacity: opacity,
          child: const Text(
            "Encuentra negocios y servicios cerca de ti",
            style: TextStyle(fontSize: 28, color: Colors.white),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  // TARJETAS DEMO
  Widget buildBusinessCards() {
    return Wrap(
      spacing: 20,
      runSpacing: 20,
      children: dummyBusinesses.map((b) {
        return InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => BusinessDetailScreen(business: b),
              ),
            );
          },
          child: Container(
            width: 300,
            color: Colors.white,
            child: Column(
              children: [
                Image.asset(b.coverImage, height: 150, fit: BoxFit.cover),
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Text(
                    b.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  // FOOTER
  Widget buildFooter() {
    return Container(
      padding: const EdgeInsets.all(30),
      color: Colors.black87,
      width: double.infinity,
      child: const Text(
        "(c) 2025 Directorio Comercial",
        style: TextStyle(color: Colors.white70),
        textAlign: TextAlign.center,
      ),
    );
  }
}


// ===========================================================
// MODELOS Y COMPONENTES
// ===========================================================
class MenuButton extends StatelessWidget {
  final String text;
  const MenuButton(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Text(text, style: const TextStyle(color: Colors.white)),
    );
  }
}

class Business {
  final String id;
  final String name;
  final String coverImage;
  final String phone;
  final bool isPremium;

  Business({
    required this.id,
    required this.name,
    required this.coverImage,
    required this.phone,
    this.isPremium = false,
  });
}

final dummyBusinesses = [
  Business(
    id: "1",
    name: "Panadería El Trigal",
    coverImage: "assets/images/panaderia.jpg",
    phone: "573001234567",
    isPremium: true,
  ),
];

class BusinessDetailScreen extends StatelessWidget {
  final Business business;
  const BusinessDetailScreen({super.key, required this.business});

  Future<void> _openWhatsApp() async {
    await launchUrlString("https://wa.me/${business.phone}");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(business.name)),
      body: Center(
        child: ElevatedButton(
          onPressed: _openWhatsApp,
          child: const Text("Contactar por WhatsApp"),
        ),
      ),
    );
  }
}
