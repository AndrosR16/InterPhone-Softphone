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

import '/auth/firebase_auth/auth_util.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EstadoSipInterPhone extends StatelessWidget {
  const EstadoSipInterPhone({super.key, this.width, this.height});

  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final referencia = currentUserReference;
    return StreamBuilder<DocumentSnapshot>(
        stream: referencia?.collection('estadosSip').doc('actual').snapshots(),
        builder: (context, snapshot) {
          final anterior = currentUserDocument?.snapshotData;
          final data = snapshot.data?.data() as Map<String, dynamic>?;
          final stamp = data?['actualizado'] ?? anterior?['sip_actualizado'];
          final registrado =
              (data?['registrado'] ?? anterior?['sip_registrado']) == true;
          final theme = FlutterFlowTheme.of(context);
          return SizedBox(
            width: width,
            height: height,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                      registrado
                          ? 'Último reporte: SIP registrado'
                          : 'Sin conexión SIP',
                      textAlign: TextAlign.center,
                      style: theme.bodyMedium),
                  if (stamp is Timestamp)
                    Text(dateTimeFormat('dd/MM/yyyy HH:mm', stamp.toDate()),
                        style: theme.bodySmall, textAlign: TextAlign.center),
                ],
              ),
            ),
          );
        });
  }
}
