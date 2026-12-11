import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/persistence/database_provider.dart';
import '../data/companion_history_repository.dart';
import 'companion_service.dart';

/// Azar para elegir frases. Las pruebas lo reemplazan por uno con semilla.
final companionRandomProvider = Provider<Random>((ref) => Random());

final companionServiceProvider = Provider<CompanionService>(
  (ref) => CompanionService(
    CompanionHistoryRepository(ref.watch(appDatabaseProvider).requireValue),
    ref.watch(companionRandomProvider),
  ),
);
