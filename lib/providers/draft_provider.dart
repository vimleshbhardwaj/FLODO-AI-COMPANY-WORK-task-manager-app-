import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'shared_prefs_provider.dart';

class DraftData {
  final String title;
  final String description;

  DraftData({this.title = '', this.description = ''});
}

final draftProvider = NotifierProvider<DraftNotifier, DraftData>(DraftNotifier.new);

class DraftNotifier extends Notifier<DraftData> {
  static const _titleKey = 'draft_title';
  static const _descKey = 'draft_description';

  @override
  DraftData build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final title = prefs.getString(_titleKey) ?? '';
    final description = prefs.getString(_descKey) ?? '';
    return DraftData(title: title, description: description);
  }

  void updateDraft(String title, String description) {
    if (state.title == title && state.description == description) return;
    
    state = DraftData(title: title, description: description);
    
    final prefs = ref.read(sharedPreferencesProvider);
    prefs.setString(_titleKey, title);
    prefs.setString(_descKey, description);
  }

  void clearDraft() {
    state = DraftData();
    final prefs = ref.read(sharedPreferencesProvider);
    prefs.remove(_titleKey);
    prefs.remove(_descKey);
  }
}
