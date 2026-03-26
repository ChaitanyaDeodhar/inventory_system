import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../inventory/data/mock_inventory_repository.dart';
import '../../../models/inventory_item.dart';
import 'inventory_state.dart';

final inventoryRepositoryProvider = Provider<MockInventoryRepository>((ref) {
  return MockInventoryRepository();
});

class InventoryNotifier extends StateNotifier<InventoryState> {
  InventoryNotifier(this._repository) : super(InventoryState.initial());

  final MockInventoryRepository _repository;

  Future<void> load({required bool isOnline}) async {
    state = state.copyWith(isLoading: true);
    final items = await _repository.fetchByOnline(isOnline);
    state = state.copyWith(items: items, isLoading: false, searchQuery: '');
  }

  Future<void> search(String query) async {
    state = state.copyWith(isLoading: true, searchQuery: query);
    final allItems = await _repository.fetchAll();
    
    // Filter items based on search query
    final lower = query.trim().toLowerCase();
    final filtered = lower.isEmpty
        ? allItems
        : allItems.where((item) =>
            item.name.toLowerCase().contains(lower) ||
            item.sku.toLowerCase().contains(lower)).toList();
    
    state = state.copyWith(items: filtered, isLoading: false);
  }

  Future<void> updateThreshold(String id, int threshold) async {
    await _repository.updateRestockThreshold(id, threshold);
    final updated = state.items
        .map((item) => item.id == id ? item.copyWith(restockThreshold: threshold) : item)
        .toList();
    state = state.copyWith(items: updated);
  }

  Future<void> decreaseStock(String id, int quantity) async {
    await _repository.decrementStock(id, quantity);
    final updated = state.items
        .map((item) => item.id == id ? item.copyWith(stock: (item.stock - quantity).clamp(0, 1 << 30)) : item)
        .toList();
    state = state.copyWith(items: updated);
  }

  Future<void> increaseStock(String id, int quantity) async {
    await _repository.incrementStock(id, quantity);
    final updated = state.items
        .map((item) => item.id == id ? item.copyWith(stock: item.stock + quantity) : item)
        .toList();
    state = state.copyWith(items: updated);
  }

  Future<void> addOrIncreaseItem(InventoryItem item, int quantity) async {
    await _repository.addOrIncrementItem(item, quantity);
    final index = state.items.indexWhere((existing) => existing.id == item.id);

    if (index == -1) {
      state = state.copyWith(items: [...state.items, item.copyWith(stock: quantity)]);
      return;
    }

    final updated = [...state.items];
    final existing = updated[index];
    updated[index] = existing.copyWith(stock: existing.stock + quantity);
    state = state.copyWith(items: updated);
  }
}

final inventoryNotifierProvider = StateNotifierProvider<InventoryNotifier, InventoryState>((ref) {
  return InventoryNotifier(ref.watch(inventoryRepositoryProvider));
});

final lowStockProvider = FutureProvider.autoDispose<List<InventoryItem>>((ref) async {
  final repo = ref.watch(inventoryRepositoryProvider);
  return repo.fetchLowStock();
});
