// lib/screens/manage_item_screen.dart
import 'package:digitalcashbook/data/models/item_summary_model.dart';
import 'package:digitalcashbook/providers/item_summary_provider.dart';
import 'package:digitalcashbook/providers/manage_iteam_provider.dart';
import 'package:digitalcashbook/views/widgets/custom_search_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:digitalcashbook/data/models/manage_item_model.dart';

class ManageItemScreen extends StatelessWidget {
  const ManageItemScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final TextEditingController _searchController = TextEditingController();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
            create: (_) => ManageItemProvider()..fetchItems()),
        ChangeNotifierProvider(
            create: (_) => ItemSummaryProvider()..fetchItemSummary()),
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
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
          child: Consumer2<ManageItemProvider, ItemSummaryProvider>(
            builder: (context, itemProvider, summaryProvider, child) {
              if (itemProvider.isLoading && itemProvider.items.isEmpty ||
                  summaryProvider.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (itemProvider.errorMessage != null ||
                  summaryProvider.errorMessage != null) {
                return Center(
                  child: Text(
                    itemProvider.errorMessage ?? summaryProvider.errorMessage!,
                    style:
                        GoogleFonts.poppins(fontSize: 16.sp, color: Colors.red),
                  ),
                );
              }

              if (itemProvider.items.isEmpty) {
                return Center(
                  child: Text(
                    'No items found',
                    style: GoogleFonts.poppins(fontSize: 16.sp),
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () async {
                  await context.read<ManageItemProvider>().refreshItems();
                  await context
                      .read<ItemSummaryProvider>()
                      .refreshItemSummary();
                },
                child: ListView.separated(
                  itemCount: itemProvider.filterediteam.length +
                      2, // +1 for summary, +1 for search
                  separatorBuilder: (_, index) => SizedBox(height: 14.h),
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return _buildInventorySummary(
                          summaryProvider.itemSummary);
                    } else if (index == 1) {
                      return CustomSearchField(
                        controller: _searchController,
                        onChanged: (query) {
                          itemProvider.setSearchQuery(
                              query); // Make sure this method exists
                        },
                        hintText: 'Search item by name',
                      );
                    }

                    final item = itemProvider
                        .filterediteam[index - 2]; // Shift index by 2
                    return _buildItemCard(item);
                  },
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildInventorySummary(ItemSummaryModel? summary) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 16.w),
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
          if (summary != null) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _summaryItem('Total Qty', summary.totalQuantity),
                _summaryItem('Total Cost', summary.totalCostPrice),
              ],
            ),
            SizedBox(height: 10.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _summaryItem('Total Retail', summary.totalRetailPrice),
                _summaryItem('Total Sale', summary.totalSalePrice),
              ],
            ),
          ] else ...[
            Text(
              'No summary data available',
              style: GoogleFonts.poppins(fontSize: 14.sp, color: Colors.grey),
            ),
          ],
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
          label.contains('Qty')
              ? '${value.toInt()}'
              : '₨${value.toStringAsFixed(2)}',
          style: GoogleFonts.poppins(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildItemCard(ManageItemModel item) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.product.name,
            style: GoogleFonts.poppins(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 6.h),
          Row(
            children: [
              Icon(Icons.palette_outlined, color: Colors.teal, size: 18.sp),
              SizedBox(width: 6.w),
              Text(
                '${item.color} (${item.colorCode})',
                style: GoogleFonts.poppins(
                    fontSize: 14.sp, color: Colors.grey.shade700),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _detailItem(Icons.inventory_2_outlined, "Quantity",
                  item.quantity.toString()),
              _detailItem(Icons.category_outlined, "Category", item.category),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _detailItem(Icons.sell_outlined, "Price",
                  '₨${item.product.retailPrice.toStringAsFixed(2)}'),
              _detailItem(Icons.percent, "Discount",
                  '${item.discountPercentage.toStringAsFixed(2)}%'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _detailItem(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16.sp, color: Colors.grey.shade600),
        SizedBox(width: 6.w),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12.sp,
                color: Colors.grey.shade500,
              ),
            ),
            Text(
              value,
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
