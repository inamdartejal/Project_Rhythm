import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/pattern_model.dart';
import '../../../core/services/storage_service.dart';

class GlobalPatternsNotifier extends AsyncNotifier<List<PatternModel>> {
  @override
  Future<List<PatternModel>> build() async {
    return await StorageService.getGlobalPatterns();
  }

  Future<void> savePattern(PatternModel pattern) async {
    final current = state.value ?? [];
    final index = current.indexWhere((p) => p.id == pattern.id);
    List<PatternModel> updated;
    if (index >= 0) {
      updated = [...current];
      updated[index] = pattern;
    } else {
      updated = [...current, pattern];
    }
    state = AsyncData(updated);
    await StorageService.saveGlobalPatterns(updated);
  }

  Future<void> deletePattern(String patternId) async {
    final current = state.value ?? [];
    final updated = current.where((p) => p.id != patternId).toList();
    state = AsyncData(updated);
    await StorageService.saveGlobalPatterns(updated);
  }
}

final globalPatternsNotifierProvider =
    AsyncNotifierProvider<GlobalPatternsNotifier, List<PatternModel>>(() {
  return GlobalPatternsNotifier();
});
