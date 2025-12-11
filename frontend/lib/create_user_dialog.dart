import 'package:flutter/material.dart';
import 'user_api.dart';
import 'tenant_api.dart';
import 'api_config.dart';

class CreateUserDialog extends StatefulWidget {
  final String? shopId; // Make optional

  const CreateUserDialog({super.key, this.shopId});

  @override
  State<CreateUserDialog> createState() => _CreateUserDialogState();
}

class _CreateUserDialogState extends State<CreateUserDialog> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _shopController = TextEditingController(); // For DropdownMenu

  String _role = 'employee';
  String? _selectedShopId;
  List<dynamic> _shops = [];
  bool _isLoading = false;
  

  
  final UserApi _userApi = UserApi(baseUrl: ApiConfig.baseUrl);
  final TenantApi _tenantApi = TenantApi(baseUrl: ApiConfig.baseUrl);

  @override
  void initState() {
    super.initState();
    _selectedShopId = widget.shopId;
    if (_selectedShopId == null) {
      _loadShops();
    }
  }

  Future<void> _loadShops() async {
    try {
      final shops = await _tenantApi.getTenants();
      if (mounted) {
        setState(() {
          _shops = shops;
        });
      }
    } catch (e) {
      debugPrint('Error loading shops: $e');
    }
  }

  Future<void> _submit() async {
    if (_selectedShopId == null) {
       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a shop')));
       return;
    }

    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        await _userApi.createUser({
          'username': _usernameController.text,
          'password': _passwordController.text,
          'name': _nameController.text,
          'role': _role,
        }, shopId: _selectedShopId);

        if (mounted) {
          Navigator.pop(context, true); // Return success
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ));
          setState(() => _isLoading = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Create User'),
      content: SingleChildScrollView(
        child: SizedBox(
           width: 400, // Ensure enough width for DropdownMenu
           child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.shopId == null) ...[
                   LayoutBuilder(
                     builder: (context, constraints) {
                       return DropdownMenu<String>(
                        width: constraints.maxWidth,
                        controller: _shopController,
                        enableFilter: true,
                        label: const Text('Select Shop'),
                        dropdownMenuEntries: _shops.map<DropdownMenuEntry<String>>((shop) {
                          return DropdownMenuEntry<String>(
                            value: shop['shopId'],
                            label: "${shop['name']} (${shop['shopId']})",
                          );
                        }).toList(),
                        onSelected: (String? shopId) {
                          setState(() {
                            _selectedShopId = shopId;
                          });
                        },
                      );
                     }
                   ),
                   const SizedBox(height: 10),
                ],
                TextFormField(
                  controller: _usernameController,
                  decoration: const InputDecoration(labelText: 'Username'),
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _passwordController,
                  decoration: const InputDecoration(labelText: 'Password'),
                  obscureText: true,
                  validator: (v) => v == null || v.length < 6 ? 'Min 6 chars' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Full Name'),
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: _role,
                  decoration: const InputDecoration(labelText: 'Role'),
                  items: const [
                    DropdownMenuItem(value: 'admin', child: Text('Admin')),
                    DropdownMenuItem(value: 'manager', child: Text('Manager')),
                    DropdownMenuItem(value: 'employee', child: Text('Employee')),
                  ],
                  onChanged: (v) => setState(() => _role = v!),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: _isLoading ? null : _submit,
          child: _isLoading ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2) : const Text('Create'),
        ),
      ],
    );
  }
}
