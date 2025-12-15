import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/classified.dart';
import '../services/auth_service.dart';
import '../services/classifieds_service.dart';

class ClassifiedsPage extends StatefulWidget {
  const ClassifiedsPage({super.key});

  @override
  State<ClassifiedsPage> createState() => _ClassifiedsPageState();
}

class _ClassifiedsPageState extends State<ClassifiedsPage> {
  // SERVICES
  final _auth = AuthService();
  final _classifiedsService = ClassifiedsService();

  // CONTROLLERS
  final _titleCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  final _searchCtrl = TextEditingController();
  final _locationFilterCtrl = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  // STATE
  final List<String> _categories = const [
    'Servicios',
    'Empleo',
    'Vehiculos',
    'Vivienda',
    'Compra/Venta',
    'Educacion',
    'Otros',
  ];

  String? _selectedCategory;
  String? _filterCategory;
  bool _onlyMine = false;
  bool _saving = false;

  User? _user;
  StreamSubscription<User?>? _authSub;

  @override
  void initState() {
    super.initState();
    _user = _auth.currentUser;
    _authSub = _auth.authStateChanges.listen((u) {
      if (mounted) setState(() => _user = u);
    });
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _titleCtrl.dispose();
    _descriptionCtrl.dispose();
    _locationCtrl.dispose();
    _priceCtrl.dispose();
    _contactCtrl.dispose();
    _searchCtrl.dispose();
    _locationFilterCtrl.dispose();
    super.dispose();
  }

  Future<void> _createClassified() async {
    if (!_formKey.currentState!.validate()) return;

    if (_user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Debes iniciar sesion para publicar')),
      );
      return;
    }

    setState(() => _saving = true);

    try {
      await _classifiedsService.createClassified(
        title: _titleCtrl.text.trim(),
        description: _descriptionCtrl.text.trim(),
        category: _selectedCategory!,
        location: _locationCtrl.text.trim().isEmpty
            ? null
            : _locationCtrl.text.trim(),
        price: _priceCtrl.text.trim(),
        contact: _contactCtrl.text.trim(),
        featured: false,
      );

      _titleCtrl.clear();
      _descriptionCtrl.clear();
      _locationCtrl.clear();
      _priceCtrl.clear();
      _contactCtrl.clear();
      _selectedCategory = null;

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Clasificado publicado correctamente')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al publicar: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _openCreateDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Publicar clasificado',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  _input(_titleCtrl, 'Titulo'),
                  _input(_descriptionCtrl, 'Descripcion', lines: 3),
                  _input(_priceCtrl, 'Precio (opcional)'),
                  DropdownButtonFormField<String>(
                    value: _selectedCategory,
                    decoration: const InputDecoration(
                      labelText: 'Categoria',
                      border: OutlineInputBorder(),
                    ),
                    items: _categories
                        .map((c) =>
                            DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedCategory = v),
                    validator: (v) => v == null ? 'Selecciona una categoria' : null,
                  ),
                  const SizedBox(height: 10),
                  _input(_locationCtrl, 'Ubicacion (opcional)'),
                  _input(_contactCtrl, 'Contacto'),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _saving ? null : _createClassified,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text(_saving ? 'Publicando...' : 'Publicar'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _input(TextEditingController c, String label, {int lines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: c,
        maxLines: lines,
        validator: (v) =>
            v == null || v.trim().isEmpty ? 'Requerido' : null,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget _buildList() {
    return StreamBuilder<List<Classified>>(
      stream: _classifiedsService.watchAll(), // TODOS visibles
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: Text('No se pudieron cargar los clasificados'),
          );
        }

        if (!snapshot.hasData ||
            snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final items = snapshot.data ?? [];
        final filtered = items.where((item) {
          final term = _searchCtrl.text.toLowerCase();
          final matchesSearch = term.isEmpty ||
              item.title.toLowerCase().contains(term) ||
              item.description.toLowerCase().contains(term);
          final matchesCategory =
              _filterCategory == null ||
                  _normalize(item.category) == _normalize(_filterCategory);
          final matchesOwner =
              !_onlyMine || (_user != null && item.ownerId == _user!.uid);
          return matchesSearch && matchesCategory && matchesOwner;
        }).toList();

        if (filtered.isEmpty) {
          return const Center(child: Text('No hay clasificados'));
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            int columns = 1;
            if (constraints.maxWidth >= 1100) {
              columns = 3;
            } else if (constraints.maxWidth >= 720) {
              columns = 2;
            }

            return GridView.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.6,
              ),
              itemCount: filtered.length,
              itemBuilder: (_, i) => _classifiedCard(filtered[i]),
            );
          },
        );
      },
    );
  }

  Widget _classifiedCard(Classified item) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.campaign, color: Colors.orange),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.description,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.orange.shade200),
                  ),
                  child: Text(
                    item.category ?? 'Sin categoria',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (item.location != null && item.location!.trim().isNotEmpty)
              Row(
                children: [
                  const Icon(Icons.location_on, size: 16, color: Colors.grey),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      item.location!,
                      style: const TextStyle(color: Colors.black54),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            if (item.contact != null && item.contact!.trim().isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  children: [
                    const Icon(Icons.phone, size: 16, color: Colors.grey),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        item.contact!,
                        style: const TextStyle(color: Colors.black54),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            if (item.price != null && item.price!.trim().isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  item.price!,
                  style: const TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _normalize(String? value) {
    final v = value?.toLowerCase().trim() ?? '';
    return v
        .replaceAll('á', 'a')
        .replaceAll('é', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ú', 'u')
        .replaceAll('ü', 'u')
        .replaceAll('ñ', 'n');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Clasificados'),
        backgroundColor: Colors.orange,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _searchCtrl,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        hintText: 'Buscar por título o descripción',
                        prefixIcon: Icon(Icons.search),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _filterCategory,
                            decoration: const InputDecoration(
                              labelText: 'Categoría',
                              border: OutlineInputBorder(),
                            ),
                            items: [
                              const DropdownMenuItem<String>(
                                value: null,
                                child: Text('Todas'),
                              ),
                              ..._categories
                                  .map((c) => DropdownMenuItem(
                                        value: c,
                                        child: Text(c),
                                      ))
                                  .toList(),
                            ],
                            onChanged: (v) => setState(() => _filterCategory = v),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: _buildList(),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: _user != null
          ? FloatingActionButton(
              backgroundColor: Colors.orange,
              onPressed: _openCreateDialog,
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}
