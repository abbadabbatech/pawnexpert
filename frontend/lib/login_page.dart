import 'package:flutter/material.dart';
import 'home_page.dart';
import 'session_manager.dart';
import 'auth_api.dart';
import 'api_config.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _shopCodeController = TextEditingController();
  
  bool _isLoading = false;



  final AuthApi _authApi = AuthApi(baseUrl: ApiConfig.baseUrl);

  Future<void> _login() async {
    setState(() => _isLoading = true);
    final username = _usernameController.text;
    final password = _passwordController.text;
    final shopCode = _shopCodeController.text;

    try {
      final response = await _authApi.login(username, password, shopCode: shopCode);
      bool isAdmin = response['isAdmin'] == true;

      // Save session if shopCode is present in response or input
      // System Admins (isAdmin=true) might not have shopCode unless masquerading
      // For System Admin login (no shopCode), we clear session so they see ALL data (or default view)
      String? sessionShopCode = response['shopCode'] ?? (shopCode.isNotEmpty ? shopCode : null);
      String? sessionShopName = response['shopName'];
      
      if (response['access_token'] != null) {
        await SessionManager.saveToken(response['access_token']);
      }

      if (sessionShopCode != null) {
         await SessionManager.saveShopCode(sessionShopCode);
         if (sessionShopName != null) {
           await SessionManager.saveShopName(sessionShopName);
         }
      } else {
         // Keep token but clear shop if not provided (e.g. system admin)
         if (sessionShopCode == null && !isAdmin) {
             await SessionManager.clearSession();
         }
      }

      if (mounted) {
         setState(() => _isLoading = false);
         Navigator.pushReplacement(
           context,
           MaterialPageRoute(builder: (context) => HomePage(isAdmin: isAdmin)),
         );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Login failed. Check credentials. $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Container(
          width: 400,
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [BoxShadow(blurRadius: 10, color: Colors.black12)],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset('assets/logo.png', height: 120),
              // Text('PawnExpert Manager', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 32),
              TextFormField(
                controller: _usernameController,
                decoration: const InputDecoration(labelText: 'Username', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _passwordController,
                decoration: const InputDecoration(labelText: 'Password', border: OutlineInputBorder()),
                obscureText: true,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _shopCodeController,
                decoration: const InputDecoration(labelText: 'Shop Code (Optional for Admin)', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _login,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    backgroundColor: const Color(0xFF4A90E2),
                    foregroundColor: Colors.white,
                  ),
                  child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text('Login'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
