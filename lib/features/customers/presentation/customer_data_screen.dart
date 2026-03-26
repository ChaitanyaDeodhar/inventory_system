import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../models/user_role.dart';
import '../../auth/logic/auth_providers.dart';
import '../logic/customer_providers.dart';
import '../logic/customer_state.dart';
import '../../../models/customer.dart';

class CustomerDataScreen extends ConsumerStatefulWidget {
  const CustomerDataScreen({super.key});

  @override
  ConsumerState<CustomerDataScreen> createState() => _CustomerDataScreenState();
}

class _CustomerDataScreenState extends ConsumerState<CustomerDataScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(customerNotifierProvider.notifier).load();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authNotifierProvider);
    final role = auth.role ?? UserRole.employee;

    final state = ref.watch(customerNotifierProvider);

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Customer Data', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    labelText: 'Search by name, phone, district or address',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (value) => ref.read(customerNotifierProvider.notifier).search(value),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                icon: const Icon(Icons.person_add),
                label: const Text('Add Customer'),
                onPressed: () => _showAddCustomerDialog(context),
              ),
              if (role == UserRole.employee) ...[
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  icon: const Icon(Icons.point_of_sale),
                  label: const Text('New Sale'),
                  onPressed: () {
                    context.go('/sales/new');
                  },
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          Expanded(child: _buildCustomerList(state)),
        ],
      ),
    );
  }

  Widget _buildCustomerList(CustomerState state) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.customers.isEmpty) {
      return const Center(child: Text('No customers found.'));
    }

    return ListView.separated(
      itemCount: state.customers.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final customer = state.customers[index];
        return ExpansionTile(
          title: Text(customer.name),
          subtitle: Text(customer.phone),
          childrenPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          children: [
            Row(
              children: [
                const Text('District: ', style: TextStyle(fontWeight: FontWeight.w600)),
                Expanded(child: Text(customer.district)),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Text('Address: ', style: TextStyle(fontWeight: FontWeight.w600)),
                Expanded(child: Text(customer.address)),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Text('Total Expenditure: ', style: TextStyle(fontWeight: FontWeight.w600)),
                Expanded(child: Text(customer.totalExpenditure.toStringAsFixed(2))),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Text('First-time Customer: ', style: TextStyle(fontWeight: FontWeight.w600)),
                Expanded(child: Text(customer.isFirstTimeCustomer ? 'Yes' : 'No')),
              ],
            ),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Created: ${customer.createdAt.year}-${customer.createdAt.month.toString().padLeft(2, '0')}-${customer.createdAt.day.toString().padLeft(2, '0')}',
                style: const TextStyle(color: Colors.grey),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showAddCustomerDialog(BuildContext context) async {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final districtController = TextEditingController();
    final addressController = TextEditingController();
    final totalExpenditureController = TextEditingController(text: '0');
    bool isFirstTimeCustomer = true;
    final formKey = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Customer'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Name'),
                  validator: (value) => (value ?? '').trim().isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  controller: phoneController,
                  decoration: const InputDecoration(labelText: 'Phone'),
                  validator: (value) => (value ?? '').trim().isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  controller: districtController,
                  decoration: const InputDecoration(labelText: 'Residing District'),
                  validator: (value) => (value ?? '').trim().isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  controller: addressController,
                  decoration: const InputDecoration(labelText: 'Address'),
                  validator: (value) => (value ?? '').trim().isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  controller: totalExpenditureController,
                  decoration: const InputDecoration(labelText: 'Total Expenditure'),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: (value) {
                    final parsed = double.tryParse((value ?? '').trim());
                    if (parsed == null || parsed < 0) return 'Enter a valid amount';
                    return null;
                  },
                ),
                StatefulBuilder(
                  builder: (context, setInnerState) {
                    return SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('First-time Customer'),
                      value: isFirstTimeCustomer,
                      onChanged: (value) {
                        setInnerState(() {
                          isFirstTimeCustomer = value;
                        });
                      },
                    );
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState?.validate() != true) return;
                final customer = Customer(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  name: nameController.text.trim(),
                  phone: phoneController.text.trim(),
                  district: districtController.text.trim(),
                  address: addressController.text.trim(),
                  totalExpenditure: double.parse(totalExpenditureController.text.trim()),
                  isFirstTimeCustomer: isFirstTimeCustomer,
                  createdAt: DateTime.now(),
                );
                ref.read(customerNotifierProvider.notifier).add(customer);
                Navigator.of(context).pop();
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }
}
