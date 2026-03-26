import '../../../models/inventory_item.dart';

class InventoryState {
  final List<InventoryItem> items;
  final bool isLoading;
  final String searchQuery;

  InventoryState({
    required this.items,
    required this.isLoading,
    required this.searchQuery,
  });

  factory InventoryState.initial() => InventoryState(items: [], isLoading: true, searchQuery: '');

  InventoryState copyWith({
    List<InventoryItem>? items,
    bool? isLoading,
    String? searchQuery,
  }) {
    return InventoryState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}
