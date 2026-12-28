import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

/// Password strength levels for registration feedback.
enum PasswordStrength {
  weak('Weak', 0.33),
  fair('Fair', 0.66),
  strong('Strong', 1.0);

  const PasswordStrength(this.label, this.progress);

  final String label;
  final double progress;
}

/// Pure-Dart cryptographic hashing, salt generation, and form validation
/// helpers for offline-first authentication.
class AuthSecurity {
  const AuthSecurity._();

  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );
  static final RegExp _upperRegex = RegExp(r'[A-Z]');
  static final RegExp _lowerRegex = RegExp(r'[a-z]');
  static final RegExp _digitRegex = RegExp(r'[0-9]');
  static final RegExp _specialRegex = RegExp(r'[!@#$%^&*(),.?":{}|<>_\-+=~`/\\\[\]]');

  static String normalizeEmail(String email) => email.trim().toLowerCase();

  /// Generates a 16-byte cryptographically random hex salt.
  static String generateSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return _bytesToHex(bytes);
  }

  /// Derives a stretched SHA-256 hash using 1,000 iterations of `salt:password`.
  static String hashPassword(String password, String salt) {
    var digest = _sha256Bytes(utf8.encode('$salt:$password'));
    for (var i = 0; i < 999; i++) {
      final combined = <int>[...digest, ...utf8.encode(salt)];
      digest = _sha256Bytes(combined);
    }
    return _bytesToHex(digest);
  }

  /// Constant-time comparison to avoid timing side channels.
  static bool verifyPassword(
    String password,
    String salt,
    String expectedHash,
  ) {
    final actualHash = hashPassword(password, salt);
    if (actualHash.length != expectedHash.length) return false;
    var diff = 0;
    for (var i = 0; i < actualHash.length; i++) {
      diff |= actualHash.codeUnitAt(i) ^ expectedHash.codeUnitAt(i);
    }
    return diff == 0;
  }

  static String? validateFullName(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return 'Please enter your full name.';
    }
    if (trimmed.length < 2) {
      return 'Name must be at least 2 characters.';
    }
    if (trimmed.length > 60) {
      return 'Name must be 60 characters or fewer.';
    }
    return null;
  }

  static String? validateEmail(String? value) {
    final trimmed = normalizeEmail(value ?? '');
    if (trimmed.isEmpty) {
      return 'Please enter your email address.';
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Please enter a valid email address.';
    }
    return null;
  }

  static String? validateLoginPassword(String? value) {
    final raw = value ?? '';
    if (raw.isEmpty) {
      return 'Please enter your password.';
    }
    if (raw.length < 8) {
      return 'Password must be at least 8 characters.';
    }
    return null;
  }

  static String? validateRegistrationPassword(String? value) {
    final raw = value ?? '';
    if (raw.isEmpty) {
      return 'Please create a password.';
    }
    if (raw.length < 8) {
      return 'Use at least 8 characters.';
    }
    if (!_upperRegex.hasMatch(raw)) {
      return 'Include at least one uppercase letter.';
    }
    if (!_lowerRegex.hasMatch(raw)) {
      return 'Include at least one lowercase letter.';
    }
    if (!_digitRegex.hasMatch(raw)) {
      return 'Include at least one number.';
    }
    return null;
  }

  static String? validateConfirmPassword(String? value, String password) {
    final raw = value ?? '';
    if (raw.isEmpty) {
      return 'Please confirm your password.';
    }
    if (raw != password) {
      return 'Passwords do not match.';
    }
    return null;
  }

  static PasswordStrength evaluateStrength(String password) {
    var score = 0;
    if (password.length >= 8) score++;
    if (password.length >= 12) score++;
    if (_upperRegex.hasMatch(password)) score++;
    if (_lowerRegex.hasMatch(password)) score++;
    if (_digitRegex.hasMatch(password)) score++;
    if (_specialRegex.hasMatch(password)) score++;

    if (score >= 5) return PasswordStrength.strong;
    if (score >= 3) return PasswordStrength.fair;
    return PasswordStrength.weak;
  }

  static bool hasMinLength(String password) => password.length >= 8;
  static bool hasUppercase(String password) => _upperRegex.hasMatch(password);
  static bool hasLowercase(String password) => _lowerRegex.hasMatch(password);
  static bool hasDigit(String password) => _digitRegex.hasMatch(password);

  static String _bytesToHex(List<int> bytes) {
    final buffer = StringBuffer();
    for (final byte in bytes) {
      buffer.write(byte.toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
  }

  // Standard FIPS 180-4 SHA-256 implementation.
  static List<int> _sha256Bytes(List<int> input) {
    const k = <int>[
      0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1,
      0x923f82a4, 0xab1c5ed5, 0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3,
      0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174, 0xe49b69c1, 0xefbe4786,
      0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
      0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147,
      0x06ca6351, 0x14292967, 0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13,
      0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85, 0xa2bfe8a1, 0xa81a664b,
      0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
      0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a,
      0x5b9cca4f, 0x682e6ff3, 0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208,
      0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
    ];

    var h0 = 0x6a09e667;
    var h1 = 0xbb67ae85;
    var h2 = 0x3c6ef372;
    var h3 = 0xa54ff53a;
    var h4 = 0x510e527f;
    var h5 = 0x9b05688c;
    var h6 = 0x1f83d9ab;
    var h7 = 0x5be0cd19;

    final bitLen = input.length * 8;
    final padded = <int>[...input, 0x80];
    while ((padded.length % 64) != 56) {
      padded.add(0);
    }
    for (var shift = 56; shift >= 0; shift -= 8) {
      padded.add((bitLen >> shift) & 0xff);
    }

    final w = Uint32List(64);
    for (var chunk = 0; chunk < padded.length; chunk += 64) {
      for (var i = 0; i < 16; i++) {
        final offset = chunk + i * 4;
        w[i] = ((padded[offset] & 0xff) << 24) |
            ((padded[offset + 1] & 0xff) << 16) |
            ((padded[offset + 2] & 0xff) << 8) |
            (padded[offset + 3] & 0xff);
      }
      for (var i = 16; i < 64; i++) {
        final s0 = _rotr(w[i - 15], 7) ^ _rotr(w[i - 15], 18) ^ (w[i - 15] >> 3);
        final s1 = _rotr(w[i - 2], 17) ^ _rotr(w[i - 2], 19) ^ (w[i - 2] >> 10);
        w[i] = (w[i - 16] + s0 + w[i - 7] + s1) & 0xffffffff;
      }

      var a = h0;
      var b = h1;
      var c = h2;
      var d = h3;
      var e = h4;
      var f = h5;
      var g = h6;
      var h = h7;

      for (var i = 0; i < 64; i++) {
        final s1 = _rotr(e, 6) ^ _rotr(e, 11) ^ _rotr(e, 25);
        final ch = (e & f) ^ ((~e & 0xffffffff) & g);
        final temp1 = (h + s1 + ch + k[i] + w[i]) & 0xffffffff;
        final s0 = _rotr(a, 2) ^ _rotr(a, 13) ^ _rotr(a, 22);
        final maj = (a & b) ^ (a & c) ^ (b & c);
        final temp2 = (s0 + maj) & 0xffffffff;

        h = g;
        g = f;
        f = e;
        e = (d + temp1) & 0xffffffff;
        d = c;
        c = b;
        b = a;
        a = (temp1 + temp2) & 0xffffffff;
      }

      h0 = (h0 + a) & 0xffffffff;
      h1 = (h1 + b) & 0xffffffff;
      h2 = (h2 + c) & 0xffffffff;
      h3 = (h3 + d) & 0xffffffff;
      h4 = (h4 + e) & 0xffffffff;
      h5 = (h5 + f) & 0xffffffff;
      h6 = (h6 + g) & 0xffffffff;
      h7 = (h7 + h) & 0xffffffff;
    }

    final result = <int>[];
    for (final val in [h0, h1, h2, h3, h4, h5, h6, h7]) {
      result.add((val >> 24) & 0xff);
      result.add((val >> 16) & 0xff);
      result.add((val >> 8) & 0xff);
      result.add(val & 0xff);
    }
    return result;
  }

  static int _rotr(int value, int bits) {
    final v = value & 0xffffffff;
    return ((v >> bits) | ((v << (32 - bits)) & 0xffffffff)) & 0xffffffff;
  }
}
