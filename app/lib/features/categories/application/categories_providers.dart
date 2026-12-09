import 'package:finance_core/finance_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/persistence/clock.dart';
import '../../../core/persistence/database_provider.dart';
import '../data/drift_category_repository.dart';
import 'categories_service.dart';

final categoryRepositoryProvider = Provider<CategoryRepository>(
  (ref) => DriftCategoryRepository(
    ref.watch(appDatabaseProvider).requireValue,
    clock: ref.watch(clockProvider),
  ),
);

final categoriesServiceProvider = Provider<CategoriesService>(
  (ref) => CategoriesService(
    ref.watch(categoryRepositoryProvider),
    newId: const Uuid().v7,
  ),
);

final categoriesStreamProvider = StreamProvider<List<Category>>(
  (ref) => ref.watch(categoryRepositoryProvider).watchAll(),
);
