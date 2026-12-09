import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/custom_code/widgets/index.dart' as custom_widgets;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'marcador_model.dart';
export 'marcador_model.dart';

void llamarExtension(BuildContext context, String numero) {
  final extension = numero.replaceAll(RegExp(r'[ ()-]'), '');
  if (!custom_widgets.InterPhoneSip.marcarContacto(extension)) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('Verificá la extensión y que no haya otra llamada activa.'),
    ));
    return;
  }
  context.pushNamed(MarcadorWidget.routeName);
}

class MarcadorWidget extends StatefulWidget {
  const MarcadorWidget({super.key});

  static String routeName = 'Marcador';
  static String routePath = '/marcador';

  @override
  State<MarcadorWidget> createState() => _MarcadorWidgetState();
}

class _MarcadorWidgetState extends State<MarcadorWidget> {
  late MarcadorModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => MarcadorModel());
  }

  @override
  void dispose() {
    _model.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        appBar: AppBar(
          backgroundColor: FlutterFlowTheme.of(context).primary,
          automaticallyImplyLeading: false,
          leading: BackButton(
            color: Colors.white,
            onPressed: () => context.safePop(),
          ),
          title: Text(
            'Marcador',
            style: FlutterFlowTheme.of(context).headlineMedium.override(
                  font: GoogleFonts.interTight(
                    fontWeight:
                        FlutterFlowTheme.of(context).headlineMedium.fontWeight,
                    fontStyle:
                        FlutterFlowTheme.of(context).headlineMedium.fontStyle,
                  ),
                  color: Colors.white,
                  fontSize: 22.0,
                  letterSpacing: 0.0,
                  fontWeight:
                      FlutterFlowTheme.of(context).headlineMedium.fontWeight,
                  fontStyle:
                      FlutterFlowTheme.of(context).headlineMedium.fontStyle,
                ),
          ),
          actions: [],
          centerTitle: false,
          elevation: 2.0,
        ),
        body: SafeArea(
          top: true,
          child: Column(
            mainAxisSize: MainAxisSize.max,
            children: [
              Align(
                alignment: AlignmentDirectional(0.0, 0.0),
                child: Container(
                  width: 360.0,
                  height: 440.0,
                  child: custom_widgets.TecladoInterPhone(
                    width: 360.0,
                    height: 440.0,
                  ),
                ),
              ),
              Container(
                width: 360.0,
                height: 260.0,
                child: custom_widgets.InterPhoneSip(
                  width: 360.0,
                  height: 260.0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
