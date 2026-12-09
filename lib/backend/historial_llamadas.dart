import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sip_ua_webrtc_fixed/sip_ua_webrtc_fixed.dart';

class HistorialLlamadas {
  HistorialLlamadas(this._escribir, this._mostrarError);

  HistorialLlamadas.firestore(
    DocumentReference<Map<String, dynamic>> usuario,
    void Function() mostrarError,
  ) : this((datos) async {
          await usuario.collection('Llamadas').add({
            ...datos,
            'fecha': FieldValue.serverTimestamp(),
          });
        }, mostrarError);

  final Future<void> Function(Map<String, dynamic>) _escribir;
  final void Function() _mostrarError;
  final Map<Object, _Llamada> _activas = Map.identity();

  void recibirEvento(
    Object sesion,
    CallStateEnum estado, {
    String? identidad,
    bool entrante = false,
  }) {
    switch (estado) {
      case CallStateEnum.CALL_INITIATION:
        _activas.putIfAbsent(sesion, () {
          final numero = identidad?.trim();
          return _Llamada(
            numero:
                numero != null && RegExp(r'^\+?[0-9]{1,29}$').hasMatch(numero)
                    ? numero
                    : 'Desconocido',
            entrante: entrante,
          );
        });
        break;
      case CallStateEnum.ACCEPTED:
      case CallStateEnum.CONFIRMED:
        _activas[sesion]?.conversacion.start();
        break;
      case CallStateEnum.ENDED:
      case CallStateEnum.FAILED:
        final registro = _activas.remove(sesion);
        if (registro != null) unawaited(_guardar(registro));
        break;
      default:
        break;
    }
  }

  Future<void> _guardar(_Llamada registro) async {
    final contestada = registro.conversacion.isRunning;
    registro.conversacion.stop();
    final tipo = !registro.entrante
        ? 'realizada'
        : (contestada ? 'recibida' : 'perdida');

    try {
      await _escribir({
        'numero': registro.numero,
        'tipo': tipo,
        'duracion': registro.conversacion.elapsed.inSeconds,
      });
    } on FirebaseException {
      _mostrarError();
    }
  }
}

class _Llamada {
  _Llamada({
    required this.numero,
    required this.entrante,
  });

  final String numero;
  final bool entrante;
  final Stopwatch conversacion = Stopwatch();
}
