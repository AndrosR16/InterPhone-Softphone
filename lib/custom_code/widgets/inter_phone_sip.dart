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

import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:sip_ua_webrtc_fixed/sip_ua_webrtc_fixed.dart';

class InterPhoneSip extends StatefulWidget {
  const InterPhoneSip({super.key, this.width, this.height, this.onCallState});
  final double? width;
  final double? height;
  final void Function(Call, CallState)? onCallState;
  static final ready = ValueNotifier<bool>(false);
  static void Function(String)? dialFromKeypad;

  @override
  State<InterPhoneSip> createState() => _InterPhoneSipState();
}

class _InterPhoneSipState extends State<InterPhoneSip>
    implements SipUaHelperListener {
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
  MediaStream? _microphone;
  bool _ending = false;
  bool _ringing = false;
  bool _working = false;
  bool _closed = false;
  String _status = 'Sin conexión SIP';

  @override
  void initState() {
    super.initState();
    _audioReady = _audio.initialize();
    _sip.addSipUaHelperListener(this);
    InterPhoneSip.dialFromKeypad = _dialFromKeypad;
  }

  void _show(String status) {
    if (mounted && !_closed) setState(() => _status = status);
  }

  Future<void> _run(Future<void> Function() operation) async {
    if (_working || _closed) return;
    setState(() => _working = true);
    try {
      await operation();
    } catch (_) {
      _show('No se pudo completar la operación SIP.');
    } finally {
      if (mounted && !_closed) setState(() => _working = false);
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
    if (_closed || !mounted) return;
    if (_call != null && !identical(_call!.session, call.session)) {
      if (state.state == CallStateEnum.CALL_INITIATION) {
        call.session.terminate({'status_code': 486});
      }
      return;
    }
    switch (state.state) {
      case CallStateEnum.CALL_INITIATION:
        _call = call;
        _ringing = call.direction?.name.toLowerCase() == 'incoming';
        _show(_ringing ? 'Llamada entrante' : 'Llamando…');
        break;
      case CallStateEnum.ACCEPTED:
      case CallStateEnum.CONFIRMED:
        _call = call;
        _ringing = false;
        _show(_ending ? 'Finalizando llamada…' : 'En llamada');
        break;
      case CallStateEnum.ENDED:
      case CallStateEnum.FAILED:
        if (_call == null) return;
        _call = null;
        _ringing = false;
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
    widget.onCallState?.call(call, state);
  }

  @override
  void registrationStateChanged(RegistrationState state) {
    InterPhoneSip.ready.value = state.state == RegistrationStateEnum.REGISTERED;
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
    _closed = true;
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
    _sip.stop();
    _audioReady.then((_) => _audio.dispose()).catchError((Object _) {});
    _server.dispose();
    _domain.dispose();
    _extension.dispose();
    _secret.dispose();
    _destination.dispose();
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
    final registered = _sip.registered;
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Text(_status, textAlign: TextAlign.center),
          if (!registered) ...[
            _field(_server, 'URL WSS'),
            _field(_domain, 'Dominio SIP'),
            _field(_extension, 'Extensión', numeric: true),
            _field(_secret, 'Contraseña SIP', secret: true),
            FilledButton(
              onPressed: _working ? null : () => _run(_register),
              child: const Text('Registrar'),
            ),
          ],
          if (registered && _call == null) ...[
            _field(_destination, 'Extensión de destino', numeric: true),
            FilledButton.icon(
              onPressed: _working ? null : () => _run(_dial),
              icon: const Icon(Icons.call),
              label: const Text('Llamar'),
            ),
          ],
          if (_ringing)
            FilledButton(
              onPressed: _working || _ending ? null : () => _run(_answer),
              child: const Text('Contestar'),
            ),
          if (_call != null)
            OutlinedButton.icon(
              onPressed: _ending ? null : _hangUp,
              icon: const Icon(Icons.call_end),
              label: const Text('Colgar'),
            ),
          SizedBox(width: 1, height: 1, child: RTCVideoView(_audio)),
        ],
      ),
    );
  }
}
