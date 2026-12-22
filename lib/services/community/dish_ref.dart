import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _saltKey = 'community_dish_ref_salt';

/// The opaque reference the server keeps to tell that two posts come from the
/// same dish: the first 32 hex digits of SHA-256 over the local dish id and a
/// random salt of this installation. The local id (a timestamp) never leaves
/// the device, and another install gets another reference for the same id.
Future<String> showcaseDishRef(String dishId) async {
  final prefs = await SharedPreferences.getInstance();
  var salt = prefs.getString(_saltKey);
  if (salt == null || salt.length < 32) {
    final random = Random.secure();
    salt =
        List.generate(
          32,
          (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
        ).join();
    await prefs.setString(_saltKey, salt);
  }
  return sha256
      .convert(utf8.encode('$salt:$dishId'))
      .toString()
      .substring(0, 32);
}

/// Forgets this install's salt, so no earlier reference can be recomputed.
Future<void> clearShowcaseDishRefSalt() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove(_saltKey);
}
