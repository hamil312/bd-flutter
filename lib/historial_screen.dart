// lib/historial_screen.dart

import 'package:flutter/material.dart';

import 'controller/historial_controller.dart';
import 'model/historial_clinico.dart';
import 'model/paciente.dart';

class HistorialScreen extends StatefulWidget {
  final Paciente paciente;

  const HistorialScreen({super.key, required this.paciente});

  @override
  State<HistorialScreen> createState() => _HistorialScreenState();
}

class _HistorialScreenState extends State<HistorialScreen> {
  late HistorialController _controller;
  Future<HistorialClinico?>? _historialFuture;

  // Filtro de fechas
  DateTime? _filtroDesde;
  DateTime? _filtroHasta;
  bool _filtroActivo = false;

  @override
  void initState() {
    super.initState();
    _controller = HistorialController();
    _cargarHistorial();
  }

  void _cargarHistorial() {
    setState(() {
      if (_filtroActivo && (_filtroDesde != null || _filtroHasta != null)) {
        _historialFuture = _controller.obtenerHistorialFiltrado(
          widget.paciente.id,
          desde: _filtroDesde,
          hasta: _filtroHasta,
        );
      } else {
        _historialFuture = _controller.obtenerHistorial(widget.paciente.id);
      }
    });
  }

  Future<void> _crearHistorial() async {
    try {
      await _controller.crearHistorial(
        pacienteId: widget.paciente.id,
        pacienteNombre: widget.paciente.nombres,
        pacienteDni: widget.paciente.dni,
      );
      _cargarHistorial();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Historial creado exitosamente')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  void _mostrarFormularioConsulta() {
    final formKey = GlobalKey<FormState>();
    final motivoCtrl = TextEditingController();
    final diagnosticoCtrl = TextEditingController();
    final tratamientoCtrl = TextEditingController();
    final medicoCtrl = TextEditingController();
    DateTime fechaConsulta = DateTime.now();
    bool guardando = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: Form(
                key: formKey,
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    const Text(
                      'Nueva Consulta',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),

                    // Fecha
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Fecha: ${fechaConsulta.day}/${fechaConsulta.month}/${fechaConsulta.year}',
                          ),
                        ),
                        TextButton(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: ctx,
                              initialDate: fechaConsulta,
                              firstDate: DateTime(2000),
                              lastDate: DateTime.now(),
                            );
                            if (picked != null) {
                              setModalState(() => fechaConsulta = picked);
                            }
                          },
                          child: const Text('Cambiar'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    TextFormField(
                      controller: motivoCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Motivo de consulta *',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) =>
                          (v == null || v.isEmpty) ? 'Campo obligatorio' : null,
                    ),
                    const SizedBox(height: 12),

                    TextFormField(
                      controller: diagnosticoCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Diagnóstico',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),

                    TextFormField(
                      controller: tratamientoCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Tratamiento',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),

                    TextFormField(
                      controller: medicoCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Médico *',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) =>
                          (v == null || v.isEmpty) ? 'Campo obligatorio' : null,
                    ),
                    const SizedBox(height: 20),

                    ElevatedButton(
                      onPressed: guardando
                          ? null
                          : () async {
                              if (!formKey.currentState!.validate()) return;
                              setModalState(() => guardando = true);

                              try {
                                final consulta = Consulta(
                                  fecha: fechaConsulta
                                      .toIso8601String()
                                      .split('T')[0],
                                  motivo: motivoCtrl.text.trim(),
                                  diagnostico: diagnosticoCtrl.text.trim(),
                                  tratamiento: tratamientoCtrl.text.trim(),
                                  medico: medicoCtrl.text.trim(),
                                );

                                await _controller.agregarConsulta(
                                  widget.paciente.id,
                                  consulta,
                                );

                                if (mounted) {
                                  Navigator.of(ctx).pop();
                                  _cargarHistorial();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text(
                                            'Consulta agregada exitosamente')),
                                  );
                                }
                              } catch (e) {
                                setModalState(() => guardando = false);
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Error: $e')),
                                  );
                                }
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: guardando
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Guardar Consulta'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // BONUS: Panel de filtro por fechas
  void _mostrarFiltroFechas() {
    DateTime? tmpDesde = _filtroDesde;
    DateTime? tmpHasta = _filtroHasta;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: const Text('Filtrar por fechas'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    leading: const Icon(Icons.calendar_today),
                    title: Text(tmpDesde == null
                        ? 'Fecha desde: Sin límite'
                        : 'Desde: ${tmpDesde!.day}/${tmpDesde!.month}/${tmpDesde!.year}'),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: tmpDesde ?? DateTime.now(),
                        firstDate: DateTime(2000),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null) setDialogState(() => tmpDesde = picked);
                    },
                    trailing: tmpDesde != null
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () => setDialogState(() => tmpDesde = null),
                          )
                        : null,
                  ),
                  ListTile(
                    leading: const Icon(Icons.calendar_month),
                    title: Text(tmpHasta == null
                        ? 'Fecha hasta: Sin límite'
                        : 'Hasta: ${tmpHasta!.day}/${tmpHasta!.month}/${tmpHasta!.year}'),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: tmpHasta ?? DateTime.now(),
                        firstDate: DateTime(2000),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null) setDialogState(() => tmpHasta = picked);
                    },
                    trailing: tmpHasta != null
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () => setDialogState(() => tmpHasta = null),
                          )
                        : null,
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    setState(() {
                      _filtroDesde = null;
                      _filtroHasta = null;
                      _filtroActivo = false;
                    });
                    _cargarHistorial();
                    Navigator.of(ctx).pop();
                  },
                  child: const Text('Limpiar filtro'),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _filtroDesde = tmpDesde;
                      _filtroHasta = tmpHasta;
                      _filtroActivo = tmpDesde != null || tmpHasta != null;
                    });
                    _cargarHistorial();
                    Navigator.of(ctx).pop();
                  },
                  child: const Text('Aplicar'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Historial: ${widget.paciente.nombres}'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          // Botón de filtro — BONUS
          Stack(
            alignment: Alignment.topRight,
            children: [
              IconButton(
                icon: const Icon(Icons.filter_list),
                onPressed: _mostrarFiltroFechas,
                tooltip: 'Filtrar por fechas',
              ),
              if (_filtroActivo)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _cargarHistorial,
            tooltip: 'Recargar',
          ),
        ],
      ),
      body: FutureBuilder<HistorialClinico?>(
        future: _historialFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    'Error: ${snapshot.error}',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _cargarHistorial,
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }

          final historial = snapshot.data;

          // Sin historial → opción de crearlo
          if (historial == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.folder_open, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text(
                    'Este paciente no tiene historial clínico',
                    style: TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _crearHistorial,
                    icon: const Icon(Icons.add),
                    label: const Text('Crear historial'),
                  ),
                ],
              ),
            );
          }

          final consultas = historial.consultas;

          return Column(
            children: [
              // Banner de filtro activo
              if (_filtroActivo)
                Container(
                  width: double.infinity,
                  color: Colors.amber.shade100,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      const Icon(Icons.filter_list, size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Filtro activo: '
                          '${_filtroDesde != null ? 'desde ${_filtroDesde!.day}/${_filtroDesde!.month}/${_filtroDesde!.year} ' : ''}'
                          '${_filtroHasta != null ? 'hasta ${_filtroHasta!.day}/${_filtroHasta!.month}/${_filtroHasta!.year}' : ''}',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _filtroDesde = null;
                            _filtroHasta = null;
                            _filtroActivo = false;
                          });
                          _cargarHistorial();
                        },
                        child: const Text('Quitar'),
                      ),
                    ],
                  ),
                ),

              // Timeline de consultas
              Expanded(
                child: consultas.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.event_note,
                                size: 64, color: Colors.grey),
                            const SizedBox(height: 16),
                            Text(
                              _filtroActivo
                                  ? 'No hay consultas en ese rango de fechas'
                                  : 'No hay consultas registradas',
                              style: const TextStyle(fontSize: 16),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: consultas.length,
                        itemBuilder: (context, index) {
                          // Timeline de más reciente a más antiguo
                          final sorted = List<Consulta>.from(consultas)
                            ..sort((a, b) => b.fecha.compareTo(a.fecha));
                          final consulta = sorted[index];
                          final esUltimo = index == sorted.length - 1;

                          return IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Línea de tiempo
                                SizedBox(
                                  width: 40,
                                  child: Column(
                                    children: [
                                      Container(
                                        width: 16,
                                        height: 16,
                                        decoration: BoxDecoration(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      if (!esUltimo)
                                        Expanded(
                                          child: Container(
                                            width: 2,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .primary
                                                .withOpacity(0.3),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),

                                // Tarjeta de consulta
                                Expanded(
                                  child: Card(
                                    margin: const EdgeInsets.only(bottom: 16),
                                    elevation: 2,
                                    child: Padding(
                                      padding: const EdgeInsets.all(12),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                consulta.fecha,
                                                style: TextStyle(
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .primary,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              Row(
                                                children: [
                                                  const Icon(
                                                      Icons.medical_services,
                                                      size: 14,
                                                      color: Colors.grey),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    consulta.medico,
                                                    style: const TextStyle(
                                                      fontSize: 12,
                                                      color: Colors.grey,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                          const Divider(),
                                          _infoRow(
                                              Icons.help_outline,
                                              'Motivo',
                                              consulta.motivo),
                                          if (consulta.diagnostico.isNotEmpty)
                                            _infoRow(Icons.assignment,
                                                'Diagnóstico',
                                                consulta.diagnostico),
                                          if (consulta.tratamiento.isNotEmpty)
                                            _infoRow(Icons.medication,
                                                'Tratamiento',
                                                consulta.tratamiento),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FutureBuilder<HistorialClinico?>(
        future: _historialFuture,
        builder: (context, snapshot) {
          if (snapshot.data == null) return const SizedBox.shrink();
          return FloatingActionButton.extended(
            onPressed: _mostrarFormularioConsulta,
            icon: const Icon(Icons.add),
            label: const Text('Nueva consulta'),
          );
        },
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: Colors.grey),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontSize: 13)),
          ),
        ],
      ),
    );
  }
}
