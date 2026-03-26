import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../sales/data/mock_sales_repository.dart';
import '../../inventory/logic/inventory_providers.dart';
import '../../customers/logic/customer_providers.dart';
import '../../../models/sale.dart';
import 'sales_state.dart';

final salesRepositoryProvider = Provider<MockSalesRepository>((ref) {
  return MockSalesRepository();
});

class SalesNotifier extends StateNotifier<SalesState> {
  SalesNotifier(this._repository, this._ref) : super(SalesState.initial());

  final MockSalesRepository _repository;
  final Ref _ref;

  Future<void> load() async {
    state = state.copyWith(isLoading: true);
    final list = await _repository.fetchAll();
    state = state.copyWith(sales: list, isLoading: false);
  }

  Future<void> add(Sale sale) async {
    await _repository.addSale(sale);
    await load();
  }

  Future<void> confirm(String saleId) async {
    final sale = state.sales.where((s) => s.id == saleId).cast<Sale?>().firstWhere(
          (s) => s != null,
          orElse: () => null,
        );

    if (sale != null && sale.status == SaleStatus.pending) {
      final counts = <String, int>{};
      var saleTotal = 0.0;

      for (final line in sale.items) {
        counts[line.item.id] = (counts[line.item.id] ?? 0) + line.quantity;
        saleTotal += line.item.price * line.quantity;
      }

      final inventory = _ref.read(inventoryNotifierProvider.notifier);
      for (final entry in counts.entries) {
        await inventory.decreaseStock(entry.key, entry.value);
      }

      await _ref.read(customerNotifierProvider.notifier).addExpenditure(
            customerId: sale.customer.id,
            amount: saleTotal,
          );
    }

    await _repository.confirmSale(saleId);
    await load();
  }
}

final salesNotifierProvider = StateNotifierProvider<SalesNotifier, SalesState>((ref) {
  return SalesNotifier(ref.watch(salesRepositoryProvider), ref);
});
