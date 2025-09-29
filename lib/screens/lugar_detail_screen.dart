import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/lugar.dart';

class LugarDetailScreen extends StatelessWidget {
  final Lugar lugar;

  const LugarDetailScreen({super.key, required this.lugar});

  @override
  Widget build(BuildContext context) {
    Widget _buildImage() {
      if (lugar.imagen.isNotEmpty) {
        try {
          final bytes = base64Decode(lugar.imagen);
          return ClipRRect(
            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
            child: Image.memory(
              bytes,
              width: double.infinity,
              height: 220,
              fit: BoxFit.cover,
            ),
          );
        } catch (_) {
          // Si no es Base64 válido, mostramos fallback
        }
      }

      return Container(
        width: double.infinity,
        height: 220,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
        ),
        child: const Center(
          child: Icon(Icons.image_not_supported, size: 72, color: Colors.grey),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(lugar.nombre),
        centerTitle: true,
        elevation: 2,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildImage(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 18.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lugar.nombre,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.location_on, size: 18, color: Colors.grey),
                      const SizedBox(width: 6),
                      Text(
                        lugar.ciudad,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey[700]),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Descripción',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    lugar.descripcion,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
