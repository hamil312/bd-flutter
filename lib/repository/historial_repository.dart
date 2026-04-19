import 'package:mongo_dart/mongo_dart.dart';

import '../database/mongo_connection.dart';
import '../model/historial_clinico.dart';

class HistorialRepository {
  final MongoConnection _mongo = MongoConnection();
  static const String _collection = 'historiales';

  // ─── Buscar historial por ID de paciente ──────────────────────────────────
  Future<HistorialClinico?> getHistorialByPacienteId(int pacienteId) async {
    final col = await _mongo.getCollection(_collection);

    final doc = await col.findOne(where.eq('paciente_id', pacienteId));
    if (doc == null) return null;

    return HistorialClinico.fromJson(doc);
  }

  // ─── Crear historial nuevo ─────────────────────────────────────────────────
  Future<void> insertHistorial(HistorialClinico historial) async {
    final col = await _mongo.getCollection(_collection);

    await col.insertOne(historial.toJson());
  }

  // ─── Agregar consulta con $push ────────────────────────────────────────────
  Future<void> agregarConsulta(int pacienteId, Consulta consulta) async {
    final col = await _mongo.getCollection(_collection);

    final result = await col.updateOne(
      where.eq('paciente_id', pacienteId),
      modify.push('consultas', consulta.toJson()),
    );

    if (result.nMatched == 0) {
      throw Exception(
          'No se encontró historial para el paciente con ID $pacienteId');
    }
  }

  // ─── BONUS: Filtrar por rango de fechas (en memoria) ──────────────────────
  Future<HistorialClinico?> getHistorialByPacienteIdConFiltro(
    int pacienteId, {
    DateTime? desde,
    DateTime? hasta,
  }) async {
    final historial = await getHistorialByPacienteId(pacienteId);
    if (historial == null) return null;
    if (desde == null && hasta == null) return historial;

    final consultasFiltradas = historial.consultas.where((c) {
      final fechaConsulta = DateTime.tryParse(c.fecha);
      if (fechaConsulta == null) return false;
      if (desde != null && fechaConsulta.isBefore(desde)) return false;
      if (hasta != null && fechaConsulta.isAfter(hasta)) return false;
      return true;
    }).toList();

    return HistorialClinico(
      id: historial.id,
      pacienteId: historial.pacienteId,
      pacienteNombre: historial.pacienteNombre,
      pacienteDni: historial.pacienteDni,
      consultas: consultasFiltradas,
    );
  }

  // ─── Verificar si existe historial ────────────────────────────────────────
  Future<bool> existeHistorial(int pacienteId) async {
    final historial = await getHistorialByPacienteId(pacienteId);
    return historial != null;
  }
}