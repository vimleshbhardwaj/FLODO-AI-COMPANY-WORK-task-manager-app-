import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final searchProvider = NotifierProvider<SearchNotifier, String>(SearchNotifier.new);

class SearchNotifier extends Notifier<String> {
  Timer? _debounceTimer;

  @override
  String build() {
    return '';
  }

  void onSearchChanged(String query) {
    if (_debounceTimer?.isActive ?? false) {
      _debounceTimer!.cancel();
    }
    
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      state = query;
    });
  }

  void clearSearch() {
    if (_debounceTimer?.isActive ?? false) {
      _debounceTimer!.cancel();
    }
    state = '';
  }
}
