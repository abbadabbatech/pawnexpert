import 'dart:async';
import 'package:flutter/material.dart';
import 'package:pawnshop_frontend/health_api.dart';
import 'package:pawnshop_frontend/tenant_form_page.dart';
import 'package:pawnshop_frontend/login_page.dart';
import 'package:pawnshop_frontend/session_manager.dart';
import 'package:pawnshop_frontend/admin_shops_page.dart';
import 'package:pawnshop_frontend/home_page.dart';
import 'package:pawnshop_frontend/create_user_dialog.dart';
import 'package:pawnshop_frontend/nav_item.dart';
import 'package:pawnshop_frontend/responsive_layout.dart';
import 'package:pawnshop_frontend/api_config.dart';

class MainLayout extends StatefulWidget {
  final Widget child;
  final String title;
  final bool isAdmin;
  final Widget? floatingActionButton;
  final String activePage;

  const MainLayout({
    super.key,
    required this.child,
    this.title = 'PawnExpert Manager',
    this.isAdmin = false,
    this.floatingActionButton,
    this.activePage = 'home',
  });

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  String _healthStatus = 'Unknown';
  bool _isLoading = false;

  Timer? _timer;
  final HealthApi _healthApi = HealthApi(baseUrl: ApiConfig.baseUrl);
  
  String? _currentShopId;
  String? _currentShopName;
  bool _isSidebarHovering = false;
  
  // Sidebar config
  final double _collapsedWidth = 70.0;
  final double _expandedWidth = 250.0;

  @override
  void initState() {
    super.initState();
    _checkHealth();
    _loadShopContext();
    _timer = Timer.periodic(const Duration(seconds: 10), (_) {
      _checkHealth(isBackground: true);
    });
  }

  Future<void> _loadShopContext() async {
    final shopCode = await SessionManager.getShopCode();
    final shopName = await SessionManager.getShopName();
    if (mounted) {
      setState(() {
        _currentShopId = shopCode;
        _currentShopName = shopName;
      });
    }
  }

