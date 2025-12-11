import 'package:flutter/material.dart';
import 'item_api.dart';

class ItemSearchDelegate extends SearchDelegate<Map<String, dynamic>?> {
  final ItemApi itemApi;
  final String shopId;

  ItemSearchDelegate({required this.itemApi, required this.shopId});

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [IconButton(icon: const Icon(Icons.clear), onPressed: () => query = '')];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => close(context, null));
  }

  @override
  Widget buildResults(BuildContext context) => _buildSearchResults();

  @override
  Widget buildSuggestions(BuildContext context) => _buildSearchResults();

  Widget _buildSearchResults() {
    return FutureBuilder<List<dynamic>>(
      future: itemApi.getItems(shopId, query: query),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
        
        final items = snapshot.data ?? [];
        // Filter for IN_STOCK (Backend search returns matching string, we should also filter status if backend doesn't)
        // Ideally backend handles status=in_stock, but for now let's filter purely client side for status just in case
        // actually backend search just queries by text.
        // We should filter for 'in_stock' here if the backend returns mixed status.
        // Or updated backend query to only return in_stock?
        // Let's filter here for safety.
        final filtered = items.where((item) => item['status'] == 'in_stock').toList();

        if (filtered.isEmpty) return const Center(child: Text('No matching items in stock.'));

        return ListView.builder(
          itemCount: filtered.length,
          itemBuilder: (context, index) {
            final item = filtered[index];
            return ListTile(
              leading: const Icon(Icons.inventory_2),
              title: Text(item['description'] ?? 'No Description'),
              subtitle: Text('Serial: ${item['serialNumber'] ?? 'N/A'}'),
              onTap: () => close(context, item),
            );
          },
        );
      },
    );
  }
}
