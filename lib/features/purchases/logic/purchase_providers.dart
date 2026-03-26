import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../inventory/logic/inventory_providers.dart';
import '../../purchases/data/mock_purchases_repository.dart';
import '../../../models/purchase.dart';
import 'purchase_state.dart';

final purchaseRepositoryProvider = Provider<MockPurchasesRepository>((ref) {
  return MockPurchasesRepository();
});

class PurchaseNotifier extends StateNotifier<PurchaseState> {
  PurchaseNotifier(this._repository, this._ref) : super(PurchaseState.initial());

  final MockPurchasesRepository _repository;
  final Ref _ref;

  Future<void> load() async {
    state = state.copyWith(isLoading: true);
    final list = await _repository.fetchAll();
    state = state.copyWith(purchases: list, isLoading: false);
  }

  Future<void> add(Purchase purchase) async {
    await _repository.addPurchase(purchase);
    await load();
  }

  Future<void> markDelivered(String purchaseId) async {
    final updated = await _repository.markDelivered(purchaseId);
    if (updated == null) return;

    if (updated.type == PurchaseType.restock) {
      await _ref.read(inventoryNotifierProvider.notifier).increaseStock(updated.item.id, updated.quantity);
    } else {
      await _ref.read(inventoryNotifierProvider.notifier).addOrIncreaseItem(updated.item, updated.quantity);
    }

    await load();
  }
}

final purchaseNotifierProvider = StateNotifierProvider<PurchaseNotifier, PurchaseState>((ref) {
  return PurchaseNotifier(ref.watch(purchaseRepositoryProvider), ref);
});
