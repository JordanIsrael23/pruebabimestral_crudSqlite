import 'package:flutter/material.dart';
import '../models/doctores.dart';
import '../services/doctores_service.dart';

class DoctoresForm extends StatefulWidget {
  final Doctor? doctor;

  const DoctoresForm({
    super.key,
    this.doctor
  });

  @override 
  State<DoctoresForm> createState() => _DoctoresForm();

}

class _DoctoresForm extends State<DoctoresForm>{
  final _nombreController = TextEditingController();
  final _especialidadController = TextEditingController();

  bool _guardando = false;
  String _error = '';

  @override 
  void dispose(){
    _nombreController.dispose();
    _especialidadController.dispose();
    super.dispose();
  }

  @override
  void initState(){
    super.initState();
    _nombreController.text = widget.doctor?.nombre ?? '';
    _especialidadController.text = widget.doctor?.especialidad ?? '';
  }

  Future<void> _guardandoDatos() async{
    setState(() {
      _guardando = true;
      _error = '';
    });

    final nombre = _nombreController.text.trim();
    final especialidad = _especialidadController.text.trim();

    if(nombre.isEmpty || especialidad.isEmpty){
      setState(() {
        _error = 'Los campos no pueden estar vacios';
        _guardando = false;
      });
      return;
    }

    try{
      if(widget.doctor == null){
        await DoctorService.createDoctor(Doctor(nombre: nombre, especialidad: especialidad));
      }else{
        await DoctorService.updateDoctor(Doctor(id: widget.doctor!.id, nombre: nombre, especialidad: especialidad));
      }
      if (mounted) {
        Navigator.pop(context, true);
      }
    }catch(e){
      setState(() {
        _error = 'Error al guardar doctor: $e';
        _guardando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.doctor == null ? 'Agregar Doctor' : 'Editar Doctor'),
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
                controller: _especialidadController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Especialidad',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.health_and_safety),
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