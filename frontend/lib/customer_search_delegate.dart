import 'package:flutter/material.dart';
import 'customer_api.dart';

class CustomerSearchDelegate extends SearchDelegate<Map<String, dynamic>?> {
  final CustomerApi customerApi;
  final String shopId;

  CustomerSearchDelegate({required this.customerApi, required this.shopId});

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildSearchResults();
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return _buildSearchResults();
  }

  Widget _buildSearchResults() {
    // If query is empty, we fetch all (API handles empty query by returning all)
    // This provides a better "picker" experience.
    
    return FutureBuilder<List<dynamic>>(
      future: customerApi.searchCustomers(query, shopId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No customers found.'));
        }

        final customers = snapshot.data!;
        return ListView.builder(
          itemCount: customers.length,
          itemBuilder: (context, index) {
            final customer = customers[index];
            return ListTile(
              leading: const CircleAvatar(child: Icon(Icons.person)),
              title: Text('${customer['firstName']} ${customer['lastName']}'),
              subtitle: Text('ID: ${customer['idNumber']} | Phone: ${customer['phone']}'),
              onTap: () {
                close(context, customer);
              },
            );
          },
        );
      },
    );
  }
}
