class Turno{
  int? id;
  DateTime fecha;
  int id_paciente;
  int id_doctor ;

  Turno({
    this.id,
    required this.fecha,
    required this.id_paciente,
    required this.id_doctor
  });

  Map<String, dynamic> toMap(){
    return{
      if(id != null) 'id': id,
      'fecha': fecha.toIso8601String(),
      'id_paciente': id_paciente,
      'id_doctor': id_doctor
    };
  }

  factory Turno.fromMap(Map<String, dynamic> map){
    return Turno(
      id: map['id'] as int?,
      fecha: DateTime.parse(map['fecha'] as String),
      id_paciente: map['id_paciente'] as int,
      id_doctor: map['id_doctor'] as int
    );
  }
}