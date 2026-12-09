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

import '/backend/historial_llamadas.dart';
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:sip_ua_webrtc_fixed/sip_ua_webrtc_fixed.dart';

class InterPhoneSip extends StatefulWidget {
  const InterPhoneSip({super.key, this.width, this.height});
  final double? width;
  final double? height;
  static final ready = ValueNotifier<bool>(false);
  static final entrante = ValueNotifier<bool>(false);
  static void Function(String)? dialFromKeypad;

  static bool marcarContacto(String numero) {
    final destino = numero.trim();
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null || !RegExp(r'^[0-9]{1,10}$').hasMatch(destino))
      return false;
    final sesion = _SesionSip.obtener();
    if (sesion._call != null || sesion._working) return false;
    sesion._destination.text = destino;
    if (sesion._sip.registered) sesion._dialFromKeypad(destino);
    return true;
  }

  @override
  State<InterPhoneSip> createState() => _InterPhoneSipState();
}

class _SesionSip extends ChangeNotifier implements SipUaHelperListener {
  _SesionSip(this._ownerUid) {
    _audioReady = _audio.initialize();
    unawaited(_cargarPreferencias());
    _sip.addSipUaHelperListener(this);
    InterPhoneSip.dialFromKeypad = _dialFromKeypad;
    _auth = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user?.uid != _ownerUid) dispose();
    });
  }

  static _SesionSip? _actual;

  static _SesionSip obtener() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final actual = _actual;
    if (actual != null && !actual._closed && actual._ownerUid == uid) {
      return actual;
    }
    actual?.dispose();
    return _actual = _SesionSip(uid);
  }

  late final StreamSubscription<User?> _auth;
  OverlayEntry? _audioOverlay;

  void conectarAudio(OverlayState overlay) {
    if (_closed || _audioOverlay != null) return;
    final entry = OverlayEntry(
      builder: (context) => Positioned(
        left: 0,
        top: 0,
        width: 1,
        height: 1,
        child: IgnorePointer(child: RTCVideoView(_audio)),
      ),
    );
    overlay.insert(entry);
    _audioOverlay = entry;
  }

  final _sip = SIPUAHelper();
  final _audio = RTCVideoRenderer();
  final _server = TextEditingController(text: 'wss://localhost:8089/ws');
  final _domain = TextEditingController(text: 'localhost');
  final _extension = TextEditingController();
  final _secret = TextEditingController();
  final _destination = TextEditingController();
  final _digits = RegExp(r'^[0-9]{1,10}$');
  late final Future<void> _audioReady;
  Call? _call;
  final String? _ownerUid;
  HistorialLlamadas? _historial;
  bool? _estadoReportado;

  DocumentReference<Map<String, dynamic>>? get _perfil {
    final uid = _ownerUid;
    if (uid == null || FirebaseAuth.instance.currentUser?.uid != uid)
      return null;
    return FirebaseFirestore.instance.collection('users').doc(uid);
  }

  Future<void> _cargarPreferencias() async {
    final perfil = _perfil;
    if (perfil == null) return;
    try {
      final d = (await perfil.collection('preferenciasSip').doc('actual').get())
          .data();
      if (d == null ||
          _closed ||
          _perfil == null ||
          _working ||
          _extension.text.isNotEmpty ||
          _secret.text.isNotEmpty ||
          _server.text != 'wss://localhost:8089/ws' ||
          _domain.text != 'localhost') return;
      final server = d['servidor'];
      final domain = d['dominio'];
      final extension = d['extension'];
      if (server is String && domain is String && extension is String) {
        _server.text = server;
        _domain.text = domain;
        _extension.text = extension;
      }
    } on FirebaseException {
      // Conserva el registro manual.
    }
  }

  void _reportarEstado(bool registrado) {
    final perfil = _perfil;
    if (perfil == null || _estadoReportado == registrado) return;
    _estadoReportado = registrado;
    final batch = FirebaseFirestore.instance.batch();
    final actualizado = FieldValue.serverTimestamp();
    batch.update(
        perfil, {'sip_registrado': registrado, 'sip_actualizado': actualizado});
    batch.set(perfil.collection('estadosSip').doc('actual'), {
      'registrado': registrado,
      'actualizado': actualizado,
    });
    batch.commit().catchError((Object error) {
      if (_estadoReportado == registrado) _estadoReportado = null;
    });
  }

  void _registrarEvento(Call call, CallState state) {
    final perfil = _perfil;
    if (perfil == null) return;
    final historial = _historial ??= HistorialLlamadas.firestore(perfil, () {
      _show('No se pudo guardar la llamada.');
    });
    final entrante = call.direction == Direction.incoming;
    historial.recibirEvento(
      call.session,
      state.state,
      identidad: state.state == CallStateEnum.CALL_INITIATION
          ? (call.remote_identity ?? (entrante ? null : _destination.text))
          : null,
      entrante: entrante,
    );
  }

  MediaStream? _microphone;
  bool _ending = false;
  bool _ringing = false;
  bool _working = false;
  bool _closed = false;
  String _status = 'Sin conexión SIP';

  void _show(String status) {
    if (_closed) return;
    _status = status;
    notifyListeners();
  }

  Future<void> _run(Future<void> Function() operation) async {
    if (_working || _closed) return;
    _working = true;
    notifyListeners();
    try {
      await operation();
    } catch (_) {
      _show('No se pudo completar la operación SIP.');
    } finally {
      if (!_closed) {
        _working = false;
        notifyListeners();
      }
    }
  }

  Future<void> _register() async {
    final server = Uri.tryParse(_server.text.trim());
    final domain = _domain.text.trim();
    final extension = _extension.text.trim();
    if (server == null ||
        server.scheme != 'wss' ||
        server.host.isEmpty ||
        server.userInfo.isNotEmpty ||
        server.hasQuery ||
        server.hasFragment ||
        !RegExp(r'^[a-zA-Z0-9.-]+$').hasMatch(domain) ||
        !_digits.hasMatch(extension) ||
        _secret.text.isEmpty) {
      _show('Revisá la URL WSS, el dominio, la extensión y la contraseña.');
      return;
    }
    await _audioReady;
    if (_closed) return;
    final settings = UaSettings()
      ..webSocketUrl = server.toString()
      ..transportType = TransportType.WS
      ..uri = 'sip:' + extension + '@' + domain
      ..authorizationUser = extension
      ..password = _secret.text
      ..register = true;
    _secret.clear();
    _show('Registrando extensión…');
    await _sip.start(settings);
    final perfil = _perfil;
    if (perfil != null && !_closed) {
      unawaited(perfil.collection('preferenciasSip').doc('actual').set({
        'servidor': server.toString(),
        'dominio': domain,
        'extension': extension,
      }).catchError((Object _) {}));
    }
  }

  void _dialFromKeypad(String number) {
    if (!_sip.registered || _call != null) return;
    _destination.text = number;
    _run(_dial);
  }

  Future<MediaStream> _openMicrophone() =>
      navigator.mediaDevices.getUserMedia({'audio': true, 'video': false});

  Future<void> _stopMicrophone(MediaStream stream) async {
    for (final track in stream.getTracks()) {
      await track.stop();
    }
    await stream.dispose();
  }

  void _releaseMicrophone() {
    final stream = _microphone;
    _microphone = null;
    if (stream != null) _stopMicrophone(stream).catchError((Object _) {});
  }

  Future<void> _answer() async {
    final call = _call;
    if (call == null || !_ringing) return;
    final stream = await _openMicrophone();
    if (_closed || !identical(_call?.session, call.session) || _ending) {
      await _stopMicrophone(stream);
      return;
    }
    _microphone = stream;
    try {
      call.answer(_sip.buildCallOptions(true), mediaStream: stream);
    } catch (_) {
      _releaseMicrophone();
      rethrow;
    }
  }

  void _hangUp() {
    final call = _call;
    if (call == null || _ending) return;
    _ending = true;
    _show('Finalizando llamada…');
    try {
      call.session.terminate(<String, dynamic>{});
    } catch (_) {
      _ending = false;
      _show('No se pudo finalizar. Intentá colgar de nuevo.');
    }
  }

  Future<void> _dial() async {
    final number = _destination.text.trim();
    if (!_digits.hasMatch(number)) {
      _show('Ingresá la extensión de destino.');
      return;
    }
    if (!_sip.registered || _call != null) return;
    final stream = await _openMicrophone();
    if (_closed || !_sip.registered || _call != null) {
      await _stopMicrophone(stream);
      return;
    }
    _microphone = stream;
    _show('Llamando a ' + number + '…');
    try {
      final started = await _sip.call(
        'sip:' + number + '@' + _domain.text.trim(),
        voiceOnly: true,
        mediaStream: stream,
      );
      if (!started && _call == null) {
        _releaseMicrophone();
        _show('No se pudo iniciar la llamada.');
      }
    } catch (_) {
      _releaseMicrophone();
      rethrow;
    }
  }

  @override
  void callStateChanged(Call call, CallState state) {
    if (_closed) return;
    if (_call != null && !identical(_call!.session, call.session)) {
      if (state.state == CallStateEnum.CALL_INITIATION) {
        call.session.terminate({'status_code': 486});
      }
      return;
    }
    _registrarEvento(call, state);
    switch (state.state) {
      case CallStateEnum.CALL_INITIATION:
        _call = call;
        _ringing = call.direction?.name.toLowerCase() == 'incoming';
        InterPhoneSip.entrante.value = _ringing;
        _show(_ringing ? 'Llamada entrante' : 'Llamando…');
        break;
      case CallStateEnum.ACCEPTED:
      case CallStateEnum.CONFIRMED:
        _call = call;
        _ringing = false;
        InterPhoneSip.entrante.value = false;
        _show(_ending ? 'Finalizando llamada…' : 'En llamada');
        break;
      case CallStateEnum.ENDED:
      case CallStateEnum.FAILED:
        if (_call == null) return;
        _call = null;
        _ringing = false;
        InterPhoneSip.entrante.value = false;
        _ending = false;
        _releaseMicrophone();
        _audio.srcObject = null;
        _show(state.state == CallStateEnum.ENDED
            ? 'Llamada finalizada'
            : 'La llamada falló');
        break;
      case CallStateEnum.STREAM:
        if (state.originator == Originator.remote && state.stream != null) {
          _audio.srcObject = state.stream;
        }
        break;
      default:
        break;
    }
  }

  @override
  void registrationStateChanged(RegistrationState state) {
    final registrado = state.state == RegistrationStateEnum.REGISTERED;
    InterPhoneSip.ready.value = registrado;
    _reportarEstado(registrado);
    switch (state.state) {
      case RegistrationStateEnum.REGISTERED:
        _show('Extensión registrada');
        break;
      case RegistrationStateEnum.REGISTRATION_FAILED:
        _show('Registro SIP rechazado. Revisá tus credenciales.');
        break;
      case RegistrationStateEnum.UNREGISTERED:
        _show('Sin conexión SIP');
        break;
      default:
        break;
    }
  }

  @override
  void transportStateChanged(TransportState state) {
    if (state.state == TransportStateEnum.DISCONNECTED) {
      InterPhoneSip.ready.value = false;
      _reportarEstado(false);
      _show('WebSocket SIP desconectado');
    }
  }

  @override
  void onNewMessage(SIPMessageRequest message) {}
  @override
  void onNewNotify(Notify notification) {}
  @override
  void onNewReinvite(ReInvite event) {}

  @override
  void dispose() {
    if (_closed) return;
    _closed = true;
    InterPhoneSip.entrante.value = false;
    unawaited(_auth.cancel());
    final overlay = _audioOverlay;
    _audioOverlay = null;
    overlay?.remove();
    overlay?.dispose();
    _sip.removeSipUaHelperListener(this);
    if (InterPhoneSip.dialFromKeypad == _dialFromKeypad) {
      InterPhoneSip.dialFromKeypad = null;
      InterPhoneSip.ready.value = false;
    }
    try {
      _call?.session.terminate(<String, dynamic>{});
    } catch (_) {
      // Shutdown still releases the microphone if SIP is disconnected.
    }
    _releaseMicrophone();
    if (_estadoReportado == true) _reportarEstado(false);
    _sip.stop();
    _audioReady.then((_) => _audio.dispose()).catchError((Object _) {});
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _server.dispose();
      _domain.dispose();
      _extension.dispose();
      _secret.dispose();
      _destination.dispose();
    });
    super.dispose();
  }
}

