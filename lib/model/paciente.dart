class Paciente {
  final int id;
  final String dni;
  final String nombres;
  final DateTime fechaNacimiento;
  final String sexo;
  final String telefono;
  final String email;
  final DateTime fechaRegistro;

  Paciente({
    required this.id,
    required this.dni,
    required this.nombres,
    required this.fechaNacimiento,
    required this.sexo,
    required this.telefono,
    required this.email,
    required this.fechaRegistro,
  });

  factory Paciente.fromMap(Map<String, dynamic> map) {
    DateTime parseDate(dynamic value) {
      if (value is DateTime) return value;
      if (value is String) return DateTime.parse(value);
      throw ArgumentError('Unsupported date format: $value');
    }

    return Paciente(
      id: map['id'] is int ? map['id'] as int : int.parse(map['id'].toString()),
      dni: map['dni']?.toString() ?? '',
      nombres: map['nombres']?.toString() ?? '',
      fechaNacimiento: parseDate(map['fecha_nacimiento']),
      sexo: map['sexo']?.toString() ?? '',
      telefono: map['telefono']?.toString() ?? '',
      email: map['email']?.toString() ?? '',
      fechaRegistro: parseDate(map['fecha_registro']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'dni': dni,
      'nombres': nombres,
      'fecha_nacimiento': fechaNacimiento.toIso8601String().split('T')[0],
      'sexo': sexo,
      'telefono': telefono,
      'email': email,
      'fecha_registro': fechaRegistro.toIso8601String(),
    };
  }
}