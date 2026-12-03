import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:wallet_unsaac/features/wallet/data/mappers/movement_firestore_mapper.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';

/// Datos en users/{uid}/transactions/{txId}.
class FirestoreWalletRepository implements WalletRepository {
  FirestoreWalletRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _db = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  /// Espera a que Auth restaure la sesión antes de usar el uid.
  Future<String> _uid() async =>
      _auth.currentUser?.uid ??
      (await _auth.authStateChanges().firstWhere((u) => u != null))!.uid;

  CollectionReference<Map<String, dynamic>> _collection(String uid) =>
      _db.collection('users').doc(uid).collection('transactions');

  Query<Map<String, dynamic>> _ordered(String uid) =>
      _collection(uid).orderBy('date', descending: true);

  static WalletSummary _active(QuerySnapshot<Map<String, dynamic>> snapshot) =>
      WalletSummary(
        movements: List.unmodifiable(
          snapshot.docs
              .map((d) => MovementFirestoreMapper.fromMap(d.id, d.data()))
              .where((m) => !m.isDeleted),
        ),
      );

  @override
  Future<WalletSummary> loadSummary() async =>
      _active(await _ordered(await _uid()).get());

  @override
  Stream<WalletSummary> watchSummary() async* {
    yield* _ordered(await _uid()).snapshots().map(_active);
  }

  @override
  Stream<WalletSummary> watchTrash() async* {
    yield* _ordered(await _uid()).snapshots().map(
      (snapshot) => WalletSummary(
        movements: List.unmodifiable(
          snapshot.docs
              .map((d) => MovementFirestoreMapper.fromMap(d.id, d.data()))
              .where((m) => m.isDeleted),
        ),
      ),
    );
  }

  @override
  Future<WalletSummary> restore(String id) => _patch(id, {'deletedAt': null});

  @override
  Stream<WalletSummary> watchMonth(DateTime month) async* {
    yield* _ordered(await _uid())
        .where(
          'date',
          isGreaterThanOrEqualTo: Timestamp.fromDate(
            DateTime(month.year, month.month),
          ),
          isLessThan: Timestamp.fromDate(DateTime(month.year, month.month + 1)),
        )
        .snapshots()
        .map(_active);
  }

  @override
  Future<WalletSummary> addMovement(Movement movement) async {
    final uid = await _uid();
    await _collection(uid).doc(movement.id).set({
      ...MovementFirestoreMapper.toMap(movement),
      'deletedAt': null,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'createdBy': uid,
    });
    return loadSummary();
  }

  /// update conserva createdAt y createdBy.
  Future<WalletSummary> _patch(String id, Map<String, dynamic> data) async {
    await _collection(
      await _uid(),
    ).doc(id).update({...data, 'updatedAt': FieldValue.serverTimestamp()});
    return loadSummary();
  }

  @override
  Future<WalletSummary> updateMovement(Movement movement) =>
      _patch(movement.id, MovementFirestoreMapper.toMap(movement));

  @override
  Future<WalletSummary> softDelete(String id) =>
      _patch(id, {'deletedAt': FieldValue.serverTimestamp()});

  @override
  Future<WalletSummary> removeMovement(String id) async {
    await _collection(await _uid()).doc(id).delete();
    return loadSummary();
  }

  @override
  Future<WalletSummary> clearMovements() async {
    final snapshot = await _collection(await _uid()).get();
    final batch = _db.batch();
    for (final doc in snapshot.docs) {
      if (doc.data()['deletedAt'] != null) continue;
      batch.update(doc.reference, {
        'deletedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
    return loadSummary();
  }
}
