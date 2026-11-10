import '/flutter_flow/flutter_flow_util.dart';
import 'editar_contacto_widget.dart' show EditarContactoWidget;
import 'package:flutter/material.dart';

class EditarContactoModel extends FlutterFlowModel<EditarContactoWidget> {
  ///  State fields for stateful widgets in this page.

  // State field(s) for CampoNombre widget.
  FocusNode? campoNombreFocusNode;
  TextEditingController? campoNombreTextController;
  String? Function(BuildContext, String?)? campoNombreTextControllerValidator;
  // State field(s) for CampoNumero widget.
  FocusNode? campoNumeroFocusNode;
  TextEditingController? campoNumeroTextController;
  String? Function(BuildContext, String?)? campoNumeroTextControllerValidator;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {
    campoNombreFocusNode?.dispose();
    campoNombreTextController?.dispose();

    campoNumeroFocusNode?.dispose();
    campoNumeroTextController?.dispose();
  }
}
