import '../../../models/purchase.dart';

class PurchaseState {
  final List<Purchase> purchases;
  final bool isLoading;

  PurchaseState({required this.purchases, required this.isLoading});

  factory PurchaseState.initial() => PurchaseState(purchases: [], isLoading: true);

  PurchaseState copyWith({List<Purchase>? purchases, bool? isLoading}) {
    return PurchaseState(
      purchases: purchases ?? this.purchases,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}
