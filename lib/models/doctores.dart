class Doctor{
  int? id;
  String nombre;
  String especialidad;

  Doctor({
    this.id,
    required this.nombre,
    required this.especialidad
  });

  Map<String, dynamic> toMap(){
    return{
      if(id != null) 'id': id,
      'nombre': nombre,
      'especialidad': especialidad
    };
  }

  factory Doctor.fromMap(Map<String, dynamic> map){
    return Doctor(
      id: map['id'] as int?,
      nombre: map['nombre'] as String,
      especialidad: map['especialidad'] as String
    );
  }
}