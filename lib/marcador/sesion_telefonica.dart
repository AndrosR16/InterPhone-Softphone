import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:sip_ua_webrtc_fixed/sip_ua_webrtc_fixed.dart';

import '/backend/historial_llamadas.dart';
import '/custom_code/widgets/inter_phone_sip.dart';
import '/flutter_flow/nav/nav.dart';
import '/marcador/marcador_widget.dart';

class SesionTelefonica extends StatefulWidget {
  const SesionTelefonica({
    super.key,
    required this.uid,
    required this.mostrarMarcador,
    required this.child,
  });

  final String uid;
  final bool mostrarMarcador;
  final Widget child;

  @override
  State<SesionTelefonica> createState() => _SesionTelefonicaState();
}

class _SesionTelefonicaState extends State<SesionTelefonica> {
  late final _usuario =
      FirebaseFirestore.instance.collection('users').doc(widget.uid);
  late final _historial = HistorialLlamadas.firestore(
    _usuario,
    () {
      if (!mounted) return;
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(content: Text('No se pudo guardar la llamada.')),
      );
    },
  );
  bool _entrante = false;

  @override
  void initState() {
    super.initState();
    InterPhoneSip.ready.addListener(_actualizarRegistro);
  }

  @override
  void dispose() {
    InterPhoneSip.ready.removeListener(_actualizarRegistro);
    super.dispose();
  }

  void _actualizarRegistro() {
    final registrado = InterPhoneSip.ready.value;
    unawaited(_guardarRegistro(registrado));
  }

  Future<void> _guardarRegistro(bool registrado) async {
    try {
      await _usuario.update({
        'sip_registrado': registrado,
        'sip_actualizado': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (error) {
      debugPrint(
          'No se pudo actualizar el estado de la extensión: ${error.code}');
    }
  }

  void _registrarLlamada(Call llamada, CallState evento) {
    if (evento.state == CallStateEnum.CALL_INITIATION &&
        llamada.direction == Direction.incoming) {
      setState(() => _entrante = true);
    } else if (_entrante &&
        (evento.state == CallStateEnum.ACCEPTED ||
            evento.state == CallStateEnum.CONFIRMED ||
            evento.state == CallStateEnum.ENDED ||
            evento.state == CallStateEnum.FAILED)) {
      setState(() => _entrante = false);
    }
    _historial.recibirEvento(
      llamada.session,
      evento.state,
      identidad: evento.state == CallStateEnum.CALL_INITIATION
          ? llamada.remote_identity
          : null,
      entrante: llamada.direction == Direction.incoming,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, limits) {
          final alto = (limits.maxHeight * .47).clamp(100.0, 300.0).toDouble();
          return Column(
            children: [
              if (_entrante && !widget.mostrarMarcador)
                SafeArea(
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
                ),
              Expanded(child: widget.child),
              Offstage(
                offstage: !widget.mostrarMarcador,
                child: SafeArea(
                  top: false,
                  child: SizedBox(
                    width: double.infinity,
                    height: alto,
                    child: ExcludeFocus(
                      excluding: !widget.mostrarMarcador,
                      child: InterPhoneSip(onCallState: _registrarLlamada),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
