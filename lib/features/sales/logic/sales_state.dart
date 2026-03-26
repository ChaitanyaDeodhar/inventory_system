import '../../../models/sale.dart';

class SalesState {
  final List<Sale> sales;
  final bool isLoading;

  SalesState({required this.sales, required this.isLoading});

  factory SalesState.initial() => SalesState(sales: [], isLoading: true);

  SalesState copyWith({List<Sale>? sales, bool? isLoading}) {
    return SalesState(
      sales: sales ?? this.sales,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}
