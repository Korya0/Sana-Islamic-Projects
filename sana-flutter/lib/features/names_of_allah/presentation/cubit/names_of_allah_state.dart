import 'package:flutter/foundation.dart';

import 'package:sana/core/error/failure.dart';
import 'package:sana/features/names_of_allah/data/models/name_of_allah_model.dart';

@immutable
sealed class NamesOfAllahState {
  const NamesOfAllahState();
}

final class NamesOfAllahInitial extends NamesOfAllahState {
  const NamesOfAllahInitial();
}

final class NamesOfAllahLoading extends NamesOfAllahState {
  const NamesOfAllahLoading();
}

final class NamesOfAllahLoaded extends NamesOfAllahState {
  const NamesOfAllahLoaded({
    required this.allNames,
    required this.filteredNames,
    this.searchQuery = '',
  });

  final List<NameOfAllahModel> allNames;
  final List<NameOfAllahModel> filteredNames;
  final String searchQuery;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NamesOfAllahLoaded &&
          listEquals(allNames, other.allNames) &&
          listEquals(filteredNames, other.filteredNames) &&
          searchQuery == other.searchQuery;

  @override
  int get hashCode => Object.hash(
    Object.hashAll(allNames),
    Object.hashAll(filteredNames),
    searchQuery,
  );
}

final class NamesOfAllahError extends NamesOfAllahState {
  const NamesOfAllahError(this.failure);

  final Failure failure;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NamesOfAllahError && failure == other.failure;

  @override
  int get hashCode => failure.hashCode;
}
