import '../model/paciente.dart';
import '../repository/paciente_repository.dart';

class PacienteController {
  final PacienteRepository _repository = PacienteRepository();

  Future<List<Paciente>> obtenerPacientes() async {
    try {
      return await _repository.getPacientes();
    } catch (e) {
      throw Exception('Error al obtener pacientes: $e');
    }
  }

  Future<Paciente?> buscarPacientePorDni(String dni) async {
    try {
      if (dni.isEmpty) {
        throw Exception('El DNI no puede estar vacío');
      }

      return await _repository.getPacienteByDni(dni);
    } catch (e) {
      throw Exception('Error al buscar paciente: $e');
    }
  }

  Future<void> registrarPaciente(Paciente paciente) async {
    try {
      if (paciente.dni.isEmpty || paciente.nombres.isEmpty) {
        throw Exception('DNI y nombre son obligatorios');
      }

      await _repository.insertPaciente(paciente);
    } catch (e) {
      throw Exception('Error al registrar paciente: $e');
    }
  }

  Future<void> eliminarPaciente(int id) async {
    try {
      await _repository.deletePaciente(id);
    } catch (e) {
      throw Exception('Error al eliminar paciente: $e');
    }
  }
}