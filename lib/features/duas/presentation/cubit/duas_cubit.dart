import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/data/static_data_loader.dart';
import '../../../../core/data/static_models.dart';
import '../../../../core/utils/arabic_text_utils.dart';
import '../../../azkar/domain/models/azkar_category.dart';
import 'duas_state.dart';

/// Controller for `#duas` combining `duas.json` categories with daily Prophetic
/// situation chapters from `adhkar.json` (prayer, adhan, mosque, wudu, travel, etc.)
/// using verbatim source texts and [ArabicTextUtils.normalize] search.
class DuasCubit extends Cubit<DuasState> {
  DuasCubit({required this.staticDataLoader}) : super(const DuasState());

  final StaticDataLoader staticDataLoader;

  Set<String> _primaryDuaCats = const {};

  Future<void> init() async {
    final duasCatalog = await staticDataLoader.loadDuas();
    final adhkarMap = await staticDataLoader.loadAdhkar();
    if (isClosed) return;

    _primaryDuaCats = duasCatalog.categories.keys.toSet();

    final mergedLabels = <String, String>{
      ...duasCatalog.categories,
      for (final cat in AzkarCategoryMeta.duaSituationCategories)
        cat.key: cat.label,
    };

    final mergedItems = <DuaItem>[
      ...duasCatalog.items,
      for (final cat in AzkarCategoryMeta.duaSituationCategories)
        for (final dhikr in (adhkarMap[cat.key] ?? const <DhikrItem>[]))
          DuaItem(
            cat: cat.key,
            title: '${cat.label} — ${dhikr.text}',
            text: dhikr.displayText,
            source: dhikr.source,
            url: dhikr.url,
          ),
    ];

    emit(
      DuasState(
        isLoading: false,
        activeCategory: 'all',
        query: '',
        categoryLabels: Map<String, String>.unmodifiable(mergedLabels),
        allItems: List<DuaItem>.unmodifiable(mergedItems),
        filteredItems: _applyFilter(mergedItems, 'all', ''),
      ),
    );
  }

  void selectCategory(String categoryKey) {
    emit(
      state.copyWith(
        activeCategory: categoryKey,
        filteredItems: _applyFilter(state.allItems, categoryKey, state.query),
      ),
    );
  }

  void setQuery(String query) {
    emit(
      state.copyWith(
        query: query,
        filteredItems: _applyFilter(state.allItems, state.activeCategory, query),
      ),
    );
  }

  List<DuaItem> _applyFilter(
    List<DuaItem> items,
    String categoryKey,
    String query,
  ) {
    final normQ = ArabicTextUtils.normalize(query);
    return items.where((item) {
      if (categoryKey == 'all') {
        if (normQ.isEmpty && !_primaryDuaCats.contains(item.cat)) {
          // By default `'الكل'` mirrors `#duas` primary collection unless searching across all.
          return false;
        }
      } else if (item.cat != categoryKey) {
        return false;
      }

      if (normQ.isEmpty) return true;
      final hay = ArabicTextUtils.normalize(
        '${item.title} ${item.text} ${item.source} ${state.categoryLabels[item.cat] ?? ''}',
      );
      return hay.contains(normQ);
    }).toList(growable: false);
  }
}
