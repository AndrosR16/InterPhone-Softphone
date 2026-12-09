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
    if (nueva == null || !context.mounted) return;
    String mensaje;
    try {
      await ref.update({'extension': nueva});
      mensaje = 'Extensión actualizada';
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
          if (rol != 'administrador') {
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
                  final actualizado = datos['sip_actualizado'];
                  final reporte = actualizado is Timestamp
                      ? 'Último reporte SIP: ${datos['sip_registrado'] == true ? 'registrado' : 'desconectado'}'
                          ' · ${dateTimeFormat('dd/MM HH:mm', actualizado.toDate())}'
                      : 'Sin reporte SIP';
                  return ListTile(
                    title: Text(nombre),
                    subtitle: Text([
                      correo,
                      etiquetaRolUsuario(datos['role']?.toString()),
                      etiquetaExtension(extension),
                      reporte,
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
