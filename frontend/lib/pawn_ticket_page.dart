import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:intl/intl.dart';

import 'api_config.dart';
import 'customer_api.dart';
import 'item_api.dart';
import 'transaction_api.dart';
import 'customer_search_delegate.dart';
import 'create_customer_dialog.dart';
import 'item_search_delegate.dart';
import 'session_manager.dart';
import 'camera_capture_dialog.dart';

class PawnTicketPage extends StatefulWidget {
  const PawnTicketPage({super.key});

  @override
  State<PawnTicketPage> createState() => _PawnTicketPageState();
}

class _PawnTicketPageState extends State<PawnTicketPage> {
  int _currentStep = 0;
  bool _isLoading = false;
  String? _shopId;

  // APIs
  late final CustomerApi _customerApi;
  late final ItemApi _itemApi;
  late final TransactionApi _transactionApi;

  // Data
  Map<String, dynamic>? _selectedCustomer;
  Map<String, dynamic>? _selectedItem; // For Sales
  String _transactionType = 'pawn'; // 'pawn' or 'buy'
  
  // Item Controllers
  final _itemDescriptionController = TextEditingController();
  final _itemMakeController = TextEditingController();
  final _itemModelController = TextEditingController();
  final _itemSerialController = TextEditingController();
  
  // Financial Controllers
  final _principalController = TextEditingController();
  
  // Constants (Mock config for MVP)
  static const double _interestRate = 20.0; // 20%
  static const double _storageFee = 5.0;     // $5 flat
  static const int _termDays = 30;

  final ImagePicker _picker = ImagePicker();
  List<XFile> _images = [];

  @override
  void initState() {
    super.initState();
    _customerApi = CustomerApi(baseUrl: ApiConfig.baseUrl);
    _itemApi = ItemApi(baseUrl: ApiConfig.baseUrl);
    _transactionApi = TransactionApi(baseUrl: ApiConfig.baseUrl);
    _loadShopId();
  }

  Future<void> _loadShopId() async {
    final shopId = await SessionManager.getShopCode();
    setState(() {
      _shopId = shopId;
    });
  }

