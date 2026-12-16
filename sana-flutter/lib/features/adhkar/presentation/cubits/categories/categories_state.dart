import 'package:sana/core/error/failure.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_category.dart';

sealed class CategoriesState {
  const CategoriesState();
}

final class CategoriesInitial extends CategoriesState {
  const CategoriesInitial();
}

final class CategoriesLoading extends CategoriesState {
  const CategoriesLoading();
}

final class CategoriesLoaded extends CategoriesState {
  const CategoriesLoaded(this.categories);

  /// Bundled categories in display order (built-ins first in P1;
  /// custom ordering lands with the custom-azkar phase).
  final List<AzkarCategory> categories;
}

final class CategoriesFailed extends CategoriesState {
  const CategoriesFailed(this.failure);

  final Failure failure;
}
