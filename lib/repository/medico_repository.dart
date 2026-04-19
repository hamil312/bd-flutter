import '../database/database_connection.dart';
import '../model/medico.dart';

class MedicoRepository {
  final DatabaseConnection _db = DatabaseConnection();

  Future<List<Medico>> getMedicos() async {
    final conn = await _db.getConnection();

    final result = await (conn as dynamic).execute('SELECT * FROM medicos');

    return result.map<Medico>((row) {
      return Medico.fromMap(row.toColumnMap());
    }).toList();
  }

  Future<void> insertMedico(Medico medico) async {
    final conn = await _db.getConnection();

    await (conn as dynamic).execute(
      '''
      INSERT INTO medicos
      (nombres, especialidad, telefono, email)
      VALUES
      (\$1, \$2, \$3, \$4)
      ''',
      parameters: [
        medico.nombres,
        medico.especialidad,
        medico.telefono,
        medico.email,
      ],
    );
  }
}