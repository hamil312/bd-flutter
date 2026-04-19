class Cita {
  final int id;
  final int pacienteId;
  final int medicoId;
  final DateTime fechaCita;
  final String horaCita;
  final String motivo;
  final String estado;

  Cita({
    required this.id,
    required this.pacienteId,
    required this.medicoId,
    required this.fechaCita,
    required this.horaCita,
    required this.motivo,
    required this.estado,
  });

  factory Cita.fromMap(Map<String, dynamic> map) {
    DateTime parseDate(dynamic value) {
      if (value is DateTime) return value;
      if (value is String) return DateTime.parse(value);
      throw ArgumentError('Unsupported date format: $value');
    }

    String parseTime(dynamic value) {
      if (value is String) return value;
      if (value is Duration) {
        final hours = value.inHours.remainder(24).toString().padLeft(2, '0');
        final minutes = value.inMinutes.remainder(60).toString().padLeft(2, '0');
        final seconds = value.inSeconds.remainder(60).toString().padLeft(2, '0');
        return '$hours:$minutes:$seconds';
      }
      return value.toString();
    }

    return Cita(
      id: map['id'] is int ? map['id'] as int : int.parse(map['id'].toString()),
      pacienteId: map['paciente_id'] is int ? map['paciente_id'] as int : int.parse(map['paciente_id'].toString()),
      medicoId: map['medico_id'] is int ? map['medico_id'] as int : int.parse(map['medico_id'].toString()),
      fechaCita: parseDate(map['fecha_cita']),
      horaCita: parseTime(map['hora_cita']),
      motivo: map['motivo']?.toString() ?? '',
      estado: map['estado']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'paciente_id': pacienteId,
      'medico_id': medicoId,
      'fecha_cita': fechaCita.toIso8601String().split('T')[0],
      'hora_cita': horaCita,
      'motivo': motivo,
      'estado': estado,
    };
  }
}