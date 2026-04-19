// lib/controller/historial_controller.dart

import '../model/historial_clinico.dart';
import '../repository/historial_repository.dart';

class HistorialController {
  final HistorialRepository _repository = HistorialRepository();

  Future<HistorialClinico?> obtenerHistorial(int pacienteId) async {
    try {
      return await _repository.getHistorialByPacienteId(pacienteId);
    } catch (e) {
      throw Exception('Error al obtener historial: $e');
    }
  }

  Future<void> crearHistorial({
    required int pacienteId,
    required String pacienteNombre,
    required String pacienteDni,
  }) async {
    try {
      final existe = await _repository.existeHistorial(pacienteId);
      if (existe) {
        throw Exception('Ya existe un historial para este paciente');
      }

      final historial = HistorialClinico(
        pacienteId: pacienteId,
        pacienteNombre: pacienteNombre,
        pacienteDni: pacienteDni,
        consultas: [],
      );

      await _repository.insertHistorial(historial);
    } catch (e) {
      throw Exception('Error al crear historial: $e');
    }
  }

  Future<void> agregarConsulta(int pacienteId, Consulta consulta) async {
    try {
      if (consulta.motivo.isEmpty) {
        throw Exception('El motivo de la consulta es obligatorio');
      }
      if (consulta.medico.isEmpty) {
        throw Exception('El nombre del médico es obligatorio');
      }

      await _repository.agregarConsulta(pacienteId, consulta);
    } catch (e) {
      throw Exception('Error al agregar consulta: $e');
    }
  }

  // BONUS: filtrado por rango de fechas
  Future<HistorialClinico?> obtenerHistorialFiltrado(
    int pacienteId, {
    DateTime? desde,
    DateTime? hasta,
  }) async {
    try {
      return await _repository.getHistorialByPacienteIdConFiltro(
        pacienteId,
        desde: desde,
        hasta: hasta,
      );
    } catch (e) {
      throw Exception('Error al filtrar historial: $e');
    }
  }
}
