import 'package:sana/core/error/failure.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';
import 'package:sana/features/adhkar/domain/entities/reading_settings.dart';

sealed class ReaderState {
  const ReaderState();
}

final class ReaderInitial extends ReaderState {
  const ReaderInitial();
}

final class ReaderLoading extends ReaderState {
  const ReaderLoading();
}

final class ReaderLoaded extends ReaderState {
  const ReaderLoaded({
    required this.items,
    required this.counts,
    required this.currentIndex,
    required this.settings,
    this.categoryTitle = '',
    this.isPlaying = false,
    this.completionSignal = 0,
  });

  /// Category items in bundled order.
  final List<AzkarItem> items;

  /// Repetition counts parallel to [items]. Session-only: never persisted.
  final List<int> counts;

  final int currentIndex;

  final ReadingSettings settings;

  /// Full category name shown in the header and copied text.
  final String categoryTitle;

  /// Whether the bundled audio playlist is playing right now.
  final bool isPlaying;

  /// Increments by one each time normal counting completes the whole
  /// session; the view listens for it to show feedback and auto-close.
  final int completionSignal;

  AzkarItem? get currentItem => items.isEmpty ? null : items[currentIndex];

  int get currentCount => items.isEmpty ? 0 : counts[currentIndex];

  int get completedItems {
    var completed = 0;
    for (var i = 0; i < items.length; i++) {
      if (counts[i] >= items[i].targetCount) completed++;
    }
    return completed;
  }

  int get totalItems => items.length;

  bool get isComplete => items.isNotEmpty && completedItems == items.length;

  /// Started but unfinished progress asks for exit confirmation (Part 1).
  bool get needsExitConfirmation =>
      !isComplete && counts.any((count) => count > 0);

  /// Index of the first item below its target, or -1 when all complete.
  int get firstIncompleteIndex {
    for (var i = 0; i < items.length; i++) {
      if (counts[i] < items[i].targetCount) return i;
    }
    return -1;
  }

  ReaderLoaded copyWith({
    List<int>? counts,
    int? currentIndex,
    ReadingSettings? settings,
    String? categoryTitle,
    bool? isPlaying,
    int? completionSignal,
  }) => ReaderLoaded(
    items: items,
    counts: counts ?? this.counts,
    currentIndex: currentIndex ?? this.currentIndex,
    settings: settings ?? this.settings,
    categoryTitle: categoryTitle ?? this.categoryTitle,
    isPlaying: isPlaying ?? this.isPlaying,
    completionSignal: completionSignal ?? this.completionSignal,
  );
}

final class ReaderFailed extends ReaderState {
  const ReaderFailed(this.failure);

  final Failure failure;
}
