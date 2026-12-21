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
    this.playingItemId,
    this.completionSignal = 0,
    this.focusSignal = 0,
    this.isCustomCategory = false,
    this.isBuiltInModified = false,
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

  /// The item whose recording is the active one in the playlist (it moves
  /// with the automatic continuation), or null when no playlist is loaded.
  final int? playingItemId;

  /// Increments by one each time normal counting completes the whole
  /// session; the view listens for it to show feedback and auto-close.
  final int completionSignal;

  /// Increments whenever the list should scroll to [currentIndex] (a card
  /// was counted or an item completed into the next incomplete one).
  final int focusSignal;

  /// Whether this category is user-created (it can then be deleted).
  final bool isCustomCategory;

  /// Whether the built-in category has saved edits (it can be restored).
  final bool isBuiltInModified;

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
  int get firstIncompleteIndex => firstIncompleteIndexIn(counts);

  /// [firstIncompleteIndex] computed against an explicit [counts] list
  /// (the just-incremented counts before they are emitted).
  int firstIncompleteIndexIn(List<int> counts) {
    for (var i = 0; i < items.length; i++) {
      if (counts[i] < items[i].targetCount) return i;
    }
    return -1;
  }

  ReaderLoaded copyWith({
    List<AzkarItem>? items,
    List<int>? counts,
    int? currentIndex,
    ReadingSettings? settings,
    String? categoryTitle,
    bool? isPlaying,
    int? Function()? playingItemId,
    int? completionSignal,
    int? focusSignal,
    bool? isCustomCategory,
    bool? isBuiltInModified,
  }) => ReaderLoaded(
    items: items ?? this.items,
    counts: counts ?? this.counts,
    currentIndex: currentIndex ?? this.currentIndex,
    settings: settings ?? this.settings,
    categoryTitle: categoryTitle ?? this.categoryTitle,
    isPlaying: isPlaying ?? this.isPlaying,
    playingItemId: playingItemId == null ? this.playingItemId : playingItemId(),
    completionSignal: completionSignal ?? this.completionSignal,
    focusSignal: focusSignal ?? this.focusSignal,
    isCustomCategory: isCustomCategory ?? this.isCustomCategory,
    isBuiltInModified: isBuiltInModified ?? this.isBuiltInModified,
  );
}

final class ReaderFailed extends ReaderState {
  const ReaderFailed(this.failure);

  final Failure failure;
}
