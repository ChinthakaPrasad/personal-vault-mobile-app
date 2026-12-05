import 'package:drift/drift.dart';

import 'package:personal_vault/core/database/connection/native.dart'
    if (dart.library.html) 'package:personal_vault/core/database/connection/web.dart'
    as impl;

DatabaseConnection connect() => impl.connect();
