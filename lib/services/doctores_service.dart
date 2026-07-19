import '../models/doctores.dart';
import 'db_helper.dart';

class DoctorService{
  static String _tabla = 'doctores'; 

  // Create
  static Future<int> createDoctor(Doctor doctor)async{
    final db = await DbHelper.db;
    final id = await db!.insert(_tabla, doctor.toMap());
    return Doctor(id:id, nombre: doctor.nombre, especialidad: doctor.especialidad).id!;
  }

  // Read
  static Future<List<Doctor>> getDoctores() async{
    final db = await DbHelper.db;
    final List<Map<String, dynamic>> maps = await db!.query(_tabla, orderBy: 'nombre ASC');
    return maps.map((map)=> Doctor.fromMap(map)).toList();
  }

  // read by id
  static Future<Doctor?> getDoctorbyID(int id) async{
    final db = await DbHelper.db;
    final List<Map<String, dynamic>> maps = await db!.query(
      _tabla,
      where: 'id = ?',
      whereArgs: [id]
    );
    if(maps.isNotEmpty){
      return Doctor.fromMap(maps.first);
    }
    return null;
  }

  // Update
  static Future<int> updateDoctor(Doctor doctor) async{
    final db = await DbHelper.db;
    return await db!.update(
      _tabla,
      doctor.toMap(),
      where: 'id = ?',
      whereArgs: [doctor.id]
    );
  }

  //Delete
  static Future<int> deleteDoctor(int id) async{
    final db = await DbHelper.db;
    return await db!.delete(
      _tabla,
      where: 'id = ?',
      whereArgs: [id]
    );
  }
}