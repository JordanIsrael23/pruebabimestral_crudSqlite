import 'package:flutter/material.dart';
import '../models/turnos.dart';
import '../models/pacientes.dart';
import '../models/doctores.dart';
import '../services/turnos_service.dart';
import '../services/pacientes_service.dart';
import '../services/doctores_service.dart';

class TurnosForm extends StatefulWidget {
  final Turno? turno;

  const TurnosForm({super.key, this.turno});

  @override
  State<TurnosForm> createState() => _TurnosFormState();
}

class _TurnosFormState extends State<TurnosForm> {
  List<Paciente> _pacientes = [];
  List<Doctor> _doctores = [];
  int? _selectedPacienteId;
  int? _selectedDoctorId;
  DateTime _selectedFecha = DateTime.now();

  bool _cargando = true;
  bool _guardando = false;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _cargarCatalogos();
  }

  Future<void> _cargarCatalogos() async {
    try {
      final pacientes = await PacienteService.getPacientes();
      final doctores = await DoctorService.getDoctores();
      setState(() {
        _pacientes = pacientes;
        _doctores = doctores;
        
        if (widget.turno != null) {
          _selectedPacienteId = widget.turno!.id_paciente;
          _selectedDoctorId = widget.turno!.id_doctor;
          _selectedFecha = widget.turno!.fecha;
        } else {
          if (pacientes.isNotEmpty) _selectedPacienteId = pacientes.first.id;
          if (doctores.isNotEmpty) _selectedDoctorId = doctores.first.id;
        }
        _cargando = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Error al cargar catálogos: $e';
        _cargando = false;
      });
    }
  }

  Future<void> _seleccionarFecha(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedFecha,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (pickedDate != null) {
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_selectedFecha),
      );
      if (pickedTime != null) {
        setState(() {
          _selectedFecha = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );
        });
      }
    }
  }

  Future<void> _guardandoDatos() async {
    if (_selectedPacienteId == null || _selectedDoctorId == null) {
      setState(() {
        _error = 'Debe seleccionar un paciente y un doctor';
      });
      return;
    }

    setState(() {
      _guardando = true;
      _error = '';
    });

    final nuevoTurno = Turno(
      id: widget.turno?.id,
      fecha: _selectedFecha,
      id_paciente: _selectedPacienteId!,
      id_doctor: _selectedDoctorId!,
    );

    try {
      if (widget.turno == null) {
        await TurnoService.createTurno(nuevoTurno);
      } else {
        await TurnoService.updateTurno(nuevoTurno);
      }
      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      setState(() {
        _error = 'Error al guardar turno: $e';
        _guardando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.turno == null ? 'Agregar Turno' : 'Editar Turno'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Dropdown para Paciente
              DropdownButtonFormField<int>(
                value: _selectedPacienteId,
                decoration: const InputDecoration(
                  labelText: 'Paciente',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                items: _pacientes.map((p) {
                  return DropdownMenuItem<int>(
                    value: p.id,
                    child: Text(p.nombre),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedPacienteId = value;
                  });
                },
              ),
              const SizedBox(height: 16),
              // Dropdown para Doctor
              DropdownButtonFormField<int>(
                value: _selectedDoctorId,
                decoration: const InputDecoration(
                  labelText: 'Doctor',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.medical_services),
                ),
                items: _doctores.map((d) {
                  return DropdownMenuItem<int>(
                    value: d.id,
                    child: Text(d.nombre),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedDoctorId = value;
                  });
                },
              ),
              const SizedBox(height: 16),
              // Selección de fecha y hora
              ListTile(
                title: const Text('Fecha y Hora del Turno'),
                subtitle: Text(_selectedFecha.toString()),
                trailing: const Icon(Icons.calendar_today),
                shape: RoundedRectangleBorder(
                  side: const BorderSide(color: Colors.grey),
                  borderRadius: BorderRadius.circular(4),
                ),
                onTap: () => _seleccionarFecha(context),
              ),
              const SizedBox(height: 20),
              if (_error.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Text(
                    _error,
                    style: const TextStyle(color: Colors.red, fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                ),
              ElevatedButton(
                onPressed: _guardando ? null : _guardandoDatos,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _guardando
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Guardar', style: TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
