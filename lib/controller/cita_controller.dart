import '../model/cita.dart';
import '../repository/cita_repository.dart';

class CitaController {
  final CitaRepository _repository = CitaRepository();

  Future<List<Cita>> obtenerCitas() async {
    try {
      return await _repository.getCitas();
    } catch (e) {
      throw Exception('Error al obtener citas: $e');
    }
  }

  Future<void> registrarCita(Cita cita) async {
    try {
      if (cita.pacienteId <= 0 || cita.medicoId <= 0) {
        throw Exception('Paciente y médico son obligatorios');
      }

      await _repository.insertCita(cita);
    } catch (e) {
      throw Exception('Error al registrar cita: $e');
    }
  }
}