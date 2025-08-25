import 'package:digitalcashbook/core/constants/colors.dart';
import 'package:digitalcashbook/data/models/manage_categories_model.dart';
import 'package:digitalcashbook/providers/manage_categories_provider.dart';
import 'package:digitalcashbook/views/widgets/custom_action_button.dart';
import 'package:digitalcashbook/views/widgets/custom_search_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

class ManageCategoriesScreen extends StatelessWidget {
  ManageCategoriesScreen({super.key});

  final _categoryNameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Manage Categories',
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, size: 24.w),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ),
      body: Consumer<CategoryProvider>(
        builder: (context, provider, child) {
          return RefreshIndicator(
            onRefresh: () async {
              await provider.fetchCategories();
            },
            child: SingleChildScrollView(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Organize your items with custom categories',
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: Colors.grey[600],
                    ),
                  ),
                  SizedBox(height: 24.h),

                  // Add Category Card
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(16.w),
                      child: Column(
                        children: [
                          Text(
                            'Add New Category',
                            style: TextStyle(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 16.h),
                          _buildTextField(
                              _categoryNameController, 'Category Name'),
                          SizedBox(height: 12.h),
                          _buildTextField(
                              _descriptionController, 'Description (Optional)'),
                          SizedBox(height: 16.h),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: provider.isLoading
                                  ? null
                                  : () => _addCategory(context),
                              icon: Icon(Icons.add, size: 20.w),
                              label: Text(
                                provider.isLoading
                                    ? 'Adding...'
                                    : 'Add Category',
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                padding: EdgeInsets.symmetric(vertical: 14.h),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                              ),
                            ),
                          ),
                          if (provider.errorMessage != null)
                            Padding(
                              padding: EdgeInsets.only(top: 8.h),
                              child: Text(
                                provider.errorMessage!,
                                style: TextStyle(
                                  color: Colors.red,
                                  fontSize: 14.sp,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 24.h),

                  // Categories List
                  Text(
                    'Your Categories',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  CustomSearchField(
                    controller: _searchController,
                    onChanged: (query) {
                      provider.setSearchQuery(query);
                    },
                    hintText: 'Search Category by name',
                  ),
                  SizedBox(height: 12.h),
                  provider.isLoading
                      ? Center(child: CircularProgressIndicator())
                      : provider.filteredcategories.isEmpty
                          ? Card(
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Padding(
                                padding: EdgeInsets.all(16.w),
                                child: Text(
                                  'No categories added yet',
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ),
                            )
                          : Column(
                              // Hint: Using filteredcategories instead of categories
                              children: provider.filteredcategories.reversed
                                  .map((category) => _buildCategoryItem(
                                        context,
                                        category: category,
                                      ))
                                  .toList(),
                            ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: 16.w,
          vertical: 14.h,
        ),
      ),
    );
  }

  Widget _buildCategoryItem(
    BuildContext context, {
    required Category category,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
      ),
      margin: EdgeInsets.only(bottom: 12.h),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  category.name,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Row(
                  children: [
                    CustomActionButton(
                      icon: Icons.edit_outlined,
                      color: Colors.blue,
                      onPressed: () => _editCategory(context, category),
                    ),
                    SizedBox(width: 8.w),
                    CustomActionButton(
                      icon: Icons.delete_outline,
                      color: Colors.red,
                      onPressed: () => _deleteCategory(context, category),
                    ),
                  ],
                ),
              ],
            ),
            if (category.description.isNotEmpty &&
                category.description != 'No description')
              Padding(
                padding: EdgeInsets.only(top: 4.h),
                child: Text(
                  category.description,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: Colors.grey[600],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _addCategory(BuildContext context) {
    final name = _categoryNameController.text.trim();
    final description = _descriptionController.text.trim();

    if (name.isEmpty) return;

    Provider.of<CategoryProvider>(context, listen: false)
        .addCategory(name, description)
        .then((_) {
      _categoryNameController.clear();
      _descriptionController.clear();
    });
  }

  void _editCategory(BuildContext context, Category category) {
    final nameController = TextEditingController(text: category.name);
    final descriptionController =
        TextEditingController(text: category.description);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Edit Category'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildTextField(nameController, 'Category Name'),
              SizedBox(height: 12.h),
              _buildTextField(descriptionController, 'Description (Optional)'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final name = nameController.text.trim();
                final description = descriptionController.text.trim();
                if (name.isEmpty) return;
                Provider.of<CategoryProvider>(context, listen: false)
                    .updateCategory(category.id, name, description)
                    .then((_) => Navigator.pop(context));
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _deleteCategory(BuildContext context, Category category) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Delete Category'),
          content: Text('Are you sure you want to delete "${category.name}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Provider.of<CategoryProvider>(context, listen: false)
                    .deleteCategory(category.id)
                    .then((_) => Navigator.pop(context));
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: Text('Delete'),
            ),
          ],
        );
      },
    );
  }
}
