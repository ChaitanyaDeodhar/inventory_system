import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../customers/data/mock_customer_repository.dart';
import '../../../models/customer.dart';
import 'customer_state.dart';

final customerRepositoryProvider = Provider<MockCustomerRepository>((ref) {
  return MockCustomerRepository();
});

class CustomerNotifier extends StateNotifier<CustomerState> {
  CustomerNotifier(this._repository) : super(CustomerState.initial());

  final MockCustomerRepository _repository;

  Future<void> load() async {
    state = state.copyWith(isLoading: true);
    final list = await _repository.fetchAll();
    final sorted = [...list]
      ..sort((a, b) => b.totalExpenditure.compareTo(a.totalExpenditure));
    state = state.copyWith(customers: sorted, isLoading: false);
  }

  Future<void> search(String query) async {
    state = state.copyWith(isLoading: true, searchQuery: query);
    final list = await _repository.search(query);
    final sorted = [...list]
      ..sort((a, b) => b.totalExpenditure.compareTo(a.totalExpenditure));
    state = state.copyWith(customers: sorted, isLoading: false);
  }

  Future<void> add(Customer customer) async {
    await _repository.addCustomer(customer);
    // reload current view after adding
    await load();
  }

  Future<void> addExpenditure({
    required String customerId,
    required double amount,
  }) async {
    await _repository.incrementTotalExpenditure(
      customerId: customerId,
      amount: amount,
    );
    await load();
  }
}

final customerNotifierProvider = StateNotifierProvider<CustomerNotifier, CustomerState>((ref) {
  return CustomerNotifier(ref.watch(customerRepositoryProvider));
});
