import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../database/db_helper.dart';
import '../models/lugar.dart';
import '../providers/theme_provider.dart';
import 'add_lugar_screen.dart';
import 'edit_lugar_screen.dart';
import 'lugar_detail_screen.dart'; // Importación necesaria para la navegación

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DbHelper dbHelper = DbHelper();
  List<Lugar> _lugares = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLugares();
  }

  // Carga inicial de los lugares desde la base de datos
  Future<void> _loadLugares() async {
    try {
      final lugares = await dbHelper.obtenerLugares();
      if (mounted) {
        setState(() {
          _lugares = lugares;
          _isLoading = false;
        });
      }
    } catch (e) {
      // Manejo de errores
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        print('Error al cargar lugares: $e'); 
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error al cargar lugares.')),
        );
      }
    }
  }

  // Navega a la pantalla para añadir un nuevo lugar
  void _navigateToAddLugar() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (ctx) => const AddLugarScreen()),
    );
    // Recargar la lista después de agregar un nuevo lugar
    _loadLugares();
  }

  // Navega a la pantalla para editar un lugar existente
  void _navigateToEditLugar(Lugar lugar, int index) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => EditLugarScreen(lugar: lugar, index: index),
      ),
    );
    // Recargar la lista después de editar
    _loadLugares();
  }

  // Muestra un diálogo de confirmación para eliminar un lugar
  void _confirmDeleteLugar(int index) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmar Eliminación'),
        content: const Text('¿Estás seguro de que quieres eliminar este lugar?'),
        actions: <Widget>[
          TextButton(
            child: const Text('Cancelar'),
            onPressed: () {
              Navigator.of(ctx).pop();
            },
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Eliminar', style: TextStyle(color: Colors.white)),
            onPressed: () {
              Navigator.of(ctx).pop();
              _deleteLugar(index);
            },
          ),
        ],
      ),
    );
  }

  // Elimina un lugar de la base de datos
  void _deleteLugar(int index) async {
    try {
      await dbHelper.eliminarLugar(index);
      _loadLugares();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Lugar eliminado correctamente.')),
        );
      }
    } catch (e) {
      if (mounted) {
        print('Error al eliminar lugar: $e'); 
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error al eliminar lugar.')),
        );
      }
    }
  }

  // Widget para construir cada tarjeta de lugar en el GridView
  Widget _buildLugarCard(Lugar lugar, int index, Color primaryColor) {
    // Intenta decodificar la imagen Base64
    Uint8List? imageBytes;
    try {
      if (lugar.imagen.isNotEmpty) {
        imageBytes = base64Decode(lugar.imagen);
      }
    } catch (_) {
      imageBytes = null;
    }

    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.all(8.0),
      child: InkWell(
        // *** NAVEGACIÓN ACTIVADA AQUÍ ***
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (ctx) => LugarDetailScreen(lugar: lugar)),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Imagen del Lugar
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: Container(
                height: 100, // Altura fija para la imagen
                width: double.infinity,
                color: Colors.grey.shade200,
                child: imageBytes != null
                    ? Image.memory(
                        imageBytes,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            const Center(child: Icon(Icons.image_not_supported, size: 40, color: Colors.grey)),
                      )
                    : const Center(child: Icon(Icons.image_not_supported, size: 40, color: Colors.grey)),
              ),
            ),
            // Detalles y Acciones
            Padding(
              padding: const EdgeInsets.only(left: 12.0, right: 8.0, top: 10.0, bottom: 4.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lugar.nombre,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.location_city, size: 16, color: primaryColor),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          lugar.ciudad,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey[700]),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Spacer(),
            // Fila de botones Editar/Eliminar
            Padding(
              padding: const EdgeInsets.only(left: 8.0, right: 8.0, bottom: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // Botón Editar
                  IconButton(
                    icon: Icon(Icons.edit, color: Colors.blue[600]),
                    // Usamos _lugares.indexOf(lugar) para obtener el índice actual en Hive
                    onPressed: () => _navigateToEditLugar(lugar, _lugares.indexOf(lugar)),
                    tooltip: 'Editar',
                  ),
                  // Botón Eliminar
                  IconButton(
                    icon: Icon(Icons.delete, color: Colors.red[600]),
                    // Usamos _lugares.indexOf(lugar) para obtener el índice actual en Hive
                    onPressed: () => _confirmDeleteLugar(_lugares.indexOf(lugar)),
                    tooltip: 'Eliminar',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget para mostrar cuando la lista de lugares está vacía
  Widget _buildEmptyState() {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isLight = themeProvider.currentTheme.computeLuminance() > 0.5;
    final primaryColor = isLight ? Colors.deepPurple : Colors.white;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.map_outlined, size: 100, color: primaryColor.withOpacity(0.5)),
          const SizedBox(height: 20),
          Text(
            '¡Aún no hay lugares guardados!',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: primaryColor.withOpacity(0.8),
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Usa el botón "+" para empezar.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: primaryColor.withOpacity(0.6),
                ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final primaryColor = themeProvider.currentTheme;
    
    // Comprobación de Luminosidad (para elegir el ícono)
    // Si la luminosidad es mayor a 0.5 (color claro), mostramos el sol.
    final bool isLightMode = primaryColor.computeLuminance() > 0.5; 

    // Determinar la cantidad de columnas para el GridView
    final isDesktop = MediaQuery.of(context).size.width > 900;
    final crossAxisCount = isDesktop ? 3 : 2;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Lugares'),
        centerTitle: true,
        backgroundColor: primaryColor,
        elevation: 4,
        actions: [
          // Botón para cambiar tema
          IconButton(
            icon: Icon(
              isLightMode ? Icons.nightlight_round : Icons.wb_sunny,
              color: isLightMode ? Colors.black : Colors.white,
            ),
            onPressed: () {
              themeProvider.changeTheme();
            },
          ),
        ],
      ),
      
      body: RefreshIndicator(
        onRefresh: _loadLugares,
        color: Colors.deepPurple,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _lugares.isEmpty
                ? _buildEmptyState()
                : Padding(
                    // Padding inferior para dejar espacio al FloatingActionButton
                    padding: const EdgeInsets.only(bottom: 96.0, top: 8.0, left: 8.0, right: 8.0),
                    child: GridView.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        childAspectRatio: 0.9, // Ajustado para que las tarjetas no sean demasiado altas
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                      ),
                      itemCount: _lugares.length,
                      itemBuilder: (ctx, index) {
                        return _buildLugarCard(_lugares[index], index, primaryColor);
                      },
                    ),
                  ),
      ),
      
      // Botón de acción flotante (Floating Action Button)
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _navigateToAddLugar,
        icon: const Icon(Icons.add),
        label: const Text('Agregar Lugar'),
        backgroundColor: Colors.deepPurple, // Forzado a un color visible
        foregroundColor: Colors.white,
        elevation: 10,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat, // Esquina inferior derecha
    );
  }
}
