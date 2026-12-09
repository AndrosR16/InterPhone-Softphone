import 'package:flutter/material.dart';

import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/custom_code/widgets/leyenda_historial.dart';
import '/flutter_flow/custom_functions.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/marcador/marcador_widget.dart';

export 'llamadas_model.dart';

class LlamadasWidget extends StatefulWidget {
  const LlamadasWidget({super.key});

  static const routeName = 'Llamadas';
  static const routePath = '/llamadas';

  @override
  State<LlamadasWidget> createState() => _LlamadasWidgetState();
}

class _LlamadasWidgetState extends State<LlamadasWidget> {
  late final _historial = _consultar();

  Stream<List<LlamadasRecord>> _consultar() {
    final usuario = currentUserReference;
    if (usuario == null) return Stream.value(const []);
    return LlamadasRecord.collection(usuario)
        .orderBy('fecha', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map(LlamadasRecord.fromSnapshot).toList());
  }

  @override
  Widget build(BuildContext context) {
    final tema = FlutterFlowTheme.of(context);
    return Scaffold(
      backgroundColor: tema.primaryBackground,
      appBar: AppBar(
        backgroundColor: tema.primary,
        foregroundColor: Colors.white,
        title: const Text('Historial de llamadas'),
      ),
      body: SafeArea(
        child: StreamBuilder<List<LlamadasRecord>>(
          stream: _historial,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(
                  child: Text('No se pudo cargar el historial.'));
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final llamadas = snapshot.data!;
            return ListView(
              padding: const EdgeInsets.all(12),
              children: [
                const LeyendaHistorial(),
                if (llamadas.isEmpty)
                  const ListTile(title: Text('Todavía no hay llamadas.')),
                for (final llamada in llamadas)
                  Card(
                    color: tema.secondaryBackground,
                    child: ListTile(
                      leading: Icon(
                        switch (llamada.tipo) {
                          'perdida' => Icons.call_missed,
                          'recibida' => Icons.call_received,
                          _ => Icons.call_made,
                        },
                        color: llamada.tipo == 'perdida'
                            ? tema.error
                            : tema.primary,
                      ),
                      title: Text(llamada.numero),
                      trailing: esExtensionValida(llamada.numero)
                          ? IconButton(
                              icon: const Icon(Icons.call_outlined),
                              tooltip: 'Devolver llamada',
                              onPressed: () =>
                                  llamarExtension(context, llamada.numero),
                            )
                          : null,
                      subtitle: Text([
                        etiquetaTipoLlamada(llamada.tipo),
                        if (llamada.fecha != null)
                          dateTimeFormat('dd/MM/yyyy HH:mm', llamada.fecha),
                        '${llamada.duracion ~/ 60} min ${llamada.duracion % 60} s',
                      ].join(' · ')),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
