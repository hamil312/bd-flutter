import '../model/medico.dart';
import '../repository/medico_repository.dart';

class MedicoController {
  final MedicoRepository _repository = MedicoRepository();

  Future<List<Medico>> obtenerMedicos() async {
    try {
      return await _repository.getMedicos();
    } catch (e) {
      throw Exception('Error al obtener médicos: $e');
    }
  }

  Future<void> registrarMedico(Medico medico) async {
    try {
      if (medico.nombres.isEmpty) {
        throw Exception('El nombre del médico es obligatorio');
      }

      await _repository.insertMedico(medico);
    } catch (e) {
      throw Exception('Error al registrar médico: $e');
    }
  }
}