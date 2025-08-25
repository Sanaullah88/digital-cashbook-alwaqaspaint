import 'package:digitalcashbook/data/models/manage_product_model.dart';
import 'package:digitalcashbook/providers/manage_product_provider.dart';
import 'package:digitalcashbook/providers/product_summary_provider.dart';
import 'package:digitalcashbook/views/widgets/custom_search_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class ManageProductScreen extends StatefulWidget {
  const ManageProductScreen({super.key});

  @override
  _ManageProductScreenState createState() => _ManageProductScreenState();
}

class _ManageProductScreenState extends State<ManageProductScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _isLoadingMoreTriggered = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Trigger initial fetch for products and summary
    final productProvider = context.read<ProductProvider>();
    final summaryProvider = context.read<ProductSummaryProvider>();

    if (!productProvider.isLoading && productProvider.products.isEmpty) {
      debugPrint('initState: Triggering initial product fetch');
      productProvider.fetchProducts(reset: true);
    } else {
      debugPrint(
          'initState: Skipping initial product fetch, isLoading=${productProvider.isLoading}, products=${productProvider.products.length}');
    }

    if (!summaryProvider.isLoading && summaryProvider.summary == null) {
      debugPrint('initState: Triggering initial summary fetch');
      summaryProvider.fetchProductSummary();
    } else {
      debugPrint(
          'initState: Skipping initial summary fetch, isLoading=${summaryProvider.isLoading}, summary=${summaryProvider.summary != null}');
    }

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 200 &&
          !context.read<ProductProvider>().isLoadingMore &&
          context.read<ProductProvider>().hasMore &&
          !_isLoadingMoreTriggered) {
        debugPrint(
            'Scroll reached end: triggering loadMoreProducts with search=${_searchController.text}');
        _isLoadingMoreTriggered = true;
        context
            .read<ProductProvider>()
            .loadMoreProducts(search: _searchController.text)
            .then((_) {
          _isLoadingMoreTriggered = false;
          debugPrint('Load more completed, reset _isLoadingMoreTriggered');
        });
      }
    });

    // Remove search listener to rely on provider's debouncing
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Manage Products',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: theme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        child: Column(
          children: [
            CustomSearchField(
              controller: _searchController,
              onChanged: (query) {
                context.read<ProductProvider>().setSearchQuery(query);
              },
              hintText: 'Search Product by name',
            ),
            SizedBox(height: 12.h),
            Expanded(
              child: Consumer2<ProductProvider, ProductSummaryProvider>(
                builder: (context, productProvider, summaryProvider, child) {
                  debugPrint(
                      'Building Consumer: products=${productProvider.filteredproduct.length}, hasMore=${productProvider.hasMore}, isLoading=${productProvider.isLoading}, isLoadingMore=${productProvider.isLoadingMore}');

                  // Show loading indicator on initial load if no products
                  if (productProvider.isLoading &&
                      productProvider.products.isEmpty) {
                    debugPrint('Showing full-screen loading indicator');
                    return const Center(child: CircularProgressIndicator());
                  }

                  // Show error message if fetch failed
                  if (productProvider.errorMessage != null) {
                    debugPrint(
                        'Showing product error message: ${productProvider.errorMessage}');
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            productProvider.errorMessage!,
                            style: GoogleFonts.poppins(
                              fontSize: 16.sp,
                              color: Colors.red,
                            ),
                          ),
                          SizedBox(height: 16.h),
                          ElevatedButton(
                            onPressed: () {
                              debugPrint('Retry button pressed');
                              productProvider.fetchProducts(
                                  search: _searchController.text, reset: true);
                            },
                            child: Text('Retry', style: GoogleFonts.poppins()),
                          ),
                        ],
                      ),
                    );
                  }

                  // Show no products message if empty and not loading
                  if (productProvider.filteredproduct.isEmpty) {
                    debugPrint('Showing no products message');
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _searchController.text.isEmpty
                                ? 'No products found'
                                : 'No products match your search',
                            style: GoogleFonts.poppins(fontSize: 16.sp),
                          ),
                          SizedBox(height: 16.h),
                          if (_searchController.text.isNotEmpty)
                            ElevatedButton(
                              onPressed: () {
                                _searchController.clear();
                                productProvider.setSearchQuery('');
                              },
                              child: Text('Clear Search',
                                  style: GoogleFonts.poppins()),
                            ),
                        ],
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () async {
                      await Future.wait([
                        productProvider.refreshProducts(
                            search: _searchController.text),
                        summaryProvider.refreshProductSummary(),
                      ]);
                    },
                    child: ListView.separated(
                      controller: _scrollController,
                      itemCount: productProvider.filteredproduct.length +
                          (productProvider.isLoadingMore ? 1 : 0),
                      separatorBuilder: (_, __) => SizedBox(height: 14.h),
                      itemBuilder: (context, index) {
                        if (index == productProvider.filteredproduct.length &&
                            productProvider.isLoadingMore) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(16.0),
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }

                        if (index == 0) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildInventorySummary(summaryProvider),
                              if (productProvider.filteredproduct.isNotEmpty)
                                SizedBox(height: 12.h),
                              if (productProvider.filteredproduct.isNotEmpty)
                                _buildProductCard(
                                  productProvider.filteredproduct[0],
                                  key: ValueKey(
                                      productProvider.filteredproduct[0].id),
                                ),
                            ],
                          );
                        }

                        final product = productProvider.filteredproduct[index];
                        return _buildProductCard(product,
                            key: ValueKey(product.id));
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInventorySummary(ProductSummaryProvider summaryProvider) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
      decoration: BoxDecoration(
        color: Colors.teal.shade50,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Inventory Summary',
            style: GoogleFonts.poppins(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: Colors.teal.shade800,
            ),
          ),
          SizedBox(height: 10.h),
          if (summaryProvider.isLoading)
            const Center(child: CircularProgressIndicator())
          else if (summaryProvider.errorMessage != null)
            Column(
              children: [
                Text(
                  summaryProvider.errorMessage!,
                  style: GoogleFonts.poppins(
                    fontSize: 14.sp,
                    color: Colors.red,
                  ),
                ),
                SizedBox(height: 8.h),
                ElevatedButton(
                  onPressed: () {
                    debugPrint('Retry summary fetch pressed');
                    summaryProvider.fetchProductSummary();
                  },
                  child: Text('Retry', style: GoogleFonts.poppins()),
                ),
              ],
            )
          else if (summaryProvider.summary != null)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _summaryItem(
                    'Total Cost', summaryProvider.summary!.totalCostPrice),
                _summaryItem(
                    'Total Retail', summaryProvider.summary!.totalRetailPrice),
                _summaryItem(
                    'Total Sale', summaryProvider.summary!.totalSalePrice),
              ],
            )
          else
            Text(
              'No summary data available',
              style: GoogleFonts.poppins(
                fontSize: 14.sp,
                color: Colors.grey.shade600,
              ),
            ),
        ],
      ),
    );
  }

  Widget _summaryItem(String label, num value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12.sp,
            color: Colors.grey.shade600,
          ),
        ),
        Text(
          '₨${value.toStringAsFixed(2)}',
          style: GoogleFonts.poppins(
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildProductCard(Product product, {Key? key}) {
    return Container(
      key: key,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        color: Colors.grey.shade50,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            product.name,
            style: GoogleFonts.poppins(
              fontSize: 16.sp,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 6.h),
          Row(
            children: [
              Icon(Icons.category_outlined, color: Colors.teal, size: 18.sp),
              SizedBox(width: 6.w),
              Text(
                product.category,
                style: GoogleFonts.poppins(
                  fontSize: 14.sp,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _priceItem(Icons.attach_money, "Cost", product.costPrice),
              _priceItem(Icons.sell_outlined, "Retail", product.retailPrice),
              _priceItem(Icons.percent, "Discount", product.discountPercentage,
                  isPercentage: true),
            ],
          ),
        ],
      ),
    );
  }

  Widget _priceItem(IconData icon, String label, num value,
      {bool isPercentage = false}) {
    return Row(
      children: [
        Icon(icon, size: 16.sp, color: Colors.grey.shade600),
        SizedBox(width: 4.w),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade500,
              ),
            ),
            Text(
              isPercentage
                  ? '${value.toStringAsFixed(1)}%'
                  : '₨${value.toStringAsFixed(2)}',
              style: GoogleFonts.poppins(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
