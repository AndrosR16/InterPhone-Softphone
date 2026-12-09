import 'package:flutter_test/flutter_test.dart';
import 'package:inter_phone_softphone/backend/historial_llamadas.dart';
import 'package:sip_ua_webrtc_fixed/sip_ua_webrtc_fixed.dart';

void main() {
  late List<Map<String, dynamic>> guardadas;
  late HistorialLlamadas historial;

  setUp(() {
    guardadas = [];
    historial = HistorialLlamadas((datos) async => guardadas.add(datos),
        () => fail('No se pudo guardar'));
  });

  test('registra la saliente una vez aunque lleguen dos avisos de cierre', () {
    final sesion = Object();
    historial.recibirEvento(sesion, CallStateEnum.CALL_INITIATION,
        identidad: '101');
    historial.recibirEvento(sesion, CallStateEnum.ACCEPTED);
    historial.recibirEvento(sesion, CallStateEnum.CONFIRMED);
    historial.recibirEvento(sesion, CallStateEnum.ENDED);
    historial.recibirEvento(sesion, CallStateEnum.FAILED);

    expect(guardadas, hasLength(1));
    expect(guardadas.single['numero'], '101');
    expect(guardadas.single['tipo'], 'realizada');
  });

  test('distingue la llamada recibida de la perdida', () {
    final contestada = Object();
    final perdida = Object();
    historial.recibirEvento(contestada, CallStateEnum.CALL_INITIATION,
        identidad: '102', entrante: true);
    historial.recibirEvento(perdida, CallStateEnum.CALL_INITIATION,
        identidad: '103', entrante: true);
    historial.recibirEvento(contestada, CallStateEnum.ACCEPTED);
    historial.recibirEvento(perdida, CallStateEnum.FAILED);
    historial.recibirEvento(contestada, CallStateEnum.ENDED);

    expect(guardadas.map((r) => r['tipo']), ['perdida', 'recibida']);
    expect(guardadas.first['duracion'], 0);
  });

  test('ignora un cierre sin inicio y guarda identidades privadas sin URI', () {
    historial.recibirEvento(Object(), CallStateEnum.ENDED);
    expect(guardadas, isEmpty);

    final sesion = Object();
    historial.recibirEvento(sesion, CallStateEnum.CALL_INITIATION,
        identidad: 'anonymous');
    historial.recibirEvento(sesion, CallStateEnum.ENDED);
    expect(guardadas.single['numero'], 'Desconocido');
  });
}
