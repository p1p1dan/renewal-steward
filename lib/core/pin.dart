import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

const int kPinMinLength = 4;
const int kPinMaxLength = 6;

bool isValidPin(String pin) {
  if (pin.length < kPinMinLength || pin.length > kPinMaxLength) return false;
  return RegExp(r'^\d+$').hasMatch(pin);
}

String randomSalt({int length = 16, Random? random}) {
  final r = random ?? Random.secure();
  const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
  return List.generate(length, (_) => chars[r.nextInt(chars.length)]).join();
}

String hashPin(String pin, String salt) {
  final bytes = utf8.encode('$salt:$pin');
  return sha256.convert(bytes).toString();
}

bool verifyPin({
  required String pin,
  required String salt,
  required String hash,
}) {
  return hashPin(pin, salt) == hash;
}