  // --- Image Handling ---
  Future<void> _pickImage(ImageSource source) async {
    if (kIsWeb && source == ImageSource.camera) {
       final XFile? image = await showDialog<XFile>(
         context: context,
         builder: (context) => const CameraCaptureDialog(),
       );
       if (image != null) setState(() => _images.add(image));
       return;
    }
    try {
      final XFile? image = await _picker.pickImage(source: source);
      if (image != null) setState(() => _images.add(image));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  void _removeImage(int index) => setState(() => _images.removeAt(index));

  // --- Search Logic ---
  Future<void> _searchCustomer() async {
    if (_shopId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error: No Shop ID found in session.')));
      return;
    }
    final customer = await showSearch(
      context: context,
      delegate: CustomerSearchDelegate(customerApi: _customerApi, shopId: _shopId!),
    );
    if (customer != null) {
      setState(() {
        _selectedCustomer = customer;
      });
    }
  }

  Future<void> _searchItem() async {
    if (_shopId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error: No Shop ID found in session.')));
      return;
    }
    final item = await showSearch(
      context: context,
      delegate: ItemSearchDelegate(itemApi: _itemApi, shopId: _shopId!),
    );
    if (item != null) {
      setState(() {
        _selectedItem = item;
      });
    }
  }

  // --- Submission Logic ---
  Future<void> _submitTransaction() async {
    if (_shopId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No Shop Context')));
      return;
    }
    setState(() => _isLoading = true);

    try {
      String itemId;
      
      if (_transactionType == 'sell') {
         if (_selectedItem == null) throw Exception('No item selected for sale');
         itemId = _selectedItem!['id'];
         // Update Item status to SOLD? Transaction service might handle this logic if sophisticated,
         // but for now let's assume Backend handles status change based on Transaction Type?
         // Actually backend logic is minimal. We should probably update item status manually or enhance backend service.
         // For MVP, just linking the item.
      } else {
        // 1. Create Item
        final itemData = {
          'shopId': _shopId,
          'description': _itemDescriptionController.text,
          'make': _itemMakeController.text,
          'model': _itemModelController.text,
          'serialNumber': _itemSerialController.text,
          'condition': 'Used', // TODO: Add dropdown
          'status': _transactionType == 'pawn' ? 'pledged' : 'in_stock',
          'images': [], // TODO: Upload images and get URLs
        };
        
        final createdItem = await _itemApi.createItem(itemData);
        itemId = createdItem['id'];
      }


      final principal = double.tryParse(_principalController.text) ?? 0.0;
      final interest = _transactionType == 'pawn' ? _interestRate : 0.0;
      final fee = _transactionType == 'pawn' ? _storageFee : 0.0;
      final total = _transactionType == 'pawn' 
          ? principal + (principal * (interest / 100)) + fee 
          : principal; // For BUY, total is just price paid (out), but logically cost. 
                       // Wait, backend totalAmount usually means "Amount Due from Customer".
                       // For BUY, Amount Due is 0. 
                       // Let's stick to simple Loan math for MVP.

      final dueDate = DateTime.now().add(const Duration(days: _termDays));
      
      final transactionData = {
        'shopId': _shopId,
        'type': _transactionType,
        'status': _transactionType == 'pawn' ? 'open' : 'closed',
        'customerId': _selectedCustomer!['id'],
        'itemIds': [itemId],
        'principalAmount': principal,
        'interestRate': interest,
        'storageFee': fee,
        'totalAmount': total, // Initial projection
        'dueDate': _transactionType == 'pawn' ? dueDate.toIso8601String() : null,
      };

      await _transactionApi.createTransaction(transactionData);

      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Success'),
            content: const Text('Transaction created successfully!'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context); // Close dialog
                  // Reset form? Or Navigate to details?
                  // Simple reset for now:
                  setState(() {
                    _currentStep = 0;
                    _selectedCustomer = null;
                    _itemDescriptionController.clear();
                    _principalController.clear();
                    _images.clear();
                  });
                },
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // --- UI Steps ---
  List<Step> _getSteps() {
    return [
      Step(
        title: const Text('Customer'),
        content: Column(
          children: [
            if (_selectedCustomer == null) ...[
              const Text('Select a customer to begin a transaction.'),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _searchCustomer,
                icon: const Icon(Icons.search),
                label: const Text('Search Customer'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () async {
                  final newCustomer = await showDialog<Map<String, dynamic>>(
                    context: context,
                    builder: (context) => const CreateCustomerDialog(),
                  );
                  if (newCustomer != null) {
                    setState(() => _selectedCustomer = newCustomer);
                  }
                },
                icon: const Icon(Icons.person_add),
                label: const Text('Create New Customer'),
              ),
            ] else ...[
              ListTile(
                leading: const CircleAvatar(child: Icon(Icons.check)),
                title: Text('${_selectedCustomer!['firstName']} ${_selectedCustomer!['lastName']}'),
                subtitle: Text('ID: ${_selectedCustomer!['idNumber']}'),
                trailing: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => setState(() => _selectedCustomer = null),
                ),
              ),
            ],
          ],
        ),
        isActive: _currentStep >= 0,
        state: _selectedCustomer != null ? StepState.complete : StepState.editing,
      ),
      Step(
        title: const Text('Transaction Type'),
        content: Row(
          children: [
            const Text('Type: '),
            const SizedBox(width: 16),
            ChoiceChip(
              label: const Text('Pawn Loan'),
              selected: _transactionType == 'pawn',
              onSelected: (selected) => setState(() => _transactionType = 'pawn'),
            ),
            const SizedBox(width: 8),
            ChoiceChip(
              label: const Text('Purchase (Buy)'),
              selected: _transactionType == 'buy',
              onSelected: (selected) => setState(() => _transactionType = 'buy'),
            ),
            const SizedBox(width: 8),
            ChoiceChip(
              label: const Text('Retail Sale (Sell)'),
              selected: _transactionType == 'sell',
              onSelected: (selected) => setState(() => _transactionType = 'sell'),
            ),
          ],
        ),
        isActive: _currentStep >= 1,
      ),
      Step(
        title: const Text('Item Details'),
        content: _transactionType == 'sell' 
          ? Column(
              children: [
                 if (_selectedItem == null) ...[
                   const Text('Select an item from inventory to sell.'),
                   const SizedBox(height: 16),
                   ElevatedButton.icon(
                     onPressed: _searchItem,
                     icon: const Icon(Icons.inventory_2),
                     label: const Text('Search Inventory'),
                   ),
                 ] else ...[
                   ListTile(
                     leading: const Icon(Icons.check_circle, color: Colors.green),
                     title: Text(_selectedItem!['description'] ?? 'Item'),
                     subtitle: Text('Serial: ${_selectedItem!['serialNumber']}'),
                     trailing: IconButton(
                       icon: const Icon(Icons.edit),
                       onPressed: _searchItem, // Re-select
                     ),
                   )
                 ]
              ],
            )
          : Column(
          children: [
            Row(
              children: [
                Expanded(child: TextFormField(controller: _itemMakeController, decoration: const InputDecoration(labelText: 'Make'))),
                const SizedBox(width: 16),
                Expanded(child: TextFormField(controller: _itemModelController, decoration: const InputDecoration(labelText: 'Model'))),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _itemDescriptionController,
              decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder()),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            TextFormField(controller: _itemSerialController, decoration: const InputDecoration(labelText: 'Serial Number')),
            const SizedBox(height: 16),
            Row(
              children: [
                ElevatedButton.icon(onPressed: () => _pickImage(ImageSource.camera), icon: const Icon(Icons.camera_alt), label: const Text('Photo')),
                const SizedBox(width: 8),
                if (_images.isNotEmpty) Text('${_images.length} images selected'),
              ],
            ),
          ],
        ),
        isActive: _currentStep >= 2,
      ),
      Step(
        title: const Text('Financials'),
        content: Column(
          children: [
             TextFormField(
               controller: _principalController,
               keyboardType: const TextInputType.numberWithOptions(decimal: true),
               decoration: InputDecoration(
                 labelText: _transactionType == 'pawn' ? 'Loan Amount' : 'Purchase Price',
                 prefixText: '\$ ',
                 border: const OutlineInputBorder(),
               ),
               onChanged: (_) => setState(() {}), // Trigger rebuild for calcs
             ),
             const SizedBox(height: 20),
             if (_transactionType == 'pawn') ...[
               _buildcalcRow('Principal', '\$${_principalController.text}'),
               _buildcalcRow('Interest ($_interestRate%)', '\$${(double.tryParse(_principalController.text) ?? 0) * (_interestRate/100)}'),
               _buildcalcRow('Storage Fee', '\$${_storageFee.toStringAsFixed(2)}'),
               const Divider(),
               _buildcalcRow('Total Due (${DateFormat('MM/dd').format(DateTime.now().add(const Duration(days: _termDays)))})', 
                 '\$${((double.tryParse(_principalController.text) ?? 0) * (1 + _interestRate/100) + _storageFee).toStringAsFixed(2)}',
                 isBold: true
               ),
             ]
          ],
        ),
        isActive: _currentStep >= 3,
      ),
    ];
  }

  Widget _buildcalcRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: isBold ? const TextStyle(fontWeight: FontWeight.bold) : null),
          Text(value, style: isBold ? const TextStyle(fontWeight: FontWeight.bold) : null),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());

    return Stepper(
      type: StepperType.vertical,
      currentStep: _currentStep,
      onStepTapped: (index) => setState(() => _currentStep = index),
      onStepContinue: () {
        if (_currentStep < _getSteps().length - 1) {
          // Validation logic could go here
          if (_currentStep == 0 && _selectedCustomer == null) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a customer')));
            return;
          }
          setState(() => _currentStep += 1);
        } else {
          _submitTransaction();
        }
      },
      onStepCancel: () {
        if (_currentStep > 0) {
          setState(() => _currentStep -= 1);
        }
      },
      controlsBuilder: (context, details) {
        return Padding(
          padding: const EdgeInsets.only(top: 20.0),
          child: Row(
            children: [
              ElevatedButton(
                onPressed: details.onStepContinue,
                child: Text(_currentStep == _getSteps().length - 1 ? 'SUBMIT TICKET' : 'CONTINUE'),
              ),
              const SizedBox(width: 12),
              if (_currentStep > 0)
                TextButton(
                  onPressed: details.onStepCancel,
                  child: const Text('BACK'),
                ),
            ],
          ),
        );
      },
      steps: _getSteps(),
    );
  }
}

