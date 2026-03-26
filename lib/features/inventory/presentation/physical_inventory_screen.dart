import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../features/auth/logic/auth_providers.dart';
import '../../../models/inventory_item.dart';
import '../../../models/user_role.dart';
import '../../inventory/logic/inventory_providers.dart';

class PhysicalInventoryScreen extends ConsumerStatefulWidget {
  const PhysicalInventoryScreen({super.key});

  @override
  ConsumerState<PhysicalInventoryScreen> createState() => _PhysicalInventoryScreenState();
}

class _PhysicalInventoryScreenState extends ConsumerState<PhysicalInventoryScreen> {
  @override
  void initState() {
    super.initState();
    // Load physical inventory when this screen is loaded
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(inventoryNotifierProvider.notifier).load(isOnline: false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authNotifierProvider);
    final isBoss = auth.role == UserRole.boss;
    final inventoryState = ref.watch(inventoryNotifierProvider);

    if (inventoryState.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Physical Store Inventory', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Expanded(
            child: SingleChildScrollView(
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('Product')),
                  DataColumn(label: Text('SKU')),
                  DataColumn(label: Text('Stock')),
                  DataColumn(label: Text('Price')),
                  DataColumn(label: Text('Restock Threshold')),
                  DataColumn(label: Text('Actions')),
                ],
                rows: inventoryState.items.map((item) {
                  return DataRow(cells: [
                    DataCell(Text(item.name)),
                    DataCell(Text(item.sku)),
                    DataCell(Text(item.stock.toString())),
                    DataCell(Text('\$${item.price.toStringAsFixed(2)}')),
                    DataCell(Text(item.restockThreshold.toString())),
                    DataCell(isBoss
                        ? IconButton(
                            tooltip: 'Edit threshold',
                            icon: const Icon(Icons.edit),
                            onPressed: () {
                              _showEditThresholdDialog(context, item);
                            },
                          )
                        : const SizedBox.shrink()),
                  ]);
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditThresholdDialog(BuildContext context, InventoryItem item) {
    final controller = TextEditingController(text: item.restockThreshold.toString());

    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Restock Threshold'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Threshold'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final value = int.tryParse(controller.text);
                if (value != null) {
                  ref.read(inventoryNotifierProvider.notifier).updateThreshold(item.id, value);
                  Navigator.of(context).pop();
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }
}
