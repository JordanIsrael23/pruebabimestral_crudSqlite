import 'package:flutter/material.dart';
import '../models/pacientes.dart';
import '../services/pacientes_service.dart';

class PacientesForm extends StatefulWidget {
  final Paciente? paciente;

  const PacientesForm({
    super.key,
    this.paciente
  });

  @override 
  State<PacientesForm> createState() => _PacientesForm();

}

class _PacientesForm extends State<PacientesForm>{
  final _nombreController = TextEditingController();
  final _correoController = TextEditingController();

  bool _guardando = false;
  String _error = '';

  @override 
  void dispose(){
    _nombreController.dispose();
    _correoController.dispose();
    super.dispose();
  }

  @override
  void initState(){
    super.initState();
    _nombreController.text = widget.paciente?.nombre ?? '';
    _correoController.text = widget.paciente?.correo ?? '';
  }

  Future<void> _guardandoDatos() async{
    setState(() {
      _guardando = true;
      _error = '';
    });

    final nombre = _nombreController.text.trim();
    final correo = _correoController.text.trim();

    if(nombre.isEmpty || correo.isEmpty){
      setState(() {
        _error = 'Los campos no pueden estar vacios';
        _guardando = false;
      });
      return;
    }

    try{
      if(widget.paciente == null){
        await PacienteService.createPaciente(Paciente(nombre: nombre, correo: correo));
      }else{
        await PacienteService.updatePaciente(Paciente(id: widget.paciente!.id, nombre: nombre, correo: correo));
      }
      if (mounted) {
        Navigator.pop(context, true);
      }
    }catch(e){
      setState(() {
        _error = 'Error al guardar paciente: $e';
        _guardando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.paciente == null ? 'Agregar Paciente' : 'Editar Paciente'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _nombreController,
                decoration: const InputDecoration(
                  labelText: 'Nombre',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _correoController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Correo',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
              ),
              const SizedBox(height: 20),
              if(_error.isNotEmpty)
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