class _InterPhoneSipState extends State<InterPhoneSip> {
  late final _SesionSip _sesion;

  @override
  void initState() {
    super.initState();
    _sesion = _SesionSip.obtener();
    _sesion.addListener(_actualizar);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted)
        _sesion.conectarAudio(Overlay.of(context, rootOverlay: true));
    });
  }

  void _actualizar() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _sesion.removeListener(_actualizar);
    if (!_sesion._closed) _sesion._secret.clear();
    super.dispose();
  }

  Widget _field(TextEditingController controller, String label,
          {bool secret = false, bool numeric = false}) =>
      TextField(
        controller: controller,
        decoration: InputDecoration(labelText: label),
        obscureText: secret,
        autocorrect: false,
        enableSuggestions: false,
        keyboardType: numeric ? TextInputType.number : TextInputType.text,
      );

  @override
  Widget build(BuildContext context) {
    final registered = _sesion._sip.registered;
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Text(_sesion._status, textAlign: TextAlign.center),
          if (!registered) ...[
            _field(_sesion._server, 'URL WSS'),
            _field(_sesion._domain, 'Dominio SIP'),
            _field(_sesion._extension, 'Extensión', numeric: true),
            _field(_sesion._secret, 'Contraseña SIP', secret: true),
            FilledButton(
              onPressed: _sesion._working
                  ? null
                  : () => _sesion._run(_sesion._register),
              child: const Text('Registrar'),
            ),
          ],
          if (registered && _sesion._call == null) ...[
            _field(_sesion._destination, 'Extensión de destino', numeric: true),
            FilledButton.icon(
              onPressed:
                  _sesion._working ? null : () => _sesion._run(_sesion._dial),
              icon: const Icon(Icons.call),
              label: const Text('Llamar'),
            ),
          ],
          if (_sesion._ringing)
            FilledButton(
              onPressed: _sesion._working || _sesion._ending
                  ? null
                  : () => _sesion._run(_sesion._answer),
              child: const Text('Contestar'),
            ),
          if (_sesion._call != null)
            OutlinedButton.icon(
              onPressed: _sesion._ending ? null : _sesion._hangUp,
              icon: const Icon(Icons.call_end),
              label: const Text('Colgar'),
            ),
        ],
      ),
    );
  }
}
