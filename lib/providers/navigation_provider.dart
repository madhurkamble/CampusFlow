import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Manages the selected primary navigation index in the responsive app shell.
class NavigationIndexNotifier extends Notifier<int> {
  @override
  int build() => 0;

  /// Updates the active navigation destination index.
  void setIndex(int index) {
    if (index < 0) return;
    state = index;
  }
}

/// Provides the currently selected navigation tab/rail index.
final navigationIndexProvider = NotifierProvider<NavigationIndexNotifier, int>(
  NavigationIndexNotifier.new,
);
