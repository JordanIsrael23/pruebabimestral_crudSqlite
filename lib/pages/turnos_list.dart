import 'package:flutter/material.dart';
import '../models/turnos.dart';
import '../services/turnos_service.dart';
import 'turnos_form.dart';

class TurnosPage extends StatefulWidget {
  const TurnosPage({super.key});

  @override
  State<TurnosPage> createState() => _TurnosPageState();
}

class _TurnosPageState extends State<TurnosPage> {
  // Cambiamos a Map para recibir la consulta combinada con nombres
  late Future<List<Map<String, dynamic>>> _turnosFuture;

  @override
  void initState() {
    super.initState();
    _refreshTurnos();
  }

  void _refreshTurnos() {
    setState(() {
      _turnosFuture = TurnoService.getTurnosDetallados();
    });
  }

  Future<void> _navigateToForm([Turno? turno]) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => TurnosForm(turno: turno)),
    );
    if (result == true) {
      _refreshTurnos();
    }
  }

  Future<void> _deleteTurno(int id) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Borrar turno'),
        content: const Text('¿Está seguro de que quiere eliminar este turno?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await TurnoService.deleteTurno(id);
        _refreshTurnos();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Turno borrado')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lista de Turnos'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshTurnos,
          ),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _turnosFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error: ${snapshot.error}',
                style: const TextStyle(color: Colors.red),
              ),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Turnos no encontrados'));
          } else {
            final turnos = snapshot.data!;
            return ListView.builder(
              itemCount: turnos.length,
              itemBuilder: (context, index) {
                final turno = turnos[index];
                final int idTurno = turno['id'];
                
                // Mapear los datos de la consulta para poder editar si es necesario
                final turnoObjeto = Turno(
                  id: idTurno,
                  fecha: DateTime.parse(turno['fecha']),
                  id_paciente: turno['id_paciente'] ?? 0,
                  id_doctor: turno['id_doctor'] ?? 0,
                );

                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  elevation: 2,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                      child: Icon(
                        Icons.calendar_today,
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                    ),
                    title: Text(
                      'Paciente: ${turno['paciente_nombre'] ?? 'Desconocido'}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Doctor: ${turno['doctor_nombre'] ?? 'Desconocido'}'),
                        Text('Fecha: ${turno['fecha']}'),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _navigateToForm(turnoObjeto),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteTurno(idTurno),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          }
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToForm(),
        tooltip: 'Agregar Turno',
        child: const Icon(Icons.add),
      ),
    );
  }
}
