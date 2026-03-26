import '../../../models/customer.dart';

class CustomerState {
  final List<Customer> customers;
  final bool isLoading;
  final String searchQuery;

  CustomerState({
    required this.customers,
    required this.isLoading,
    required this.searchQuery,
  });

  factory CustomerState.initial() => CustomerState(customers: [], isLoading: true, searchQuery: '');

  CustomerState copyWith({
    List<Customer>? customers,
    bool? isLoading,
    String? searchQuery,
  }) {
    return CustomerState(
      customers: customers ?? this.customers,
      isLoading: isLoading ?? this.isLoading,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}
