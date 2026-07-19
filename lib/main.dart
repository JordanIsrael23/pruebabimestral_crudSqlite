import 'package:arcosjordan_crudsqlite/pages/pacientes_list.dart';
import 'package:flutter/material.dart';
import 'db_init.dart';
import 'package:arcosjordan_crudsqlite/pages/doctores_list.dart';
import 'package:arcosjordan_crudsqlite/pages/turnos_list.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  initDb();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Consultorio Médico',
      theme: ThemeData(
        colorScheme: .fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MenuPage(),
    );
  }
}

class MenuPage extends StatelessWidget {
  const MenuPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Menú Principal - Consultorio'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Botón para Pacientes
            ElevatedButton.icon(
              icon: const Icon(Icons.people, size: 28),
              label: const Text('Gestionar Pacientes', style: TextStyle(fontSize: 18)),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 20),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const PacientesPage()),
                );
              },
            ),
            const SizedBox(height: 20),
            
            // Botón para Doctores
            ElevatedButton.icon(
              icon: const Icon(Icons.medical_services, size: 28),
              label: const Text('Gestionar Doctores', style: TextStyle(fontSize: 18)),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 20),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const DoctoresPage()),
                );
              },
            ),
            const SizedBox(height: 20),
            // Botón para Turnos
            ElevatedButton.icon(
              icon: const Icon(Icons.calendar_today, size: 28),
              label: const Text('Agendar Turnos', style: TextStyle(fontSize: 18)),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 20),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const TurnosPage()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}