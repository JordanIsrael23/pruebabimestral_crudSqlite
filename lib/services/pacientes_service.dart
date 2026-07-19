import '../models/pacientes.dart';
import 'db_helper.dart';

class PacienteService{
  static String _tabla = 'pacientes';

  // Create
  static Future<int> createPaciente(Paciente paciente) async{
    final db = await DbHelper.db;
    final id = await db!.insert(_tabla, paciente.toMap());
    return Paciente(id: id, nombre: paciente.nombre, correo: paciente.correo).id!;
  }

  // READ 
  static Future<List<Paciente>> getPacientes() async{
    final db = await DbHelper.db;
    final List<Map<String, dynamic>> maps = await db!.query(_tabla,orderBy: 'nombre ASC');
    return maps.map((map)=> Paciente.fromMap(map)).toList();
  }

  // REad by ID
  static Future<Paciente?> getPacientebyID(int id) async{
    final db = await DbHelper.db;
    final List<Map<String, dynamic>> maps = await db!.query(
      _tabla,
      where: 'id = ?',
      whereArgs: [id]
    );
    if(maps.isNotEmpty){
      return Paciente.fromMap(maps.first);
    }
    return null;
  }

  // UPdate
  static Future<int> updatePaciente(Paciente paciente) async{
    final db = await DbHelper.db;
    return await db!.update(
      _tabla, 
      paciente.toMap(),
      where: 'id = ?',
      whereArgs: [paciente.id]
    );
  }

  // Delete
  static Future<int> deletePaciente(int id) async{
    final db = await DbHelper.db;
    return await db!.delete(
      _tabla,
      where: 'id = ?',
      whereArgs: [id]
    );
  }
}