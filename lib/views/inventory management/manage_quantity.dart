import 'package:digitalcashbook/providers/manage_quantity_alert_dialog_provider.dart';
import 'package:digitalcashbook/providers/manage_quantity_provider.dart';
import 'package:digitalcashbook/views/widgets/custom_action_button.dart';
import 'package:digitalcashbook/views/widgets/custom_alert_dailog.dart';
import 'package:digitalcashbook/views/widgets/custom_manage_quantity_cart.dart';
import 'package:digitalcashbook/views/widgets/custom_search_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class ManageQuantityScreen extends StatefulWidget {
  const ManageQuantityScreen({super.key});

  @override
  State<ManageQuantityScreen> createState() => _ManageQuantityScreenState();
}

class _ManageQuantityScreenState extends State<ManageQuantityScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      // Load more when user is 200 pixels from bottom
      final quantityProvider =
          Provider.of<ManageQuantityProvider>(context, listen: false);
      debugPrint('=== Scroll Detection ===');
      debugPrint('Current scroll: ${_scrollController.position.pixels}');
      debugPrint('Max scroll: ${_scrollController.position.maxScrollExtent}');
      debugPrint('Can load more: ${quantityProvider.canLoadMore}');
      debugPrint('Is loading more: ${quantityProvider.isLoadingMore}');

      if (quantityProvider.canLoadMore && !quantityProvider.isLoadingMore) {
        debugPrint('Triggering loadMoreItems...');
        quantityProvider.loadMoreItems();
      }
    }
  }

  Future<void> _onRefresh() async {
    final quantityProvider =
        Provider.of<ManageQuantityProvider>(context, listen: false);
    await quantityProvider.refreshItems();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ManageQuantityProvider()..fetchItems(),
        ),
        ChangeNotifierProvider(
          create: (_) => ManageQuantityAlertProvider(),
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'Manage Items',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
            ),
          ),
          centerTitle: true,
          elevation: 0,
          backgroundColor: theme.primaryColor,
          foregroundColor: Colors.white,
        ),
        body: Consumer2<ManageQuantityProvider, ManageQuantityAlertProvider>(
          builder: (context, quantityProvider, alertProvider, child) {
            // Handle error messages
            if (quantityProvider.error != null) {
              debugPrint(
                  'ManageQuantityScreen: Error in quantityProvider: ${quantityProvider.error}');
              WidgetsBinding.instance.addPostFrameCallback((_) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(quantityProvider.error!),
                    backgroundColor: Colors.red,
                  ),
                );
                quantityProvider.clearError();
              });
            }

            if (alertProvider.error != null) {
              debugPrint(
                  'ManageQuantityScreen: Showing error from alertProvider: ${alertProvider.error}');
              WidgetsBinding.instance.addPostFrameCallback((_) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(alertProvider.error!),
                    backgroundColor: Colors.red,
                  ),
                );
                alertProvider.clearError();
              });
            }

            // Handle success message
            if (alertProvider.isUpdateSuccessful) {
              debugPrint('ManageQuantityScreen: Showing success message');
              WidgetsBinding.instance.addPostFrameCallback((_) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Update successful'),
                    backgroundColor: Colors.green,
                  ),
                );
                alertProvider.clearError(); // Clear success state
              });
            }

            // Show loading indicator for initial load
            if (quantityProvider.isLoading && quantityProvider.items.isEmpty) {
              debugPrint('ManageQuantityScreen: Showing loading indicator');
              return const Center(child: CircularProgressIndicator());
            }

            debugPrint(
                'ManageQuantityScreen: Rendering ${quantityProvider.items.length} items');

            return Column(
              children: [
                // Search Field
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: CustomSearchField(
                    controller: _searchController,
                    onChanged: (query) {
                      debugPrint('Search query: $query');
                      quantityProvider.filterItems(query);
                    },
                    hintText: 'Search Items by name',
                  ),
                ),

                // Items count and pagination info
                if (quantityProvider.items.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Showing ${quantityProvider.items.length} of ${quantityProvider.totalItems} items',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          'Page ${quantityProvider.currentPage} of ${quantityProvider.totalPages}',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 8),

                // Items List with Load More Button
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _onRefresh,
                    child: Column(
                      children: [
                        // Main ListView
                        Expanded(
                          child: ListView.builder(
                            controller: _scrollController,
                            itemCount: quantityProvider.items.length,
                            itemBuilder: (context, index) {
                              final item = quantityProvider.items[index];
                              debugPrint(
                                  'Rendering item: ${item.productName}, quantity: ${item.quantity}');

                              return CustomManageQuantityCart(
                                title: item.productName,
                                quantity: 'Quantity: ${item.quantity}',
                                customButton: CustomActionButton(
                                  color: Colors.blue,
                                  icon: Icons.edit,
                                  onPressed: () {
                                    debugPrint(
                                        'Opening EditQuantityDialog for item: ${item.id}');
                                    showDialog(
                                      context: context,
                                      builder: (context) => EditQuantityDialog(
                                        title: item.productName,
                                        currentQuantity: item.quantity,
                                        maxStock: item.maxStock,
                                        onQuantityUpdated:
                                            (operation, amount) async {
                                          debugPrint(
                                              'EditQuantityDialog: Updating item ${item.id}, operation: $operation, amount: $amount');
                                          if (amount > 0) {
                                            await alertProvider.updateQuantity(
                                              itemId: item.id,
                                              operation: operation,
                                              amount: amount,
                                            );
                                            final updatedItem =
                                                alertProvider.updatedItem;
                                            if (updatedItem != null) {
                                              debugPrint(
                                                  'Updating ManageQuantityProvider with new item data: ${updatedItem.toJson()}');
                                              quantityProvider
                                                  .updateItemQuantity(
                                                      item.id, updatedItem);
                                            } else {
                                              debugPrint(
                                                  'No updated item received from alertProvider');
                                            }
                                          } else {
                                            debugPrint(
                                                'Invalid amount ($amount) provided, skipping update');
                                          }
                                        },
                                      ),
                                    );
                                  },
                                ),
                              );
                            },
                          ),
                        ),

                        // Load More Button or Loading Indicator
                        if (quantityProvider.canLoadMore ||
                            quantityProvider.isLoadingMore)
                          Container(
                            width: 250.w,
                            padding: const EdgeInsets.all(16.0),
                            child: quantityProvider.isLoadingMore
                                ? const Center(
                                    child: CircularProgressIndicator(),
                                  )
                                : ElevatedButton(
                                    onPressed: () {
                                      debugPrint('Load More button pressed');
                                      quantityProvider.loadMoreItems();
                                    },
                                    child: Text(
                                        'Load More (${quantityProvider.totalItems - quantityProvider.items.length} remaining)'),
                                  ),
                          ),

                        // End of list indicator
                        if (!quantityProvider.canLoadMore &&
                            !quantityProvider.isLoadingMore &&
                            quantityProvider.items.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.all(16.0),
                            child: Text(
                              'All items loaded',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 14,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
