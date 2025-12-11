import 'package:flutter/material.dart';
import 'package:pawnshop_frontend/api_config.dart';
import 'tenant_api.dart';
import 'shop_users_page.dart';

import 'package:pawnshop_frontend/main_layout.dart';

class AdminShopsPage extends StatefulWidget {
  const AdminShopsPage({super.key});

  @override
  State<AdminShopsPage> createState() => _AdminShopsPageState();
}

class _AdminShopsPageState extends State<AdminShopsPage> {
  final TenantApi _tenantApi = TenantApi(baseUrl: ApiConfig.baseUrl);
  List<dynamic> _shops = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadShops();
  }

  Future<void> _loadShops() async {
    try {
      final shops = await _tenantApi.getTenants();
      setState(() {
        _shops = shops;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MainLayout(
      title: 'Manage Shops',
      isAdmin: true,
      activePage: 'shops',
      child: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text('Error: $_error'))
              : ListView.builder(
                  itemCount: _shops.length,
                  itemBuilder: (context, index) {
                    final shop = _shops[index];
                    return ListTile(
                      title: Text(shop['name'] ?? 'Unknown Name'),
                      subtitle: Text('ID: ${shop['shopId']}'),
                      trailing: const Icon(Icons.arrow_forward_ios),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ShopUsersPage(
                              shopId: shop['shopId'],
                              shopName: shop['name'],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
    );
  }
}
