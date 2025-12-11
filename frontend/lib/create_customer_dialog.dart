import 'dart:io';
import 'package:flutter/foundation.dart'; // kIsWeb
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'customer_api.dart';
import 'api_config.dart';
import 'session_manager.dart';
import 'aamva_parser.dart';
import 'camera_capture_dialog.dart';
import 'scanner_dialog.dart';

class CreateCustomerDialog extends StatefulWidget {
  const CreateCustomerDialog({super.key});

  @override
  State<CreateCustomerDialog> createState() => _CreateCustomerDialogState();
}

class _CreateCustomerDialogState extends State<CreateCustomerDialog> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _idNumberController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _zipController = TextEditingController();
  final _dobController = TextEditingController();
  
  // Basic physical desc fields
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();

  bool _isLoading = false;
  late CustomerApi _customerApi;
  
  // Images
  final ImagePicker _picker = ImagePicker();
  List<XFile> _images = [];

  @override
  void initState() {
    super.initState();
    _customerApi = CustomerApi(baseUrl: ApiConfig.baseUrl);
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
      debugPrint('Error picking image: $e');
    }
  }
  
  void _removeImage(int index) => setState(() => _images.removeAt(index));

  // --- Scanning Logic ---


  Future<void> _scanId() async {
    final result = await showDialog<String>(
      context: context,
      builder: (context) => const ScannerDialog(),
    );

    if (result != null) {
      _parseAndPopulate(result);
    }
  }

  void _parseAndPopulate(String data) {
    try {
      final fields = AamvaParser.parse(data);
      
      // DEBUG: Verify if we actually found anything
      bool foundAny = fields.values.any((v) => v.isNotEmpty);
      
      if (!foundAny) {
         // Show Raw Data for Debugging
         showDialog(
           context: context, 
           builder: (context) => AlertDialog(
             title: const Text('Scan Failed to Parse'),
             content: SingleChildScrollView(child: Text('Raw Data:\n$data')),
             actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
           )
         );
         return;
      }

      setState(() {
         if (fields['firstName'] != null) _firstNameController.text = fields['firstName']!;
         if (fields['lastName'] != null) _lastNameController.text = fields['lastName']!;
         if (fields['address'] != null) _addressController.text = fields['address']!;
         if (fields['city'] != null) _cityController.text = fields['city']!;
         if (fields['state'] != null) _stateController.text = fields['state']!;
         if (fields['zip'] != null) _zipController.text = fields['zip']!;
         if (fields['idNumber'] != null) _idNumberController.text = fields['idNumber']!;
         if (fields['dob'] != null) _dobController.text = fields['dob']!;
         if (fields['height'] != null) _heightController.text = fields['height']!;
         if (fields['weight'] != null) _weightController.text = fields['weight']!;
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('ID Scanned: ${fields['firstName']} ${fields['lastName']}')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error parsing ID: $e')));
    }
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        final shopId = await SessionManager.getShopCode();
        if (shopId == null) throw Exception('No shop context');

        // TODO: Upload images properly. For MVP, we send local paths or base64? 
        // Backend expects string array. 
        // We'll just map XFiles to their paths for now, or skip actual upload logic until storage is ready.
        final imagePaths = _images.map((f) => f.path).toList();

        final data = {
          'shopId': shopId,
          'firstName': _firstNameController.text,
          'lastName': _lastNameController.text,
          'phone': _phoneController.text,
          'idNumber': _idNumberController.text,
          'idType': 'Driver License', 
          'idIssuer': 'State', 
          'dateOfBirth': _dobController.text.isNotEmpty ? _dobController.text : '2000-01-01',
          'address': _addressController.text,
          'city': _cityController.text,
          'state': _stateController.text,
          'zip': _zipController.text,
          'height': _heightController.text,
          'weight': _weightController.text,
          'images': imagePaths,
        };

        final newCustomer = await _customerApi.createCustomer(data);
        if (mounted) {
          Navigator.pop(context, newCustomer);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New Customer'),
      content: SingleChildScrollView(
        child: SizedBox(
          width: 600,
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Scan Button
                Center(
                  child: ElevatedButton.icon(
                    onPressed: _scanId,
                    icon: const Icon(Icons.qr_code_scanner),
                    label: const Text('Scan ID (Back)'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent, 
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12)
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: TextFormField(controller: _firstNameController, decoration: const InputDecoration(labelText: 'First Name'), validator: (v) => v!.isEmpty ? 'Req' : null)),
                    const SizedBox(width: 8),
                    Expanded(child: TextFormField(controller: _lastNameController, decoration: const InputDecoration(labelText: 'Last Name'), validator: (v) => v!.isEmpty ? 'Req' : null)),
                  ],
                ),
                TextFormField(controller: _phoneController, decoration: const InputDecoration(labelText: 'Phone'), validator: (v) => v!.isEmpty ? 'Req' : null),
                TextFormField(controller: _idNumberController, decoration: const InputDecoration(labelText: 'ID Number'), validator: (v) => v!.isEmpty ? 'Req' : null),
                TextFormField(controller: _dobController, decoration: const InputDecoration(labelText: 'DOB (YYYY-MM-DD)'), validator: (v) => v!.isEmpty ? 'Req' : null),
                const Divider(),
                TextFormField(controller: _addressController, decoration: const InputDecoration(labelText: 'Address')),
                Row(
                  children: [
                    Expanded(child: TextFormField(controller: _cityController, decoration: const InputDecoration(labelText: 'City'))),
                    const SizedBox(width: 8),
                    Expanded(child: TextFormField(controller: _stateController, decoration: const InputDecoration(labelText: 'State'))),
                    const SizedBox(width: 8),
                    Expanded(child: TextFormField(controller: _zipController, decoration: const InputDecoration(labelText: 'Zip'))),
                  ],
                ),
                const Divider(),
                Row(
                  children: [
                    Expanded(child: TextFormField(controller: _heightController, decoration: const InputDecoration(labelText: 'Height'))),
                    const SizedBox(width: 8),
                    Expanded(child: TextFormField(controller: _weightController, decoration: const InputDecoration(labelText: 'Weight'))),
                  ],
                ),
                const SizedBox(height: 16),
                // Images
                const Text('Customer Images (Headshot, ID Front/Back)', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => _pickImage(ImageSource.camera), 
                      icon: const Icon(Icons.camera_alt), 
                      label: const Text('Take Photo')
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: () => _pickImage(ImageSource.gallery), 
                      icon: const Icon(Icons.photo_library), 
                      label: const Text('Gallery')
                    ),
                  ],
                ),
                if (_images.isNotEmpty) ...[
                   const SizedBox(height: 8),
                   SizedBox(
                     height: 100,
                     child: ListView.builder(
                       scrollDirection: Axis.horizontal,
                       itemCount: _images.length,
                       itemBuilder: (context, index) {
                         return Stack(
                           children: [
                             Padding(
                               padding: const EdgeInsets.only(right: 8.0),
                               child: kIsWeb 
                                   ? Image.network(_images[index].path, width: 100, height: 100, fit: BoxFit.cover) 
                                   : Image.file(File(_images[index].path), width: 100, height: 100, fit: BoxFit.cover),
                             ),
                             Positioned(
                               right: 0, 
                               top: 0,
                               child: GestureDetector(
                                 onTap: () => _removeImage(index),
                                 child: const CircleAvatar(radius: 12, backgroundColor: Colors.red, child: Icon(Icons.close, size: 16)),
                               ),
                             )
                           ],
                         );
                       },
                     ),
                   ),
                ]
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: _isLoading ? null : _submit,
          child: _isLoading ? const CircularProgressIndicator() : const Text('Create'),
        ),
      ],
    );
  }
}
