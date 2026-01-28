import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import 'package:raj_krupa/data/repositories/purchase_repository.dart';
import 'package:raj_krupa/data/models/purchase.dart';
import 'package:raj_krupa/providers/app_provider.dart';
import 'package:raj_krupa/theme/app_theme.dart';
import 'package:raj_krupa/widgets/detail_screen_wrapper.dart';

class PurchaseFormScreen extends StatefulWidget {
  final String? id;

  const PurchaseFormScreen({super.key, this.id});

  @override
  State<PurchaseFormScreen> createState() => _PurchaseFormScreenState();
}

class _PurchaseFormScreenState extends State<PurchaseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _purchaseRepo = PurchaseRepository();
  
  late TextEditingController _itemNameController;
  late TextEditingController _supplierNameController;
  late TextEditingController _quantityController;
  late TextEditingController _unitPriceController;
  late TextEditingController _notesController;
  late TextEditingController _purchaseOrderNumberController;
  late TextEditingController _unitController;
  
  DateTime? _orderDate;
  DateTime? _expectedDeliveryDate;
  String _status = 'Pending';
  String _unit = 'meters';
  
  bool _isLoading = false;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _itemNameController = TextEditingController();
    _supplierNameController = TextEditingController();
    _quantityController = TextEditingController();
    _unitPriceController = TextEditingController();
    _notesController = TextEditingController();
    _purchaseOrderNumberController = TextEditingController();
    _unitController = TextEditingController();
    
    if (widget.id != null) {
      _isEditing = true;
      _loadPurchaseData();
    } else {
      _orderDate = DateTime.now();
      _expectedDeliveryDate = DateTime.now().add(const Duration(days: 7));
      _purchaseOrderNumberController.text = 'PO${DateTime.now().millisecondsSinceEpoch}';
    }
  }

  @override
  void dispose() {
    _itemNameController.dispose();
    _supplierNameController.dispose();
    _quantityController.dispose();
    _unitPriceController.dispose();
    _notesController.dispose();
    _purchaseOrderNumberController.dispose();
    _unitController.dispose();
    super.dispose();
  }

  void _loadPurchaseData() {
    final purchase = _purchaseRepo.getPurchaseById(widget.id!);
    if (purchase != null) {
      _itemNameController.text = purchase.itemName;
      _supplierNameController.text = purchase.supplierName;
      _quantityController.text = purchase.quantity.toString();
      _unitPriceController.text = purchase.unitPrice.toString();
      _notesController.text = purchase.notes;
      _purchaseOrderNumberController.text = purchase.purchaseOrderNumber;
      _unitController.text = purchase.unit;
      _orderDate = purchase.orderDate;
      _expectedDeliveryDate = purchase.expectedDeliveryDate;
      _status = purchase.status;
      _unit = purchase.unit;
    }
  }

  Future<void> _selectDate(BuildContext context, bool isOrderDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isOrderDate ? _orderDate ?? DateTime.now() : _expectedDeliveryDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        if (isOrderDate) {
          _orderDate = picked;
        } else {
          _expectedDeliveryDate = picked;
        }
      });
    }
  }

  Future<void> _savePurchase() async {
    if (!_formKey.currentState!.validate()) return;
    if (_orderDate == null || _expectedDeliveryDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select order and delivery dates')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final quantity = double.parse(_quantityController.text);
      final unitPrice = double.parse(_unitPriceController.text);
      final totalAmount = quantity * unitPrice;
      
      final purchase = Purchase(
        id: widget.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        itemName: _itemNameController.text.trim(),
        supplierName: _supplierNameController.text.trim(),
        quantity: quantity,
        unit: _unit,
        unitPrice: unitPrice,
        totalAmount: totalAmount,
        orderDate: _orderDate!,
        expectedDeliveryDate: _expectedDeliveryDate!,
        status: _status,
        notes: _notesController.text.trim(),
        purchaseOrderNumber: _purchaseOrderNumberController.text.trim(),
        actualDeliveryDate: null,
      );

      if (_isEditing) {
        await _purchaseRepo.updatePurchase(purchase);
      } else {
        await _purchaseRepo.createPurchase(purchase);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isEditing ? 'Purchase updated successfully' : 'Purchase created successfully'),
            backgroundColor: Colors.green,
          ),
        );
        context.go('/purchase');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DetailScreenWrapper(
      title: _isEditing ? 'Edit Purchase Order' : 'New Purchase Order',
      child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Purchase Order Number
            TextFormField(
              controller: _purchaseOrderNumberController,
              decoration: InputDecoration(
                labelText: 'Purchase Order Number',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.receipt),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter purchase order number';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Item Name
            TextFormField(
              controller: _itemNameController,
              decoration: InputDecoration(
                labelText: 'Item Name',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.inventory),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter item name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Supplier Name
            TextFormField(
              controller: _supplierNameController,
              decoration: InputDecoration(
                labelText: 'Supplier Name',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.business),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter supplier name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Quantity, Unit, and Unit Price Row
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _quantityController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Quantity',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(Icons.format_list_numbered),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter quantity';
                      }
                      if (double.tryParse(value) == null || double.parse(value) <= 0) {
                        return 'Please enter a valid quantity';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _unit,
                    decoration: InputDecoration(
                      labelText: 'Unit',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(Icons.straighten),
                    ),
                    items: ['meters', 'pieces', 'spools', 'kg', 'liters']
                        .map((unit) => DropdownMenuItem(
                              value: unit,
                              child: Text(unit),
                            ))
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        _unit = value!;
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _unitPriceController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Unit Price',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.attach_money),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter unit price';
                }
                if (double.tryParse(value) == null || double.parse(value) <= 0) {
                  return 'Please enter a valid price';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Total Amount Display
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calculate, color: Colors.blue),
                  const SizedBox(width: 8),
                  Text(
                    'Total Amount: ',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    _calculateTotalAmount(),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.blue[700],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Order Date and Expected Delivery Date
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => _selectDate(context, true),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[400]!),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.calendar_today, color: Colors.grey[600]),
                              const SizedBox(width: 8),
                              Text(
                                'Order Date',
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _orderDate != null
                                ? DateFormat('MMM dd, yyyy').format(_orderDate!)
                                : 'Select Date',
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: InkWell(
                    onTap: () => _selectDate(context, false),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[400]!),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.event, color: Colors.grey[600]),
                              const SizedBox(width: 8),
                              Text(
                                'Expected Delivery',
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _expectedDeliveryDate != null
                                ? DateFormat('MMM dd, yyyy').format(_expectedDeliveryDate!)
                                : 'Select Date',
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Status Dropdown
            DropdownButtonFormField<String>(
              value: _status,
              decoration: InputDecoration(
                labelText: 'Status',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.info),
              ),
              items: ['Pending', 'Approved', 'Ordered', 'Received', 'Cancelled']
                  .map((status) => DropdownMenuItem(
                        value: status,
                        child: Text(status),
                      ))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  _status = value!;
                });
              },
            ),
            const SizedBox(height: 16),

            // Notes
            TextFormField(
              controller: _notesController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Notes (Optional)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.note),
              ),
            ),
            const SizedBox(height: 32),

            // Save Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _savePurchase,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                        _isEditing ? 'Update Purchase' : 'Create Purchase',
                        style: const TextStyle(fontSize: 16),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _calculateTotalAmount() {
    final quantity = int.tryParse(_quantityController.text) ?? 0;
    final unitPrice = double.tryParse(_unitPriceController.text) ?? 0;
    final total = quantity * unitPrice;
    return '\$${total.toStringAsFixed(2)}';
  }
}
