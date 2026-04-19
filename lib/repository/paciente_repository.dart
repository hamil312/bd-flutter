import '../database/database_connection.dart';
import '../model/paciente.dart';

class PacienteRepository {
  final DatabaseConnection _db = DatabaseConnection();

  Future<List<Paciente>> getPacientes() async {
    final conn = await _db.getConnection();

    final result = await (conn as dynamic).execute(
      'SELECT * FROM pacientes ORDER BY id',
    );

    return result.map<Paciente>((row) {
      return Paciente.fromMap(row.toColumnMap());
    }).toList();
  }

  Future<Paciente?> getPacienteByDni(String dni) async {
    final conn = await _db.getConnection();

    final result = await (conn as dynamic).execute(
      'SELECT * FROM pacientes WHERE dni = \$1',
      parameters: [dni],
    );

    if (result.isEmpty) return null;

    return Paciente.fromMap(result.first.toColumnMap());
  }

  Future<void> insertPaciente(Paciente paciente) async {
    final conn = await _db.getConnection();

    await (conn as dynamic).execute(
      '''
      INSERT INTO pacientes 
      (dni, nombres, fecha_nacimiento, sexo, telefono, email, fecha_registro)
      VALUES
      (\$1, \$2, \$3, \$4, \$5, \$6, \$7)
      ''',
      parameters: [
        paciente.dni,
        paciente.nombres,
        paciente.fechaNacimiento,
        paciente.sexo,
        paciente.telefono,
        paciente.email,
        paciente.fechaRegistro,
      ],
    );
  }

  Future<void> deletePaciente(int id) async {
    final conn = await _db.getConnection();

    await (conn as dynamic).execute(
      'DELETE FROM pacientes WHERE id = \$1',
      parameters: [id],
    );
  }
}