import 'package:mongo_dart/mongo_dart.dart' show ObjectId;

class Consulta {
  final String fecha;
  final String motivo;
  final String diagnostico;
  final String tratamiento;
  final String medico;

  Consulta({
    required this.fecha,
    required this.motivo,
    required this.diagnostico,
    required this.tratamiento,
    required this.medico,
  });

  factory Consulta.fromJson(Map<String, dynamic> json) {
    return Consulta(
      fecha: json['fecha']?.toString() ?? '',
      motivo: json['motivo']?.toString() ?? '',
      diagnostico: json['diagnostico']?.toString() ?? '',
      tratamiento: json['tratamiento']?.toString() ?? '',
      medico: json['medico']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fecha': fecha,
      'motivo': motivo,
      'diagnostico': diagnostico,
      'tratamiento': tratamiento,
      'medico': medico,
    };
  }
}

class HistorialClinico {
  final String? id; // MongoDB ObjectId como string
  final int pacienteId;
  final String pacienteNombre;
  final String pacienteDni;
  final List<Consulta> consultas;

  HistorialClinico({
    this.id,
    required this.pacienteId,
    required this.pacienteNombre,
    required this.pacienteDni,
    required this.consultas,
  });

  factory HistorialClinico.fromJson(Map<String, dynamic> json) {
    final oid = json['_id'];
    String? idStr;
    if (oid is ObjectId) {               // ← mongo_dart usa ObjectId directamente
      idStr = oid.toHexString();
    } else if (oid is String) {
      idStr = oid;
    }

    final consultasJson = json['consultas'] as List<dynamic>? ?? [];

    return HistorialClinico(
      id: idStr,
      pacienteId: json['paciente_id'] is int
          ? json['paciente_id'] as int
          : int.tryParse(json['paciente_id'].toString()) ?? 0,
      pacienteNombre: json['paciente_nombre']?.toString() ?? '',
      pacienteDni: json['paciente_dni']?.toString() ?? '',
      consultas: consultasJson
          .map((c) => Consulta.fromJson(c as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'paciente_id': pacienteId,
      'paciente_nombre': pacienteNombre,
      'paciente_dni': pacienteDni,
      'consultas': consultas.map((c) => c.toJson()).toList(),
    };
  }
}
