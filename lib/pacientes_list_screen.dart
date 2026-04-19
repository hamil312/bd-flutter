// lib/pacientes_list_screen.dart
import 'package:flutter/material.dart';
import 'controller/paciente_controller.dart';
import 'model/paciente.dart';
import 'paciente_registro_screen.dart';
import 'historial_screen.dart'; // <-- NUEVO

class PacientesListScreen extends StatefulWidget {
  const PacientesListScreen({super.key});

  @override
  State<PacientesListScreen> createState() => _PacientesListScreenState();
}

class _PacientesListScreenState extends State<PacientesListScreen> {
  late PacienteController _controller;
  final TextEditingController _searchController = TextEditingController();
  Future<List<Paciente>>? _pacientesFuture;

  @override
  void initState() {
    super.initState();
    _controller = PacienteController();
    _loadPacientes();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadPacientes() {
    setState(() {
      _pacientesFuture = _controller.obtenerPacientes();
    });
  }

  void _onSearchChanged() async {
    final query = _searchController.text.trim();

    if (query.isEmpty) {
      _loadPacientes();
    } else {
      final paciente = await _controller.buscarPacientePorDni(query);

      setState(() {
        if (paciente == null) {
          _pacientesFuture = Future.value([]);
        } else {
          _pacientesFuture = Future.value([paciente]);
        }
      });
    }
  }

  void _navigateToRegistro() {
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (context) => const PacienteRegistroScreen(),
          ),
        )
        .then((_) => _loadPacientes());
  }

  // NUEVO: navegar al historial del paciente
  void _navigateToHistorial(Paciente paciente) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => HistorialScreen(paciente: paciente),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lista de Pacientes'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _navigateToRegistro,
            tooltip: 'Registrar nuevo paciente',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Buscar por DNI',
                hintText: 'Ingrese parte del DNI...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                        },
                      )
                    : null,
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Paciente>>(
              future: _pacientesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline,
                            size: 64, color: Colors.red),
                        const SizedBox(height: 16),
                        Text(
                          'Error: ${snapshot.error}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _loadPacientes,
                          child: const Text('Reintentar'),
                        ),
                      ],
                    ),
                  );
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.people_outline,
                            size: 64, color: Colors.grey),
                        const SizedBox(height: 16),
                        Text(
                          _searchController.text.isEmpty
                              ? 'No hay pacientes registrados'
                              : 'No se encontraron pacientes con ese DNI',
                          style: const TextStyle(fontSize: 16),
                        ),
                        if (_searchController.text.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () => _searchController.clear(),
                            child: const Text('Mostrar todos'),
                          ),
                        ],
                      ],
                    ),
                  );
                } else {
                  final pacientes = snapshot.data!;
                  return ListView.builder(
                    itemCount: pacientes.length,
                    itemBuilder: (context, index) {
                      final paciente = pacientes[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16.0,
                          vertical: 4.0,
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor:
                                Theme.of(context).colorScheme.primary,
                            child: Text(
                              paciente.nombres.isNotEmpty
                                  ? paciente.nombres[0].toUpperCase()
                                  : '?',
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          title: Text(
                            paciente.nombres,
                            style:
                                const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('DNI: ${paciente.dni}'),
                              Text('Teléfono: ${paciente.telefono}'),
                              Text('Email: ${paciente.email}'),
                              Text(
                                'Fecha Nac.: ${paciente.fechaNacimiento.day}/${paciente.fechaNacimiento.month}/${paciente.fechaNacimiento.year}',
                              ),
                              Text(
                                  'Sexo: ${paciente.sexo.trim().toUpperCase()}'),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                paciente.sexo.trim().toUpperCase() == 'M'
                                    ? '♂'
                                    : '♀',
                                style: const TextStyle(fontSize: 20),
                              ),
                              // NUEVO: botón para ver historial
                              IconButton(
                                icon: const Icon(Icons.medical_information,
                                    color: Colors.teal),
                                tooltip: 'Ver historial clínico',
                                onPressed: () =>
                                    _navigateToHistorial(paciente),
                              ),
                            ],
                          ),
                          isThreeLine: true,
                        ),
                      );
                    },
                  );
                }
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToRegistro,
        tooltip: 'Registrar nuevo paciente',
        child: const Icon(Icons.add),
      ),
    );
  }
}
