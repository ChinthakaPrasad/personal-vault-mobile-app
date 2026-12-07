import 'dart:math';

class PasswordGeneratorOptions {
  final int length;
  final bool uppercase;
  final bool lowercase;
  final bool numbers;
  final bool symbols;

  const PasswordGeneratorOptions({
    this.length = 20,
    this.uppercase = true,
    this.lowercase = true,
    this.numbers = true,
    this.symbols = true,
  });

  PasswordGeneratorOptions copyWith({
    int? length,
    bool? uppercase,
    bool? lowercase,
    bool? numbers,
    bool? symbols,
  }) {
    return PasswordGeneratorOptions(
      length: length ?? this.length,
      uppercase: uppercase ?? this.uppercase,
      lowercase: lowercase ?? this.lowercase,
      numbers: numbers ?? this.numbers,
      symbols: symbols ?? this.symbols,
    );
  }
}

class PasswordGenerator {
  static const _upper = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
  static const _lower = 'abcdefghijklmnopqrstuvwxyz';
  static const _digits = '0123456789';
  static const _symbols = '!@#\$%^&*()-_=+[]{}|;:,.<>?/~`';

  static final _random = Random.secure();

  static String generate(PasswordGeneratorOptions options) {
    final charPool = StringBuffer();
    final required = <String>[];

    if (options.uppercase) {
      charPool.write(_upper);
      required.add(_upper[_random.nextInt(_upper.length)]);
    }
    if (options.lowercase) {
      charPool.write(_lower);
      required.add(_lower[_random.nextInt(_lower.length)]);
    }
    if (options.numbers) {
      charPool.write(_digits);
      required.add(_digits[_random.nextInt(_digits.length)]);
    }
    if (options.symbols) {
      charPool.write(_symbols);
      required.add(_symbols[_random.nextInt(_symbols.length)]);
    }

    final pool = charPool.toString();
    if (pool.isEmpty) return '';

    final remaining = options.length - required.length;
    final chars = List<String>.from(required);

    for (var i = 0; i < remaining; i++) {
      chars.add(pool[_random.nextInt(pool.length)]);
    }

    chars.shuffle(_random);
    return chars.join();
  }
}
