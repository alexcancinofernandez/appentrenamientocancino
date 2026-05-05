import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RutinasScreen extends StatelessWidget {
  const RutinasScreen({super.key});

  void _mostrarDialog(BuildContext context, {DocumentSnapshot? doc}) {
    final nombreCtrl    = TextEditingController(text: doc?['nombre']       ?? '');
    final seriesCtrl    = TextEditingController(text: doc?['series']?.toString() ?? '');
    final duracionCtrl  = TextEditingController(text: doc?['duracion']?.toString() ?? '');
    final volumenCtrl   = TextEditingController(text: doc?['volumen']?.toString() ?? '');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(
          doc == null ? 'Nueva Rutina' : 'Editar Rutina',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Nombre
              TextField(
                controller: nombreCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nombre de la rutina',
                  prefixIcon: Icon(Icons.fitness_center),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),

              // Series
              TextField(
                controller: seriesCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Número de series',
                  prefixIcon: Icon(Icons.repeat),
                  border: OutlineInputBorder(),
                  suffixText: 'series',
                ),
              ),
              const SizedBox(height: 12),

              // Duración
              TextField(
                controller: duracionCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Duración',
                  prefixIcon: Icon(Icons.timer),
                  border: OutlineInputBorder(),
                  suffixText: 'min',
                ),
              ),
              const SizedBox(height: 12),

              // Volumen total
              TextField(
                controller: volumenCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Volumen total',
                  prefixIcon: Icon(Icons.monitor_weight),
                  border: OutlineInputBorder(),
                  suffixText: 'kg',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
            onPressed: () {
              if (nombreCtrl.text.trim().isEmpty) return;

              final data = {
                'nombre'   : nombreCtrl.text.trim(),
                'series'   : int.tryParse(seriesCtrl.text.trim()) ?? 0,
                'duracion' : int.tryParse(duracionCtrl.text.trim()) ?? 0,
                'volumen'  : double.tryParse(volumenCtrl.text.trim()) ?? 0.0,
                'creadoEn' : FieldValue.serverTimestamp(),
              };

              if (doc == null) {
                FirebaseFirestore.instance.collection('rutinas').add(data);
              } else {
                doc.reference.update(data);
              }

              Navigator.pop(context);
            },
            child: const Text('Guardar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _confirmarEliminar(BuildContext context, DocumentSnapshot doc) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar rutina'),
        content: Text('¿Seguro que quieres eliminar "${doc['nombre']}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              doc.reference.delete();
              Navigator.pop(context);
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _datoChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _rutinaCard(BuildContext context, DocumentSnapshot doc) {
    final nombre   = doc['nombre']   ?? 'Sin nombre';
    final series   = doc['series']   ?? 0;
    final duracion = doc['duracion'] ?? 0;
    final volumen  = doc['volumen']  ?? 0.0;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Encabezado con nombre y botones
            Row(
              children: [
                const Icon(Icons.fitness_center, color: Colors.deepPurple),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    nombre,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.blue),
                  onPressed: () => _mostrarDialog(context, doc: doc),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _confirmarEliminar(context, doc),
                ),
              ],
            ),
            const Divider(),

            // ✅ Wrap en vez de Row — se acomoda solo en móvil
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _datoChip(Icons.repeat,        '$series series',    Colors.orange),
                _datoChip(Icons.timer,          '$duracion min',     Colors.green),
                _datoChip(Icons.monitor_weight, '${volumen}kg vol.', Colors.indigo),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rutinas'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.deepPurple,
        onPressed: () => _mostrarDialog(context),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Nueva rutina', style: TextStyle(color: Colors.white)),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('rutinas')
            .orderBy('creadoEn', descending: false)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.fitness_center, size: 64, color: Colors.grey),
                  SizedBox(height: 12),
                  Text('No hay rutinas aún.', style: TextStyle(color: Colors.grey)),
                  Text('Toca + para agregar la primera.', style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.only(top: 12, bottom: 100),
            itemCount: docs.length,
            itemBuilder: (context, i) => _rutinaCard(context, docs[i]),
          );
        },
      ),
    );
  }
}