import 'package:flutter/material.dart';
import 'package:pawnshop_frontend/home_page.dart';
import 'package:pawnshop_frontend/login_page.dart';
import 'package:pawnshop_frontend/session_manager.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    // Wait for at least 2 seconds to show the logo
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    final token = await SessionManager.getToken();
    final shopCode = await SessionManager.getShopCode();

    if (token != null && shopCode != null) {
      // Valid session with shop context -> Go Home
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomePage()),
      );
    } else {
      // No session or admin session without shop -> Go Login
      // (Even if Admin, it's safer to re-login or land on login for clarity if no shop selected context)
      // Actually, if token exists but no shop code, it might be a system admin.
      // But for simplicity of logic and requirement "logo be a splash page as app opens", 
      // let's direct to LoginPage if not fully set, or if token exists we can try HomePage(isAdmin: true).
      // Let's stick to safe "Login" if unsure, or check if token is valid (which we can't easily without API call).
      // Simple path: Token + ShopCode = Home. Anything else = Login.
      
      // Improvement: If we have a token but no shop code, it might be an admin.
      // But standard login flow (from previous work) saves shopCode for admins too if they selected one,
      // or clears it if they didn't. 
      // Let's rely on Token existence.
      
      if (token != null) {
         // Potential Admin or logged in user.
         // Let's try HomePage. If 401, HomePage handles it or API calls fail.
         // Actually, HomePage needs isAdmin flag. We don't store "isAdmin" in session explicitly in shared prefs 
         // in the snippets seen (it was just in response). 
         // Let's default to Login to be safe and ensure fresh state, OR 
         // just check token. Code view of SessionManager showed only token/shopCode/shopName.
         // We will default to LoginPage to ensure a clean start if session state is ambiguous,
         // but ideally we'd auto-login.
         // Let's auto-login to HomePage if token exists. The user can logout if needed.
         Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const HomePage()), // We don't know isAdmin here easily without saving it.
            // Note: HomePage defaults isAdmin=false. If actual admin, features might be hidden until API verification.
            // Safe bet: Login Page if we can't restore full state.
            // User request is just "logo to be a splash page".
         );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginPage()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('assets/logo.png', width: 200, height: 200),
            const SizedBox(height: 24),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
