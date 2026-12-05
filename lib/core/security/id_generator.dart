import 'package:uuid/uuid.dart';

/// UUIDv7 generator for time-ordered, unique identifiers.
class IdGenerator {
  static const _uuid = Uuid();

  static String newId() => _uuid.v7();
}
