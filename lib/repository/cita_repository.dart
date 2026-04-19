import '../database/database_connection.dart';
import '../model/cita.dart';

class CitaRepository {
  final DatabaseConnection _db = DatabaseConnection();

  Future<List<Cita>> getCitas() async {
    final conn = await _db.getConnection();

    final result = await (conn as dynamic).execute(
      'SELECT * FROM citas ORDER BY fecha_cita',
    );

    return result.map<Cita>((row) {
      return Cita.fromMap(row.toColumnMap());
    }).toList();
  }

  Future<void> insertCita(Cita cita) async {
    final conn = await _db.getConnection();

    await (conn as dynamic).execute(
      '''
      INSERT INTO citas
      (paciente_id, medico_id, fecha_cita, hora_cita, motivo, estado)
      VALUES
      (\$1, \$2, \$3, \$4, \$5, \$6)
      ''',
      parameters: [
        cita.pacienteId,
        cita.medicoId,
        cita.fechaCita,
        cita.horaCita,
        cita.motivo,
        cita.estado,
      ],
    );
  }
}