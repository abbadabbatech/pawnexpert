import 'package:flutter/material.dart';
import 'user_api.dart';
import 'create_user_dialog.dart';
import 'api_config.dart';

import 'package:pawnshop_frontend/main_layout.dart';

class ShopUsersPage extends StatefulWidget {
  final String shopId;
  final String shopName;

  const ShopUsersPage({super.key, required this.shopId, required this.shopName});

  @override
  State<ShopUsersPage> createState() => _ShopUsersPageState();
}

class _ShopUsersPageState extends State<ShopUsersPage> {
  final UserApi _userApi = UserApi(baseUrl: ApiConfig.baseUrl);
  List<dynamic> _users = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() => _isLoading = true);
    try {
      final users = await _userApi.getUsers(shopId: widget.shopId);
      setState(() {
        _users = users;
        _isLoading = false;
        _error = null;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  void _openCreateUserDialog() {
    showDialog(
      context: context,
      builder: (context) => CreateUserDialog(shopId: widget.shopId),
    ).then((result) {
      if (result == true) {
        _loadUsers(); // Refresh on success
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return MainLayout(
      title: 'Users: ${widget.shopName}',
      isAdmin: true, // Only accessible via Admin path currently
      activePage: 'shops',
      floatingActionButton: FloatingActionButton(
        onPressed: _openCreateUserDialog,
        child: const Icon(Icons.person_add),
      ),
      child: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text('Error: $_error'))
              : _users.isEmpty
                  ? const Center(child: Text('No users found.'))
                  : ListView.builder(
                      itemCount: _users.length,
                      itemBuilder: (context, index) {
                        final user = _users[index];
                        return ListTile(
                          leading: CircleAvatar(child: Text(user['username'][0].toUpperCase())),
                          title: Text(user['name'] ?? 'No Name'),
                          subtitle: Text('@${user['username']} - ${user['role']}'),
                        );
                      },
                    ),
    );
  }
}
