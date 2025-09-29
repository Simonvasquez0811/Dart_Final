import 'dart:convert';
import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/lugar.dart';
import 'add_lugar_screen.dart';
import 'edit_lugar_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DbHelper dbHelper = DbHelper();
  List<Lugar> lugares = [];
  bool _loading = true;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _cargarLugares();
  }

  Future<void> _cargarLugares() async {
    setState(() => _loading = true);
    final data = await dbHelper.obtenerLugares();
    setState(() {
      lugares = data;
      _loading = false;
    });
  }

  void _eliminarLugar(int index) async {
    await dbHelper.eliminarLugar(index);
    _cargarLugares();
  }

  List<Lugar> get _filtered {
    if (_query.isEmpty) return lugares;
    final q = _query.toLowerCase();
    return lugares.where((l) {
      return l.nombre.toLowerCase().contains(q) ||
          l.ciudad.toLowerCase().contains(q) ||
          l.descripcion.toLowerCase().contains(q);
    }).toList();
  }

  Future<bool?> _confirmDelete(BuildContext context, Lugar lugar) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar lugar'),
        content: Text('¿Deseas eliminar "${lugar.nombre}" de la lista?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Eliminar')),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.place_outlined, size: 84, color: theme.colorScheme.primary.withOpacity(0.15)),
            const SizedBox(height: 18),
            Text('Sin lugares guardados', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Añade lugares usando el botón + abajo.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () async {
                final result = await Navigator.push(context, MaterialPageRoute(builder: (_) => const AddLugarScreen()));
                if (result == true) _cargarLugares();
              },
              icon: const Icon(Icons.add),
              label: const Text('Agregar primer lugar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(BuildContext context, int index, Lugar lugar) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => EditLugarScreen(index: index, lugar: lugar)),
          );
          if (result == true) _cargarLugares();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: (lugar.imagen.isNotEmpty)
                    ? Image.memory(
                        base64Decode(lugar.imagen),
                        width: 84,
                        height: 84,
                        fit: BoxFit.cover,
                      )
                    : Container(
                        width: 84,
                        height: 84,
                        color: Colors.grey.shade100,
                        child: const Icon(Icons.image_not_supported, size: 40, color: Colors.grey),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(lugar.nombre, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Text(lugar.ciudad, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey[700])),
                    const SizedBox(height: 8),
                    Text(
                      lugar.descripcion,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.blue),
                    onPressed: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => EditLugarScreen(index: index, lugar: lugar)),
                      );
                      if (result == true) _cargarLugares();
                    },
                  ),
                  const SizedBox(height: 4),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () async {
                      final confirm = await _confirmDelete(context, lugar);
                      if (confirm == true) _eliminarLugar(index);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Guía Turística"),
        centerTitle: true,
        elevation: 2,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _cargarLugares,
            tooltip: 'Actualizar',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _cargarLugares,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Buscar por nombre, ciudad o descripción',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : (_filtered.isEmpty ? _buildEmptyState(context) : ListView.builder(
                      padding: const EdgeInsets.only(bottom: 92, top: 6),
                      itemCount: _filtered.length,
                      itemBuilder: (context, visibleIndex) {
                        final lugar = _filtered[visibleIndex];
                        final originalIndex = lugares.indexOf(lugar);
                        return _buildCard(context, originalIndex, lugar);
                      },
                    )),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddLugarScreen()),
          );
          if (result == true) _cargarLugares();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
