// Automatic FlutterFlow imports
import '/backend/backend.dart';
import '/flutter_flow/ff_builtin_enums.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/widgets/index.dart'; // Imports other custom widgets
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart' hide RepeatMode;
// Begin custom widget code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';

class PanelExtensiones extends StatefulWidget {
  const PanelExtensiones({super.key, this.width, this.height});
  final double? width;
  final double? height;
  @override
  State<PanelExtensiones> createState() => _PanelExtensionesState();
}

class _PanelExtensionesState extends State<PanelExtensiones> {
  Future<void> _asignar(BuildContext context,
      DocumentReference<Map<String, dynamic>> ref, String extension) async {
    String valor = extension;
    final nueva = await showDialog<String>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, actualizar) => AlertDialog(
          title: const Text('Asignar extensión'),
          content: TextFormField(
            initialValue: extension,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            maxLength: 10,
            decoration: const InputDecoration(labelText: 'Extensión'),
            onChanged: (texto) => actualizar(() => valor = texto),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancelar')),
            FilledButton(
              onPressed: esExtensionValida(valor) && valor != extension
                  ? () => Navigator.pop(dialogContext, valor)
                  : null,
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
    final administradorUid = FirebaseAuth.instance.currentUser?.uid;
    if (nueva == null || administradorUid == null || !context.mounted) return;
    final db = FirebaseFirestore.instance;
    final registro = ref.collection('asignacionesExtension').doc();
    final extensiones = db.collection('extensiones');
    final destino = extensiones.doc(nueva);
    final previo = RegExp(r'^[0-9]{1,10}$').hasMatch(extension)
        ? extensiones.doc(extension)
        : null;
    String mensaje;
    try {
      final asignados = await db
          .collection('users')
          .where('extension', isEqualTo: nueva)
          .get();
      if (asignados.docs.any((doc) => doc.id != ref.id)) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Esa extensión ya está asignada.'),
          ));
        }
        return;
      }
      final asignada = await db.runTransaction((tx) async {
        final vigente = await tx.get(ref);
        if (!vigente.exists ||
            (vigente.data()?['extension'] ?? '').toString() != extension) {
          return false;
        }
        final reserva = await tx.get(destino);
        if (reserva.exists && reserva.data()?['usuarioUid'] != ref.id)
          return false;
        final anterior = previo == null ? null : await tx.get(previo);
        if (previo != null && anterior?.data()?['usuarioUid'] == ref.id) {
          tx.delete(previo);
        }
        tx.set(destino, {'usuarioUid': ref.id});
        tx.update(ref, {'extension': nueva});
        tx.set(registro, {
          'administradorUid': administradorUid,
          'extension': nueva,
          'fecha': FieldValue.serverTimestamp(),
        });
        return true;
      });
      mensaje = asignada
          ? 'Extensión actualizada'
          : 'La extensión ya no está disponible o la asignación cambió.';
    } on FirebaseException {
      mensaje = 'No se pudo actualizar la extensión';
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(mensaje)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final usuarios = FirebaseFirestore.instance.collection('users');
    if (uid == null) return const Center(child: Text('Iniciá sesión'));
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: usuarios.doc(uid).snapshots(),
        builder: (context, perfil) {
          if (perfil.hasError)
            return const Center(child: Text('No se pudo verificar el acceso'));
          if (!perfil.hasData)
            return const Center(child: CircularProgressIndicator());
          final rol = perfil.data?.data()?['role'];
          if (rol != 'admin' && rol != 'administrador') {
            return const Center(
                child: Text('Acceso exclusivo para administración'));
          }
          return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: usuarios.snapshots(),
            builder: (context, resultado) {
              if (resultado.hasError)
                return const Center(
                    child: Text('No se pudo consultar el directorio'));
              if (!resultado.hasData)
                return const Center(child: CircularProgressIndicator());
              final registros = resultado.data!.docs;
              if (registros.isEmpty)
                return const Center(child: Text('No hay usuarios registrados'));
              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: registros.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final usuario = registros[index];
                  final datos = usuario.data();
                  final nombre =
                      nombreVisibleUsuario(datos['display_name']?.toString());
                  final correo = (datos['email'] ?? '').toString();
                  final extension = (datos['extension'] ?? '').toString();
                  return ListTile(
                    title: Text(nombre),
                    subtitle: Text([
                      correo,
                      etiquetaRolUsuario(datos['role']?.toString()),
                      etiquetaExtension(extension),
                    ].where((texto) => texto.isNotEmpty).join(' • ')),
                    trailing: IconButton(
                      tooltip: 'Asignar extensión',
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () =>
                          _asignar(context, usuario.reference, extension),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
