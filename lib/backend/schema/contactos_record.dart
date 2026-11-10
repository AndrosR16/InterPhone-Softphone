import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class ContactosRecord extends FirestoreRecord {
  ContactosRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  // "nombre" field.
  String? _nombre;
  String get nombre => _nombre ?? '';
  bool hasNombre() => _nombre != null;

  // "numero" field.
  String? _numero;
  String get numero => _numero ?? '';
  bool hasNumero() => _numero != null;

  DocumentReference get parentReference => reference.parent.parent!;

  void _initializeFields() {
    _nombre = snapshotData['nombre'] as String?;
    _numero = snapshotData['numero'] as String?;
  }

  static Query<Map<String, dynamic>> collection([DocumentReference? parent]) =>
      parent != null
          ? parent.collection('contactos')
          : FirebaseFirestore.instance.collectionGroup('contactos');

  static DocumentReference createDoc(DocumentReference parent, {String? id}) =>
      parent.collection('contactos').doc(id);

  static Stream<ContactosRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => ContactosRecord.fromSnapshot(s));

  static Future<ContactosRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => ContactosRecord.fromSnapshot(s));

  static ContactosRecord fromSnapshot(DocumentSnapshot snapshot) =>
      ContactosRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static ContactosRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      ContactosRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'ContactosRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is ContactosRecord && reference.path == other.reference.path;
}

Map<String, dynamic> createContactosRecordData({
  String? nombre,
  String? numero,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'nombre': nombre,
      'numero': numero,
    }.withoutNulls,
  );

  return firestoreData;
}

class ContactosRecordDocumentEquality implements Equality<ContactosRecord> {
  const ContactosRecordDocumentEquality();

  @override
  bool equals(ContactosRecord? e1, ContactosRecord? e2) {
    return e1?.nombre == e2?.nombre && e1?.numero == e2?.numero;
  }

  @override
  int hash(ContactosRecord? e) =>
      const ListEquality().hash([e?.nombre, e?.numero]);

  @override
  bool isValidKey(Object? o) => o is ContactosRecord;
}
