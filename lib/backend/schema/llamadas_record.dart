import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class LlamadasRecord extends FirestoreRecord {
  LlamadasRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  // "numero" field.
  String? _numero;
  String get numero => _numero ?? '';
  bool hasNumero() => _numero != null;

  // "nombre" field.
  String? _nombre;
  String get nombre => _nombre ?? '';
  bool hasNombre() => _nombre != null;

  // "tipo" field.
  String? _tipo;
  String get tipo => _tipo ?? '';
  bool hasTipo() => _tipo != null;

  // "fecha" field.
  DateTime? _fecha;
  DateTime? get fecha => _fecha;
  bool hasFecha() => _fecha != null;

  // "duracion" field.
  int? _duracion;
  int get duracion => _duracion ?? 0;
  bool hasDuracion() => _duracion != null;

  DocumentReference get parentReference => reference.parent.parent!;

  void _initializeFields() {
    _numero = snapshotData['numero'] as String?;
    _nombre = snapshotData['nombre'] as String?;
    _tipo = snapshotData['tipo'] as String?;
    _fecha = snapshotData['fecha'] as DateTime?;
    _duracion = castToType<int>(snapshotData['duracion']);
  }

  static Query<Map<String, dynamic>> collection([DocumentReference? parent]) =>
      parent != null
          ? parent.collection('Llamadas')
          : FirebaseFirestore.instance.collectionGroup('Llamadas');

  static DocumentReference createDoc(DocumentReference parent, {String? id}) =>
      parent.collection('Llamadas').doc(id);

  static Stream<LlamadasRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => LlamadasRecord.fromSnapshot(s));

  static Future<LlamadasRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => LlamadasRecord.fromSnapshot(s));

  static LlamadasRecord fromSnapshot(DocumentSnapshot snapshot) =>
      LlamadasRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static LlamadasRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      LlamadasRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'LlamadasRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is LlamadasRecord && reference.path == other.reference.path;
}

Map<String, dynamic> createLlamadasRecordData({
  String? numero,
  String? nombre,
  String? tipo,
  DateTime? fecha,
  int? duracion,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'numero': numero,
      'nombre': nombre,
      'tipo': tipo,
      'fecha': fecha,
      'duracion': duracion,
    }.withoutNulls,
  );

  return firestoreData;
}

class LlamadasRecordDocumentEquality implements Equality<LlamadasRecord> {
  const LlamadasRecordDocumentEquality();

  @override
  bool equals(LlamadasRecord? e1, LlamadasRecord? e2) {
    return e1?.numero == e2?.numero &&
        e1?.nombre == e2?.nombre &&
        e1?.tipo == e2?.tipo &&
        e1?.fecha == e2?.fecha &&
        e1?.duracion == e2?.duracion;
  }

  @override
  int hash(LlamadasRecord? e) => const ListEquality()
      .hash([e?.numero, e?.nombre, e?.tipo, e?.fecha, e?.duracion]);

  @override
  bool isValidKey(Object? o) => o is LlamadasRecord;
}
