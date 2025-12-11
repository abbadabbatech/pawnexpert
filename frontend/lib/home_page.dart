import 'package:flutter/material.dart';
import 'package:pawnshop_frontend/pawn_ticket_page.dart';
import 'package:pawnshop_frontend/main_layout.dart';

class HomePage extends StatelessWidget {
  final bool isAdmin;
  const HomePage({super.key, this.isAdmin = false});

  @override
  Widget build(BuildContext context) {
    return MainLayout(
      isAdmin: isAdmin,
      title: 'PawnExpert Manager',
      child: const PawnTicketPage(),
    );
  }
}
