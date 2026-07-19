class Paciente{
  int? id;
  String nombre;
  String correo;

  Paciente({
    this.id,
    required this.nombre,
    required this.correo
  });

  Map<String, dynamic> toMap(){
    return{
      if(id != null) 'id':id,
      'nombre': nombre,
      'correo': correo
    };
  }

  factory Paciente.fromMap(Map<String, dynamic> map){
    return Paciente(
      id: map['id'] as int?,
      nombre: map['nombre'] as String,
      correo: map['correo'] as String
    );
  }
}