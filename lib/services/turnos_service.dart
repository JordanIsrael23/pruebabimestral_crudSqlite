import '../models/turnos.dart';
import 'db_helper.dart';

class TurnoService{
  static String _tabla = 'turnos';

  // Create
  static Future<int> createTurno(Turno turno) async{
    final db = await DbHelper.db;
    final id = await db!.insert(_tabla, turno.toMap());
    return Turno(id:id, fecha:turno.fecha, id_paciente: turno.id_paciente, id_doctor: turno.id_doctor).id!;
  }

  // Read
  static Future<List<Turno>> getTurnos()async{
    final db = await DbHelper.db;
    final List<Map<String, dynamic>> maps = await db!.query(_tabla, orderBy: 'fecha ASC');
    return maps.map((map)=> Turno.fromMap(map)).toList();
  }

  // Read by id
  static Future<Turno?> getTurnobyID(int id) async{
    final db = await DbHelper.db;
    final List<Map<String, dynamic>> maps = await db!.query(
      _tabla,
      where: 'id = ?',
      whereArgs: [id]
    );
    if(maps.isNotEmpty){
      return Turno.fromMap(maps.first);
    }
    return null;
  }

  //Update
  static Future<int> updateTurno(Turno turno) async{
    final db = await DbHelper.db;
    return await db!.update(
      _tabla,
      turno.toMap(),
      where: 'id = ?',
      whereArgs: [turno.id]
    );
  }

  // Delete
  static Future<int> deleteTurno (int id) async{
    final db = await DbHelper.db;
    return await db!.delete(
      _tabla,
      where: 'id = ?',
      whereArgs: [id]
    );
  }

  // Detalles
    static Future<List<Map<String, dynamic>>> getTurnosDetallados() async {
    final db = await DbHelper.db;
    return await db!.rawQuery('''
      SELECT t.id, t.fecha, t.id_paciente, t.id_doctor, p.nombre AS paciente_nombre, d.nombre AS doctor_nombre
      FROM turnos t
      INNER JOIN pacientes p ON t.id_paciente = p.id
      INNER JOIN doctores d ON t.id_doctor = d.id
      ORDER BY t.fecha ASC
    ''');
  }

}