import 'dart:convert';
import 'package:cryptography/cryptography.dart';

class FactoryHash {
  static IHash createHash() {
    return Hash();
  }
}

abstract class IHash {
  Future<String> hashPassword(String password);
}

class Hash implements IHash {
  final List<int> salt = utf8.encode('JDNSJNSHFBssdsK6BGFfdd7_DSBGFUDSU_DJSUDVGBSFBpC');
  final int iterations = 100000;

  @override
  Future<String> hashPassword(String password) async {
    final Pbkdf2 pbkdf2 = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: iterations,
      bits: 256,
    );

    final secretKey = await pbkdf2.deriveKeyFromPassword(
      password: password,
      nonce: salt,
    );

    final secretKeyBytes = await secretKey.extractBytes();
    
    final hashString = base64.encode(secretKeyBytes);

    return hashString;
  }
}
