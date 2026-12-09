import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:timeago/timeago.dart' as timeago;
import '/flutter_flow/custom_functions.dart';
import '/flutter_flow/lat_lng.dart';
import '/flutter_flow/place.dart';
import '/flutter_flow/uploaded_file.dart';
import '/backend/backend.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Type;
import '/flutter_flow/ff_builtin_enums.dart';
import '/auth/firebase_auth/auth_util.dart';

String etiquetaTipoLlamada(
  String? valor,
  LlamadasRecord? llamada,
) {
  final tipo = valor?.trim() ?? '';
  final etiqueta = tipo.isEmpty
      ? 'Tipo sin registrar'
      : tipo[0].toUpperCase() + tipo.substring(1);
  final datos = llamada?.snapshotData;
  final fecha = datos?['fecha'];
  final segundos = datos?['duracion'];
  final fechaHora = fecha is DateTime
      ? DateFormat('dd/MM/yyyy HH:mm').format(fecha.toLocal())
      : 'Fecha y hora sin registrar';
  final duracion = segundos is int && segundos >= 0
      ? '${segundos ~/ 60}:${(segundos % 60).toString().padLeft(2, '0')}'
      : 'Sin registrar';
  return '$etiqueta · $fechaHora\nDuración: $duracion';
}
