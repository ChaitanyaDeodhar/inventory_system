import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/customer.dart';
import '../../../models/inventory_item.dart';
import '../../../models/sale.dart';
import '../../../shared/components/searchable_dropdown.dart';
import '../../customers/logic/customer_providers.dart';
import '../../inventory/logic/inventory_providers.dart';
import '../logic/sales_providers.dart';

class NewSaleScreen extends ConsumerStatefulWidget {
  const NewSaleScreen({super.key});

  @override
  ConsumerState<NewSaleScreen> createState() => _NewSaleScreenState();
}

class _SaleLine {
  final InventoryItem item;
  final int quantity;

  _SaleLine({required this.item, required this.quantity});
}

class _NewSaleScreenState extends ConsumerState<NewSaleScreen> {
  Customer? _selectedCustomer;
  InventoryItem? _selectedProduct;
  String _selectedChannel = 'physical';
  String _selectedEmployee = 'Employee 1';
  int _quantity = 1;
  final List<_SaleLine> _lineItems = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(customerNotifierProvider.notifier).load();
      ref.read(inventoryNotifierProvider.notifier).load(isOnline: false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final customerState = ref.watch(customerNotifierProvider);
    final inventoryState = ref.watch(inventoryNotifierProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Create a new sale',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          SearchableDropdown<Customer>(
            items: customerState.customers,
            selectedItem: _selectedCustomer,
            hintText: 'Select customer',
            isLoading: customerState.isLoading,
            itemLabel: (customer) => customer.name,
            searchLabel: (customer) => '${customer.phone} - ${customer.district}',
            onChanged: (customer) {
              setState(() {
                _selectedCustomer = customer;
              });
            },
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _selectedChannel,
            decoration: const InputDecoration(labelText: 'Sale channel'),
            items: const [
              DropdownMenuItem(value: 'physical', child: Text('Physical Store')),
              DropdownMenuItem(value: 'online', child: Text('Online Store')),
            ],
            onChanged: (channel) {
              if (channel == null) return;
              setState(() {
                _selectedChannel = channel;
              });
            },
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _selectedEmployee,
            decoration: const InputDecoration(labelText: 'Employee name'),
            items: const [
              DropdownMenuItem(value: 'Employee 1', child: Text('Employee 1')),
              DropdownMenuItem(value: 'Employee 2', child: Text('Employee 2')),
              DropdownMenuItem(value: 'Employee 3', child: Text('Employee 3')),
            ],
            onChanged: (employee) {
              if (employee == null) return;
              setState(() {
                _selectedEmployee = employee;
              });
            },
          ),
          const SizedBox(height: 16),
          SearchableDropdown<InventoryItem>(
            items: inventoryState.items,
            selectedItem: _selectedProduct,
            hintText: 'Select product',
            isLoading: inventoryState.isLoading,
            itemLabel: (item) => item.name,
            searchLabel: (item) => '${item.sku} - Stock: ${item.stock}',
            onChanged: (product) {
              setState(() {
                _selectedProduct = product;
              });
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              SizedBox(
                width: 96,
                child: TextFormField(
                  initialValue: _quantity.toString(),
                  decoration: const InputDecoration(labelText: 'Qty'),
                  keyboardType: TextInputType.number,
                  onChanged: (value) {
                    setState(() {
                      _quantity = int.tryParse(value) ?? 1;
                    });
                  },
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: _selectedProduct == null ? null : _addLineItem,
                child: const Text('Add'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_lineItems.isEmpty)
            const Center(child: Text('Add products to create a pending sale.'))
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _lineItems.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final line = _lineItems[index];
                return ListTile(
                  title: Text(line.item.name),
                  subtitle: Text('Qty: ${line.quantity}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () {
                      setState(() {
                        _lineItems.removeAt(index);
                      });
                    },
                  ),
                );
              },
            ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _canSubmit() ? _submitSale : null,
            child: const Text('Create Pending Sale'),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  bool _canSubmit() {
    return _selectedCustomer != null && _lineItems.isNotEmpty;
  }

  void _addLineItem() {
    if (_selectedProduct == null || _quantity <= 0) return;

    setState(() {
      _lineItems.add(_SaleLine(item: _selectedProduct!, quantity: _quantity));
    });
  }

  Future<void> _submitSale() async {
    final sale = Sale(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      customer: _selectedCustomer!,
      items: _lineItems
          .map((line) => SaleLineItem(item: line.item, quantity: line.quantity))
          .toList(),
      createdAt: DateTime.now(),
      status: SaleStatus.pending,
      createdBy: _selectedEmployee,
      channel: _selectedChannel,
    );

    await ref.read(salesNotifierProvider.notifier).add(sale);

    if (!mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(
      const SnackBar(content: Text('Pending sale created')),
    );

    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }
}
