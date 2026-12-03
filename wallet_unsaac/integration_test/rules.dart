import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> validDoc(String uid) => {
  'title': 'Prueba de reglas',
  'category': 'Test',
  'amount': 10,
  'type': 'income',
  'date': Timestamp.now(),
  'deletedAt': null,
  'createdAt': FieldValue.serverTimestamp(),
  'updatedAt': FieldValue.serverTimestamp(),
  'createdBy': uid,
};

CollectionReference<Map<String, dynamic>> transactions(String uid) =>
    FirebaseFirestore.instance.collection('users/$uid/transactions');

String get currentUid => FirebaseAuth.instance.currentUser!.uid;

Future<void> expectDenied(
  String label,
  Future<Object?> Function() action,
) async {
  try {
    await action();
    fail('$label debía ser rechazado');
  } on FirebaseException catch (error) {
    expect(error.code, 'permission-denied', reason: label);
    debugPrint('REGLA | $label | DENEGADO (${error.code})');
  }
}

Future<void> expectAllowed(
  String label,
  Future<Object?> Function() action,
) async {
  await action();
  debugPrint('REGLA | $label | PERMITIDO');
}

/// Comprueba la matriz como el usuario actual (B) frente a [otherUid] (A).
Future<void> checkRules(String otherUid) async {
  final mine = currentUid;
  const server = GetOptions(source: Source.server);
  await expectDenied(
    'B lee la coleccion de A',
    () => transactions(otherUid).get(server),
  );
  await expectDenied(
    'B escribe en la coleccion de A',
    () => transactions(otherUid).doc('intruso').set(validDoc(mine)),
  );
  final doc = transactions(mine).doc('propio');
  await expectAllowed('B crea su movimiento', () => doc.set(validDoc(mine)));
  await expectAllowed(
    'B lee su coleccion',
    () => transactions(mine).get(server),
  );
  for (final (label, change) in [
    ('Monto negativo', {'amount': -5}),
    ('Tipo desconocido', {'type': 'otro'}),
    ('Titulo vacio', {'title': ''}),
    ('Campo no permitido', {'admin': true}),
    ('Autor falsificado', {'createdBy': otherUid}),
  ]) {
    await expectDenied(
      label,
      () => transactions(mine).doc('malo').set({...validDoc(mine), ...change}),
    );
  }
  await expectDenied(
    'Cambiar createdAt',
    () => doc.update({
      'createdAt': Timestamp.fromDate(DateTime(2000)),
      'updatedAt': FieldValue.serverTimestamp(),
    }),
  );
  await expectDenied(
    'Cambiar createdBy',
    () => doc.update({
      'createdBy': otherUid,
      'updatedAt': FieldValue.serverTimestamp(),
    }),
  );
  await expectAllowed('B elimina su movimiento', doc.delete);
}

/// Borra los documentos y la cuenta de prueba actual.
Future<void> destroyCurrentUser() async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return;
  final docs = await transactions(user.uid).get();
  for (final d in docs.docs) {
    await d.reference.delete();
  }
  await user.delete();
}
