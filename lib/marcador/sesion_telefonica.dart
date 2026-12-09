import 'package:flutter/material.dart';

import '/custom_code/widgets/inter_phone_sip.dart';
import '/flutter_flow/nav/nav.dart';
import '/marcador/marcador_widget.dart';

class SesionTelefonica extends StatelessWidget {
  const SesionTelefonica({
    super.key,
    required this.mostrarMarcador,
    required this.child,
  });

  final bool mostrarMarcador;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          if (!mostrarMarcador)
            ValueListenableBuilder<bool>(
              valueListenable: InterPhoneSip.entrante,
              builder: (context, entrante, _) => entrante
                  ? SafeArea(
                      bottom: false,
                      child: MaterialBanner(
                        content: const Text('Llamada entrante'),
                        actions: [
                          TextButton(
                            onPressed: () =>
                                context.pushNamed(MarcadorWidget.routeName),
                            child: const Text('Ir al marcador'),
                          ),
                        ],
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          Expanded(child: child),
        ],
      ),
    );
  }
}
