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

// Set your widget name, define your parameter, and then add the
// boilerplate code using the `</>` button on the right!

class TecladoInterPhone extends StatefulWidget {
  const TecladoInterPhone({super.key, this.width, this.height});

  final double? width;
  final double? height;

  @override
  State<TecladoInterPhone> createState() => _TecladoInterPhoneState();
}

class _TecladoInterPhoneState extends State<TecladoInterPhone> {
  static const teclas = [
    '1',
    '2',
    '3',
    '4',
    '5',
    '6',
    '7',
    '8',
    '9',
    '*',
    '0',
    '#'
  ];
  static const letras = [
    '',
    'ABC',
    'DEF',
    'GHI',
    'JKL',
    'MNO',
    'PQRS',
    'TUV',
    'WXYZ',
    '',
    '+',
    ''
  ];
  String numero = '';

  void agregar(String tecla) {
    if (numero.length >= 32) return;
    setState(() => numero += tecla);
  }

  void borrar() {
    if (numero.isEmpty) return;
    setState(() => numero = numero.substring(0, numero.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    final azul = FlutterFlowTheme.of(context).primary;
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      numero.isEmpty ? 'Número o extensión' : numero,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: numero.isEmpty ? 17 : 28),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Borrar último dígito',
                  onPressed: numero.isEmpty ? null : borrar,
                  icon: const Icon(Icons.backspace_outlined),
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (var fila = 0; fila < 4; fila++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    for (var i = fila * 3; i < fila * 3 + 3; i++)
                      SizedBox(
                        width: 64,
                        height: 64,
                        child: TextButton(
                          style: TextButton.styleFrom(
                            foregroundColor: azul,
                            backgroundColor: const Color(0xFFDDEBFB),
                            shape: const CircleBorder(),
                            padding: EdgeInsets.zero,
                          ),
                          onPressed: () => agregar(teclas[i]),
                          onLongPress:
                              teclas[i] == '0' ? () => agregar('+') : null,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(teclas[i],
                                  style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w700)),
                              if (letras[i].isNotEmpty)
                                Text(letras[i],
                                    style: const TextStyle(fontSize: 10)),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ValueListenableBuilder<bool>(
              valueListenable: InterPhoneSip.ready,
              builder: (context, registered, _) {
                final valid = numero.isNotEmpty &&
                    numero.length <= 10 &&
                    numero.codeUnits
                        .every((digit) => digit >= 48 && digit <= 57);
                return IconButton(
                  tooltip: registered ? 'Llamar' : 'Registrá una extensión SIP',
                  onPressed: registered && valid
                      ? () => InterPhoneSip.dialFromKeypad?.call(numero)
                      : null,
                  color: azul,
                  icon: const Icon(Icons.call),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
