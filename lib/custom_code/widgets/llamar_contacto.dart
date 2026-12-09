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

class LlamarContacto extends StatelessWidget {
  const LlamarContacto({super.key, this.width, this.height, this.numero});
  final double? width;
  final double? height;
  final String? numero;

  @override
  Widget build(BuildContext context) {
    final destino = numero?.trim() ?? '';
    return SizedBox(
      width: width,
      height: height,
      child: FilledButton.icon(
        icon: const Icon(Icons.call),
        label: const Text('Llamar'),
        onPressed: destino.isEmpty
            ? null
            : () {
                if (InterPhoneSip.marcarContacto(destino)) {
                  context.pushNamed('Marcador');
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text(
                        'Verificá la extensión y que no haya otra llamada activa.'),
                  ));
                }
              },
      ),
    );
  }
}