  Future<void> _checkHealth({bool isBackground = false}) async {
    // Simplified health check for brevity in this file rewrite
    try {
      final result = await _healthApi.checkHealth();
      if (mounted) setState(() => _healthStatus = 'Online (${result['status']})');
    } catch (e) {
      if (mounted) setState(() => _healthStatus = 'Offline');
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  List<NavItem> _buildNavItems(BuildContext context) {
    return [
      NavItem(
        title: 'New Pawn Ticket',
        icon: Icons.receipt,
        isSelected: widget.activePage == 'home',
        onTap: () {
          if (widget.activePage != 'home') {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => HomePage(isAdmin: widget.isAdmin)),
            );
          }
        },
      ),
      if (widget.isAdmin)
        NavItem(
          title: 'Manage Shops',
          icon: Icons.settings_applications,
          isSelected: widget.activePage == 'shops',
          onTap: () {
             if (widget.activePage != 'shops') {
               Navigator.push(
                 context,
                 MaterialPageRoute(builder: (context) => const AdminShopsPage()),
               );
             }
          },
        ),
      if (widget.isAdmin)
        NavItem(
          title: 'Create New Shop',
          icon: Icons.add_business,
          isSelected: false, // Action, not a page
          onTap: () {
            showDialog(
              context: context,
              builder: (context) => const TenantFormDialog(),
            );
          },
        ),
      if (widget.isAdmin || _currentShopId != null)
        NavItem(
          title: 'Create New User',
          icon: Icons.person_add,
          isSelected: false, // Action
          onTap: () {
            showDialog(
              context: context,
              builder: (context) => CreateUserDialog(
                shopId: widget.isAdmin ? null : _currentShopId
              ),
            );
          },
        ),
      // Divider logic handled separately in render?
      // Logout
       NavItem(
        title: 'Logout',
        icon: Icons.logout,
        isSelected: false,
        onTap: () async {
           await SessionManager.clearSession();
           if (context.mounted) {
             Navigator.pushReplacement(
               context,
               MaterialPageRoute(builder: (context) => const LoginPage()),
             );
           }
        },
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final navItems = _buildNavItems(context);
    final theme = Theme.of(context);
    final darkColor = theme.primaryColor; 

    return LayoutBuilder(
      builder: (context, constraints) {
        bool isDesktop = constraints.maxWidth >= 800;

        // Common AppBar Content
        final appBarActions = [
           IconButton(
            tooltip: 'Backend Status: $_healthStatus',
            onPressed: () => _checkHealth(),
            icon: Icon(
              Icons.circle,
              color: _healthStatus.contains('Online') ? Colors.green : Colors.red,
              size: 12,
            ),
          ),
          const SizedBox(width: 16),
        ];

        if (isDesktop) {
          // --- DESKTOP LAYOUT (Side Menu) ---
          return Scaffold(
            // No AppBar here, we might want a top bar or specific header logic
            // User: "header should always be a darker shade on the entire app"
            // Let's make the Side Menu full height, and body has an AppBar?
            // Or Side Menu + Column(Header, Body)?
            // Creating a standardized look:
            body: Row(
              children: [
                // Collapsible Side Menu
                MouseRegion(
                  onEnter: (_) => setState(() => _isSidebarHovering = true),
                  onExit: (_) => setState(() => _isSidebarHovering = false),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: _isSidebarHovering ? _expandedWidth : _collapsedWidth,
                    color: darkColor, // Match Drawer/Header color
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                         SizedBox(
                           height: kToolbarHeight, 
                           child: Center(
                             child: _isSidebarHovering 
                               ? const Text('MENU', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.2))
                               : const Icon(Icons.menu, color: Colors.white),
                           ),
                         ),
                         const Divider(color: Colors.white24),
                         Expanded(
                           child: ListView.builder(
                             itemCount: navItems.length,
                             itemBuilder: (context, index) {
                               final item = navItems[index];
                               return Material(
                                 color: Colors.transparent,
                                 child: InkWell(
                                   onTap: item.onTap,
                                   hoverColor: Colors.white10,
                                   child: Container(
                                     height: 50,
                                     padding: const EdgeInsets.symmetric(horizontal: 0),
                                     color: item.isSelected ? Colors.white24 : Colors.transparent,
                                     child: Row(
                                       children: [
                                         SizedBox(width: _collapsedWidth, child: Icon(item.icon, color: Colors.white)),
                                         if (_isSidebarHovering)
                                           Expanded(
                                             child: Text(
                                               item.title, 
                                               style: const TextStyle(color: Colors.white),
                                               overflow: TextOverflow.fade,
                                               softWrap: false,
                                             ),
                                           ),
                                       ],
                                     ),
                                   ),
                                 ),
                               );
                             },
                           ),
                         ),
                      ],
                    ),
                  ),
                ),
                // Main Content
                Expanded(
                  child: Scaffold(
                    appBar: AppBar(
                      title: Row(
                        children: [
                          Image.asset('assets/logo.png', height: 40),
                          if (_currentShopName != null) ...[
                            const SizedBox(width: 12),
                            Text(_currentShopName!, style: const TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ],
                      ),
                      backgroundColor: Colors.white,
                      foregroundColor: darkColor,
                      leading: null, // No hamburger since we have side menu
                      automaticallyImplyLeading: false, 
                      actions: appBarActions,
                    ),
                    body: ResponsiveLayout(child: widget.child), // Constrain content width
                    floatingActionButton: widget.floatingActionButton,
                  ),
                ),
              ],
            ),
          );
        } else {
          // --- MOBILE LAYOUT (Bottom Nav) ---
            return Scaffold(
             appBar: AppBar(
              title: Row(
                children: [
                  Image.asset('assets/logo.png', height: 40),
                  if (_currentShopName != null) ...[
                    const SizedBox(width: 12),
                    Text(_currentShopName!, style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ],
              ),
              backgroundColor: Colors.white,
              foregroundColor: darkColor,
              actions: [
                // Move Logout to AppBar for mobile
                IconButton(
                  icon: const Icon(Icons.logout),
                  onPressed: () async {
                     await SessionManager.clearSession();
                     if (context.mounted) {
                       Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginPage()));
                     }
                  },
                ),
                ...appBarActions
              ],
            ),
            body: widget.child, // Mobile is full width usually, or arguably ResponsiveLayout is fine too (it allows full width on small screens)
            floatingActionButton: widget.floatingActionButton,
            bottomNavigationBar: BottomNavigationBar(
              type: BottomNavigationBarType.fixed,
              backgroundColor: Colors.white,
              selectedItemColor: darkColor,
              unselectedItemColor: Colors.grey,
              currentIndex: widget.activePage == 'shops' ? 1 : 0, // Fallback logic
              items: const [
                 BottomNavigationBarItem(icon: Icon(Icons.receipt), label: 'Ticket'),
                 BottomNavigationBarItem(icon: Icon(Icons.settings_applications), label: 'Shops'),
                 BottomNavigationBarItem(icon: Icon(Icons.person_add), label: 'User'),
                 BottomNavigationBarItem(icon: Icon(Icons.add_business), label: 'Shop'),
              ],
              onTap: (index) {
                 // Hardcoded mapping for Mobile Nav simplicity
                 if (index == 0) {
                   if (widget.activePage != 'home') Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => HomePage(isAdmin: widget.isAdmin)));
                 } else if (index == 1) {
                   if (widget.isAdmin && widget.activePage != 'shops') Navigator.push(context, MaterialPageRoute(builder: (context) => const AdminShopsPage()));
                 } else if (index == 2) {
                    showDialog(context: context, builder: (context) => CreateUserDialog(shopId: widget.isAdmin ? null : _currentShopId));
                 } else if (index == 3) {
                    if (widget.isAdmin) showDialog(context: context, builder: (context) => const TenantFormDialog());
                 }
              },
            ),
          );
        }
      },
    );
  }
}
