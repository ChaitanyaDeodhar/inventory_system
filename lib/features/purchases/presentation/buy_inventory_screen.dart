import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/inventory_item.dart';
import '../../../models/purchase.dart';
import '../../inventory/logic/inventory_providers.dart';
import '../../purchases/logic/purchase_providers.dart';

class BuyInventoryScreen extends ConsumerStatefulWidget {
  const BuyInventoryScreen({super.key});

  @override
  ConsumerState<BuyInventoryScreen> createState() => _BuyInventoryScreenState();
}

class _BuyInventoryScreenState extends ConsumerState<BuyInventoryScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  InventoryItem? _selectedItem;
  int _quantity = 1;
  DateTime _selectedHistoryDate = DateTime.now();
  String _historySearchQuery = '';

  final _newItemNameController = TextEditingController();
  final _newOrderIdController = TextEditingController();
  final _newItemSkuController = TextEditingController();
  final _newItemPriceController = TextEditingController();
  final _newItemQuantityController = TextEditingController(text: '1');

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(purchaseNotifierProvider.notifier).load();
      ref.read(inventoryNotifierProvider.notifier).load(isOnline: true);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _newItemNameController.dispose();
    _newOrderIdController.dispose();
    _newItemSkuController.dispose();
    _newItemPriceController.dispose();
    _newItemQuantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final purchaseState = ref.watch(purchaseNotifierProvider);
    final inventoryState = ref.watch(inventoryNotifierProvider);

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Buy Inventory', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          TabBar(
            controller: _tabController,
            tabs: const [
              Tab(text: 'History'),
              Tab(text: 'New Order'),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                purchaseState.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _buildHistory(purchaseState.purchases),
                _buildNewOrder(inventoryState.items),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistory(List<Purchase> purchases) {
    final filtered = _filterPurchases(purchases);

    return Column(
      children: [
        _buildHistoryDateHeader(),
        const SizedBox(height: 10),
        TextField(
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            labelText: 'Search by order id, item, type',
          ),
          onChanged: (value) {
            setState(() {
              _historySearchQuery = value.trim().toLowerCase();
            });
          },
        ),
        const SizedBox(height: 12),
        Expanded(
          child: filtered.isEmpty
              ? const Center(child: Text('No purchase history found.'))
              : ListView.separated(
                  itemCount: filtered.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final purchase = filtered[index];
                    return Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              purchase.item.name,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            const SizedBox(height: 6),
                            Text('Order ID: ${purchase.id}'),
                            Text('SKU: ${purchase.item.sku}'),
                            Text('Price: \$${purchase.item.price.toStringAsFixed(2)}'),
                            Text('Quantity: ${purchase.quantity}'),
                            Text('Type: ${purchase.type.name}'),
                            Text('Status: ${purchase.isDelivered ? 'Delivered' : 'Pending Delivery'}'),
                            Text('Date: ${_formatDate(purchase.createdAt)}'),
                            const SizedBox(height: 8),
                            if (!purchase.isDelivered)
                              ElevatedButton(
                                onPressed: () async {
                                  final messenger = ScaffoldMessenger.of(context);
                                  await ref.read(purchaseNotifierProvider.notifier).markDelivered(purchase.id);
                                  if (!mounted) return;
                                  messenger.showSnackBar(
                                    const SnackBar(content: Text('Purchase marked as delivered')),
                                  );
                                },
                                child: const Text('Mark Delivered'),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildNewOrder(List<InventoryItem> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<InventoryItem>(
          initialValue: items.any((item) => item.id == _selectedItem?.id)
              ? items.firstWhere((item) => item.id == _selectedItem!.id)
              : null,
          hint: const Text('Select existing product to restock'),
          items: items
              .map((item) => DropdownMenuItem(value: item, child: Text(item.name)))
              .toList(),
          onChanged: (value) {
            setState(() {
              _selectedItem = value;
            });
          },
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            SizedBox(
              width: 120,
              child: TextFormField(
                initialValue: _quantity.toString(),
                decoration: const InputDecoration(labelText: 'Quantity'),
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
              onPressed: _selectedItem == null ? null : _placeRestockOrder,
              child: const Text('Restock'),
            ),
          ],
        ),
        const SizedBox(height: 20),
        const Divider(),
        const SizedBox(height: 12),
        const Text(
          'Add New Item Order',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _newItemNameController,
          decoration: const InputDecoration(labelText: 'Item Name'),
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: _newOrderIdController,
          decoration: const InputDecoration(labelText: 'Order ID'),
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: _newItemSkuController,
          decoration: const InputDecoration(labelText: 'SKU'),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _newItemPriceController,
                decoration: const InputDecoration(labelText: 'Price'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _newItemQuantityController,
                decoration: const InputDecoration(labelText: 'Quantity'),
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: _placeNewItemOrder,
          child: const Text('Add New Item Order'),
        ),
      ],
    );
  }

  Future<void> _placeRestockOrder() async {
    if (_selectedItem == null || _quantity <= 0) return;
    final purchase = Purchase(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      item: _selectedItem!,
      quantity: _quantity,
      createdAt: DateTime.now(),
      type: PurchaseType.restock,
    );

    await ref.read(purchaseNotifierProvider.notifier).add(purchase);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Restock order created. Inventory will update on delivery.')),
    );
  }

  Future<void> _placeNewItemOrder() async {
    final itemName = _newItemNameController.text.trim();
    final orderId = _newOrderIdController.text.trim();
    final sku = _newItemSkuController.text.trim();
    final priceText = _newItemPriceController.text.trim();
    final price = double.tryParse(priceText);
    final quantity = int.tryParse(_newItemQuantityController.text.trim()) ?? 0;

    if (itemName.isEmpty || orderId.isEmpty || sku.isEmpty || price == null || price <= 0 || quantity <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill item name, order id, SKU, valid price, and valid quantity')),
      );
      return;
    }

    final newItem = InventoryItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: itemName,
      sku: sku,
      stock: quantity,
      price: price,
      restockThreshold: 1,
      isOnline: true,
    );

    final purchase = Purchase(
      id: orderId,
      item: newItem,
      quantity: quantity,
      createdAt: DateTime.now(),
      type: PurchaseType.newProduct,
    );

    await ref.read(purchaseNotifierProvider.notifier).add(purchase);

    _newItemNameController.clear();
    _newOrderIdController.clear();
    _newItemSkuController.clear();
    _newItemPriceController.clear();
    _newItemQuantityController.text = '1';

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('New item order created. Inventory will update on delivery.')),
    );
  }

  Widget _buildHistoryDateHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () {
            setState(() {
              _selectedHistoryDate = _selectedHistoryDate.subtract(const Duration(days: 1));
            });
          },
        ),
        Text(
          _formatDate(_selectedHistoryDate),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        IconButton(
          icon: const Icon(Icons.chevron_right),
          onPressed: () {
            setState(() {
              _selectedHistoryDate = _selectedHistoryDate.add(const Duration(days: 1));
            });
          },
        ),
      ],
    );
  }

  List<Purchase> _filterPurchases(List<Purchase> purchases) {
    if (_historySearchQuery.isNotEmpty) {
      return purchases.where((purchase) {
        final searchable = [
          purchase.id.toLowerCase(),
          purchase.item.name.toLowerCase(),
          purchase.type.name.toLowerCase(),
        ].join(' ');
        return searchable.contains(_historySearchQuery);
      }).toList();
    }

    return purchases.where((purchase) {
      final d = purchase.createdAt;
      return d.year == _selectedHistoryDate.year &&
          d.month == _selectedHistoryDate.month &&
          d.day == _selectedHistoryDate.day;
    }).toList();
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
