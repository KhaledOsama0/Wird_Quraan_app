import 'package:equatable/equatable.dart';

import '../../../../core/data/static_models.dart';

class DuasState extends Equatable {
  const DuasState({
    this.isLoading = true,
    this.activeCategory = 'all',
    this.query = '',
    this.categoryLabels = const {},
    this.allItems = const [],
    this.filteredItems = const [],
  });

  final bool isLoading;
  final String activeCategory;
  final String query;
  final Map<String, String> categoryLabels;
  final List<DuaItem> allItems;
  final List<DuaItem> filteredItems;

  DuasState copyWith({
    bool? isLoading,
    String? activeCategory,
    String? query,
    Map<String, String>? categoryLabels,
    List<DuaItem>? allItems,
    List<DuaItem>? filteredItems,
  }) {
    return DuasState(
      isLoading: isLoading ?? this.isLoading,
      activeCategory: activeCategory ?? this.activeCategory,
      query: query ?? this.query,
      categoryLabels: categoryLabels ?? this.categoryLabels,
      allItems: allItems ?? this.allItems,
      filteredItems: filteredItems ?? this.filteredItems,
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        activeCategory,
        query,
        categoryLabels,
        allItems,
        filteredItems,
      ];
}
