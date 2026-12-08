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

class LeyendaHistorial extends StatefulWidget {
  const LeyendaHistorial({super.key, this.width, this.height});
  final double? width;
  final double? height;

  @override
  State<LeyendaHistorial> createState() => _LeyendaHistorialState();
}

class _LeyendaHistorialState extends State<LeyendaHistorial> {
  bool abierta = false;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: Align(
        alignment: Alignment.topCenter,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextButton.icon(
                onPressed: () => setState(() => abierta = !abierta),
                icon: Icon(abierta ? Icons.expand_less : Icons.help_outline),
                label: Text(
                    abierta ? 'Ocultar tipos de llamada' : 'Tipos de llamada'),
              ),
              if (abierta)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                  child: Text(
                    'Realizada: salió de tu extensión.\nRecibida: contestaste la llamada.\nPerdida: entró y no fue contestada.',
                    style: tema.textTheme.bodySmall,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
