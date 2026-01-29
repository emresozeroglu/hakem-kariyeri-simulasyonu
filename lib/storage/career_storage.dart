import 'package:cloud_firestore/cloud_firestore.dart';
import 'device_id.dart';
import 'dart:async';

class CareerStorage {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  static Future<String?> _getDeviceIdSafe() async {
    // ✅ String de gelse String? de gelse sorun çıkmasın diye Object? yakalıyoruz
    final Object? raw = await DeviceId.get();
    final String s = (raw ?? '').toString().trim();
    if (s.isEmpty) return null;
    return s;
  }

  static Query<Map<String, dynamic>> _queryFor(String deviceId) {
    return _db
        .collection('careers')
        .where('deviceId', isEqualTo: deviceId)
        .orderBy('updatedAt', descending: true);
  }

  /// ✅ (1) CANLI LİSTE
  static Stream<List<Map<String, dynamic>>> streamCareers() {
    return Stream.fromFuture(_getDeviceIdSafe()).asyncExpand((deviceId) {
      if (deviceId == null) {
        return Stream.value(<Map<String, dynamic>>[]);
      }

      return _queryFor(deviceId).snapshots().map((snap) {
        return snap.docs.map((d) {
          final data = Map<String, dynamic>.from(d.data());
          data['careerId'] = d.id;
          return data;
        }).toList();
      });
    });
  }

  /// ✅ (2) TEK KARİYERİ CANLI İZLEME
  static Stream<DocumentSnapshot<Map<String, dynamic>>> watchCareer(
    String careerId,
  ) {
    return _db.collection('careers').doc(careerId).snapshots();
  }

  static Future<List<Map<String, dynamic>>> getCareers() async {
    final deviceId = await _getDeviceIdSafe();
    if (deviceId == null) return [];

    // ✅ oyun online olacak dediğin için server'dan çekiyoruz
    final snap = await _queryFor(deviceId).get(
      const GetOptions(source: Source.server),
    );

    return snap.docs.map((d) {
      final data = Map<String, dynamic>.from(d.data());
      data['careerId'] = d.id;
      return data;
    }).toList();
  }

  static Future<bool> canCreateCareer() async {
    final careers = await getCareers();
    return careers.length < 2;
  }

  static Future<String?> addCareer(Map<String, dynamic> career) async {
    final deviceId = await _getDeviceIdSafe();
    if (deviceId == null) return null;

    final careers = await getCareers();
    if (careers.length >= 2) return null;

    final doc = await _db.collection('careers').add({
      ...career,
      'deviceId': deviceId,
      'currentSeasonStartYear': career['currentSeasonStartYear'] ?? 2024,
      'currentWeek': career['currentWeek'] ?? 1,
      'refereeScore': career['refereeScore'] ?? 0,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    return doc.id;
  }

  static Future<Map<String, dynamic>?> getLatestCareer() async {
    final careers = await getCareers();
    if (careers.isEmpty) return null;
    return careers.first;
  }

  static Future<void> updateCareer(
    String careerId,
    Map<String, dynamic> patch,
  ) async {
    await _db.collection('careers').doc(careerId).update({
      ...patch,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<void> deleteCareer(String careerId) async {
    await _db.collection('careers').doc(careerId).delete();
  }
}