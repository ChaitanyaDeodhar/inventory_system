import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/sale.dart';
import '../logic/sales_providers.dart';

class SellHistoryScreen extends ConsumerStatefulWidget {
  const SellHistoryScreen({super.key});

  @override
  ConsumerState<SellHistoryScreen> createState() => _SellHistoryScreenState();
}

class _SellHistoryScreenState extends ConsumerState<SellHistoryScreen> {
  DateTime _selectedDate = DateTime.now();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(salesNotifierProvider.notifier).load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(salesNotifierProvider);

    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final filtered = _filterSales(state.sales);

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          _buildDateHeader(),
          const SizedBox(height: 12),
          TextField(
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              labelText: 'Search by customer, sale id, employee, channel, status',
            ),
            onChanged: (value) {
              setState(() {
                _searchQuery = value.trim().toLowerCase();
              });
            },
          ),
          const SizedBox(height: 12),
          Expanded(
            child: filtered.isEmpty
                ? const Center(child: Text('No sales found.'))
                : ListView.separated(
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final sale = filtered[index];
                      return Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Sale #${sale.id}',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              const SizedBox(height: 6),
                              Text('Customer: ${sale.customer.name}'),
                              Text('Product kinds: ${sale.items.length}'),
                              Text('Total quantity: ${_totalQuantity(sale)}'),
                              const SizedBox(height: 4),
                              const Text(
                                'Item details:',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 2),
                              ...sale.items.map(
                                (line) => Text('${line.item.sku} × ${line.quantity}'),
                              ),
                              Text('Created by: ${sale.createdBy}'),
                              Text('Channel: ${sale.channel.toUpperCase()}'),
                              Text('Status: ${sale.status.name}'),
                              Text('Date: ${_formatDate(sale.createdAt)}'),
                              const SizedBox(height: 8),
                              sale.status == SaleStatus.pending
                                  ? ElevatedButton(
                                      onPressed: () {
                                        ref.read(salesNotifierProvider.notifier).confirm(sale.id);
                                      },
                                      child: const Text('Confirm'),
                                    )
                                  : const Icon(Icons.check, color: Colors.green),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () {
            setState(() {
              _selectedDate = _selectedDate.subtract(const Duration(days: 1));
            });
          },
        ),
        Text(
          _formatDate(_selectedDate),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        IconButton(
          icon: const Icon(Icons.chevron_right),
          onPressed: () {
            setState(() {
              _selectedDate = _selectedDate.add(const Duration(days: 1));
            });
          },
        ),
      ],
    );
  }

  List<Sale> _filterSales(List<Sale> sales) {
    if (_searchQuery.isNotEmpty) {
      return sales.where((sale) {
        final searchable = [
          sale.id.toLowerCase(),
          sale.customer.name.toLowerCase(),
          sale.createdBy.toLowerCase(),
          sale.channel.toLowerCase(),
          sale.status.name.toLowerCase(),
          ...sale.items.map((line) => line.item.sku.toLowerCase()),
        ].join(' ');
        return searchable.contains(_searchQuery);
      }).toList();
    }

    return sales.where((sale) {
      final d = sale.createdAt;
      return d.year == _selectedDate.year && d.month == _selectedDate.month && d.day == _selectedDate.day;
    }).toList();
  }

  int _totalQuantity(Sale sale) {
    return sale.items.fold(0, (sum, line) => sum + line.quantity);
  }

  String _formatDate(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];
    final day = date.day.toString().padLeft(2, '0');
    return '$day/${months[date.month - 1]}/${date.year}';
  }
}
