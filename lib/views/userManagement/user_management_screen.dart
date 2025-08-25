// user_management_screen.dart
import 'package:digitalcashbook/core/constants/colors.dart';
import 'package:digitalcashbook/data/models/user_list_model.dart';
import 'package:digitalcashbook/providers/user_provider.dart';
import 'package:digitalcashbook/providers/user_list_provider.dart';
import 'package:digitalcashbook/views/widgets/custom_action_button.dart';
import 'package:digitalcashbook/views/widgets/custom_search_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  List<String> filteredNames = [];
  List<String> allNames = [];

  // Changed default role to lowercase 'user'
  String _selectedRole = 'user';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadUsers();
    });
    _searchController.addListener(() {
      context.read<UserListViewModel>().setSearchQuery(_searchController.text);
    });
  }

  Future<void> _loadUsers() async {
    final userListViewModel = context.read<UserListViewModel>();
    await userListViewModel.fetchUsers();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _filterNames(String query) {
    setState(() {
      filteredNames = allNames
          .where((name) => name.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'User Management',
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.background,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppColors.primary,
        automaticallyImplyLeading: true,
      ),
      body: Consumer2<UserViewModel, UserListViewModel>(
        builder: (context, userViewModel, userListViewModel, child) {
          // Added sorting logic to display admins first and latest users first
          final sortedUsers =
              List<UserListItem>.from(userListViewModel.filteredUsers)
                ..sort((a, b) {
                  // Prioritize admins over users
                  if (a.role.toLowerCase() == 'admin' &&
                      b.role.toLowerCase() != 'admin') {
                    return -1;
                  } else if (a.role.toLowerCase() != 'admin' &&
                      b.role.toLowerCase() == 'admin') {
                    return 1;
                  }
                  // Sort by createdAt in descending order (latest first)
                  return b.createdAt.compareTo(a.createdAt);
                });

          return SingleChildScrollView(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 8.h),
                Center(
                  child: Text(
                    'Manage your users with ease and efficiency',
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: AppColors.darkGrey,
                    ),
                  ),
                ),

                // User Creation Card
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
                          'Add New User',
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 16.h),
                        _buildTextField(_usernameController, 'Username'),
                        SizedBox(height: 12.h),
                        _buildTextField(_passwordController, 'Password',
                            isPassword: true),
                        SizedBox(height: 12.h),
                        _buildRoleDropdown(),
                        SizedBox(height: 16.h),
                        if (userViewModel.isLoading)
                          const CircularProgressIndicator()
                        else if (userViewModel.errorMessage != null)
                          Text(
                            userViewModel.errorMessage!,
                            style: TextStyle(color: Colors.red),
                          )
                        else
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () => _addUser(context, userViewModel),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                padding: EdgeInsets.symmetric(vertical: 14.h),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                              ),
                              child: Text(
                                'Add User',
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.cardBackground,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 24.h),

                Text(
                  'User List',
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                CustomSearchField(
                  controller: _searchController,
                  onChanged: (query) {
                    // HINT: Update search query in view model on text change
                    userListViewModel.setSearchQuery(query);
                  },
                  hintText: 'Search by username',
                ),
                SizedBox(height: 16.h),
                if (userListViewModel.isLoading)
                  const Center(child: CircularProgressIndicator())
                else if (userListViewModel.errorMessage != null)
                  Column(
                    children: [
                      Container(
                        padding: EdgeInsets.all(12.w),
                        decoration: BoxDecoration(
                          color: Colors.red[50],
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.error_outline, color: Colors.red),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: Text(
                                userListViewModel.errorMessage!,
                                style: TextStyle(color: Colors.red[800]),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (userListViewModel.errorMessage!
                          .contains('Session expired'))
                        Padding(
                          padding: EdgeInsets.only(top: 12.h),
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              padding: EdgeInsets.symmetric(
                                  vertical: 14.h, horizontal: 24.w),
                            ),
                            onPressed: () {
                              Navigator.pushReplacementNamed(context, '/login');
                            },
                            child: Text(
                              'Please login again',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                    ],
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    // Updated to use sortedUsers instead of userListViewModel.users
                    itemCount: sortedUsers.length,
                    separatorBuilder: (context, index) =>
                        SizedBox(height: 12.h),
                    // Updated to use sortedUsers
                    itemBuilder: (context, index) {
                      final user = sortedUsers[index];
                      return Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12.r),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Card(
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(16.w),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Header with username and role chip
                                Row(
                                  children: [
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 12.w,
                                        vertical: 4.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _getRoleColor(user.role),
                                        borderRadius:
                                            BorderRadius.circular(20.r),
                                      ),
                                      child: Text(
                                        // Changed to display role in uppercase for UI only
                                        user.role.toUpperCase(),
                                        style: TextStyle(
                                          fontSize: 10.sp,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 12.h),
                                // User details
                                _buildUserInfoRow(
                                  icon: Icons.person_outline,
                                  label: 'Username',
                                  value: user.username,
                                ),
                                _buildUserInfoRow(
                                  icon: Icons.work_outline,
                                  label: 'Role',
                                  value: user.role,
                                ),
                                _buildUserInfoRow(
                                  icon: Icons.calendar_today_outlined,
                                  label: 'Created',
                                  value: DateFormat('MMM d, y')
                                      .format(user.createdAt.toLocal()),
                                ),
                                SizedBox(height: 12.h),
                                // Action buttons
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    CustomActionButton(
                                      icon: Icons.edit_outlined,
                                      color: Colors.blue,
                                      onPressed: () => _editUser(user.id),
                                    ),
                                    SizedBox(width: 12.w),
                                    CustomActionButton(
                                      icon: Icons.delete_outline,
                                      color: Colors.red,
                                      onPressed: () => _deleteUser(user.id),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label,
      {bool isPassword = false}) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: AppColors.darkGrey),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: 16.w,
          vertical: 14.h,
        ),
      ),
      style: TextStyle(color: AppColors.textPrimary),
    );
  }

  // Modified to use lowercase roles 'user' and 'admin'
  Widget _buildRoleDropdown({
    String? selectedRole,
    ValueChanged<String?>? onChanged,
  }) {
    // Updated roles to lowercase
    const roles = ['user', 'admin'];
    return DropdownButtonFormField<String>(
      value: selectedRole != null && roles.contains(selectedRole)
          ? selectedRole
          : 'user', // Fallback to 'user' if invalid
      decoration: InputDecoration(
        labelText: 'Role',
        labelStyle: TextStyle(color: AppColors.darkGrey),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: 16.w,
          vertical: 14.h,
        ),
      ),
      style: TextStyle(color: AppColors.textPrimary),
      items: roles.map((String role) {
        return DropdownMenuItem<String>(
          value: role,
          // Display role capitalized in UI
          child: Text(role[0].toUpperCase() + role.substring(1)),
        );
      }).toList(),
      onChanged: onChanged ??
          (String? newValue) {
            setState(() {
              _selectedRole = newValue ?? 'user';
            });
          },
    );
  }

  // Modified to handle lowercase roles
  void _editUser(String userId) async {
    final userListViewModel = context.read<UserListViewModel>();
    final user = userListViewModel.users.firstWhere(
      (user) => user.id == userId,
      orElse: () => UserListItem(
        id: '',
        username: '',
        role: 'user', // Default to 'user' if not found
        createdAt: DateTime.now(),
        version: 0,
      ),
    );

    if (user.id.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User not found')),
      );
      return;
    }

    final usernameController = TextEditingController(text: user.username);
    final passwordController = TextEditingController();
    // Normalize role to match dropdown items (lowercase)
    String selectedRole = ['user', 'admin'].contains(user.role.toLowerCase())
        ? user.role.toLowerCase()
        : 'user';

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit User'),
        content: SingleChildScrollView(
          child: StatefulBuilder(
            builder: (context, setState) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildTextField(usernameController, 'Username'),
                SizedBox(height: 12.h),
                _buildTextField(
                  passwordController,
                  'Password (optional)',
                  isPassword: true,
                ),
                SizedBox(height: 12.h),
                _buildRoleDropdown(
                  selectedRole: selectedRole,
                  onChanged: (newValue) {
                    setState(() {
                      selectedRole = newValue ?? 'user';
                    });
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await userListViewModel.editUser(
          userId,
          usernameController.text.trim(),
          passwordController.text.trim().isEmpty
              ? null
              : passwordController.text.trim(),
          selectedRole,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User updated successfully')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update user: $e')),
        );
      }
    }

    usernameController.dispose();
    passwordController.dispose();
  }

  Widget _buildHeader(String text) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 14.sp,
          fontWeight: FontWeight.w600,
          color: Colors.grey[700],
        ),
      ),
    );
  }

  DataRow _buildDataRow({
    required String username,
    required String role,
    required String createdAt,
    required String id,
  }) {
    return DataRow(
      cells: [
        DataCell(Text(username)),
        DataCell(Text(role)),
        DataCell(Text(createdAt)),
        DataCell(Row(
          children: [
            IconButton(
              icon: Icon(Icons.edit, size: 20.w, color: Colors.blue),
              onPressed: () => _editUser(id),
            ),
            SizedBox(width: 8.w),
            IconButton(
              icon: Icon(Icons.delete, size: 20.w, color: Colors.red),
              onPressed: () => _deleteUser(id),
            ),
          ],
        )),
      ],
    );
  }

  // Modified to handle lowercase roles and removed capitalize() call
  void _addUser(BuildContext context, UserViewModel viewModel) {
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();
    if (username.isNotEmpty && password.isNotEmpty) {
      try {
        viewModel.registerUser(username, password, _selectedRole).then((_) {
          final userListViewModel = context.read<UserListViewModel>();
          final newUser = viewModel.users.last;
          final newUserListItem = UserListItem(
            id: newUser.id,
            username: newUser.username,
            role: _selectedRole, // Use lowercase role directly
            createdAt: DateTime.now(),
            version: 0,
          );
          userListViewModel.addUser(newUserListItem);
          _usernameController.clear();
          _passwordController.clear();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('User added successfully')),
          );
        });
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to add user: $e')),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
    }
  }

  void _deleteUser(String userId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: const Text('Are you sure you want to delete this user?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final userListViewModel = context.read<UserListViewModel>();
      try {
        await userListViewModel.deleteUser(userId);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User deleted successfully')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete user: $e')),
        );
      }
    }
  }
}

Widget _buildUserInfoRow({
  required IconData icon,
  required String label,
  required String value,
}) {
  return Padding(
    padding: EdgeInsets.symmetric(vertical: 6.h),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 18.w,
          color: Colors.grey[500],
        ),
        SizedBox(width: 12.w),
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.sp,
              color: Colors.grey[600],
            ),
          ),
        ),
        Expanded(
          flex: 5,
          child: Text(
            value,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    ),
  );
}

Color _getRoleColor(String role) {
  switch (role.toLowerCase()) {
    case 'admin':
      return AppColors.primary;
    case 'manager':
      return Colors.blue;
    case 'editor':
      return Colors.teal;
    default:
      return Colors.grey;
  }
}
