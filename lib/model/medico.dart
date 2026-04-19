class Medico {
  final int id;
  final String nombres;
  final String especialidad;
  final String telefono;
  final String email;

  Medico({
    required this.id,
    required this.nombres,
    required this.especialidad,
    required this.telefono,
    required this.email,
  });

  factory Medico.fromMap(Map<String, dynamic> map) {
    return Medico(
      id: map['id'] is int ? map['id'] as int : int.parse(map['id'].toString()),
      nombres: map['nombres']?.toString() ?? '',
      especialidad: map['especialidad']?.toString() ?? '',
      telefono: map['telefono']?.toString() ?? '',
      email: map['email']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombres': nombres,
      'especialidad': especialidad,
      'telefono': telefono,
      'email': email,
    };
  }
}