import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../providers/admin_provider.dart';
import '../models/service.dart';
import '../models/staff.dart';
import '../models/salon_settings.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_card.dart';
import '../widgets/custom_input.dart';
import '../widgets/custom_toggle.dart';
import '../widgets/custom_select.dart';

class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({Key? key}) : super(key: key);

  @override
  State<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _currentTab = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() {
      setState(() {
        _currentTab = _tabController.index;
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showToast(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppTheme.errorColor : AppTheme.successColor,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _handleLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout from admin dashboard?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          CustomButton(
            text: 'Logout',
            onPressed: () => Navigator.pop(context, true),
            variant: ButtonVariant.danger,
            size: ButtonSize.sm,
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final adminProvider = context.read<AdminProvider>();
      adminProvider.logout();
      Navigator.of(context).pop(true); // Return to billing screen
      _showToast('Logged out successfully');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryBackground,
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Admin Dashboard'),
            Text(
              'Manage your salon settings and data',
              style: TextStyle(
                fontSize: 10,
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
        actions: [
          CustomButton(
            text: 'Logout',
            onPressed: _handleLogout,
            variant: ButtonVariant.danger,
            size: ButtonSize.sm,
            icon: const Icon(Icons.logout, size: 16),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.primaryAccent,
          unselectedLabelColor: AppTheme.textSecondary,
          indicatorColor: AppTheme.primaryAccent,
          tabs: const [
            Tab(text: 'Password', icon: Icon(Icons.lock_outline, size: 18)),
            Tab(text: 'Services', icon: Icon(Icons.content_cut, size: 18)),
            Tab(text: 'Staff', icon: Icon(Icons.people_outline, size: 18)),
            Tab(text: 'Settings', icon: Icon(Icons.settings_outlined, size: 18)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _PasswordTab(onShowToast: _showToast),
          _ServicesTab(onShowToast: _showToast),
          _StaffTab(onShowToast: _showToast),
          _SettingsTab(onShowToast: _showToast),
        ],
      ),
    );
  }
}

// Password Management Tab
class _PasswordTab extends StatefulWidget {
  final Function(String, {bool isError}) onShowToast;

  const _PasswordTab({required this.onShowToast});

  @override
  State<_PasswordTab> createState() => _PasswordTabState();
}

class _PasswordTabState extends State<_PasswordTab> {
  String _currentPassword = '';
  String _newPassword = '';
  String _confirmPassword = '';
  String _errorMessage = '';

  Future<void> _handleChangePassword() async {
    if (_currentPassword.isEmpty || _newPassword.isEmpty || _confirmPassword.isEmpty) {
      setState(() {
        _errorMessage = 'Please fill all fields';
      });
      return;
    }

    if (_newPassword.length < 6) {
      setState(() {
        _errorMessage = 'Password must be at least 6 characters';
      });
      return;
    }

    if (_newPassword != _confirmPassword) {
      setState(() {
        _errorMessage = 'Passwords do not match';
      });
      return;
    }

    final adminProvider = context.read<AdminProvider>();
    final success = await adminProvider.changePassword(_currentPassword, _newPassword);

    if (success) {
      widget.onShowToast('Password changed successfully!');
      setState(() {
        _currentPassword = '';
        _newPassword = '';
        _confirmPassword = '';
        _errorMessage = '';
      });
    } else {
      setState(() {
        _errorMessage = 'Current password is incorrect';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: SizedBox(
          width: 500,
          child: CustomCard(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Change Admin Password',
                  style: TextStyle(
                    color: AppTheme.primaryAccent,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 24),
                CustomInput(
                  label: 'Current Password',
                  value: _currentPassword,
                  onChanged: (value) => setState(() {
                    _currentPassword = value;
                    _errorMessage = '';
                  }),
                  hint: 'Enter current password',
                ),
                const SizedBox(height: 16),
                CustomInput(
                  label: 'New Password (min 6 characters)',
                  value: _newPassword,
                  onChanged: (value) => setState(() {
                    _newPassword = value;
                    _errorMessage = '';
                  }),
                  hint: 'Enter new password',
                ),
                const SizedBox(height: 16),
                CustomInput(
                  label: 'Confirm New Password',
                  value: _confirmPassword,
                  onChanged: (value) => setState(() {
                    _confirmPassword = value;
                    _errorMessage = '';
                  }),
                  hint: 'Re-enter new password',
                ),
                if (_errorMessage.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    _errorMessage,
                    style: const TextStyle(
                      color: AppTheme.errorColor,
                      fontSize: 12,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                CustomButton(
                  text: 'Change Password',
                  onPressed: _handleChangePassword,
                  variant: ButtonVariant.primary,
                  size: ButtonSize.lg,
                  fullWidth: true,
                  icon: const Icon(Icons.save, size: 18),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Services Management Tab
class _ServicesTab extends StatefulWidget {
  final Function(String, {bool isError}) onShowToast;

  const _ServicesTab({required this.onShowToast});

  @override
  State<_ServicesTab> createState() => _ServicesTabState();
}

class _ServicesTabState extends State<_ServicesTab> {
  List<Service> _services = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadServices();
  }

  Future<void> _loadServices() async {
    final adminProvider = context.read<AdminProvider>();
    final services = await adminProvider.getServices();
    setState(() {
      _services = services;
      _isLoading = false;
    });
  }

  Future<void> _showServiceDialog({Service? service}) async {
    await showDialog(
      context: context,
      builder: (context) => _ServiceDialog(
        service: service,
        categories: _services.map((s) => s.category).toSet().toList(),
        onSave: (newService) async {
          final adminProvider = context.read<AdminProvider>();
          if (service != null) {
            await adminProvider.updateService(newService);
            widget.onShowToast('Service updated successfully');
          } else {
            await adminProvider.addService(newService);
            widget.onShowToast('Service added successfully');
          }
          await _loadServices();
        },
      ),
    );
  }

  Future<void> _deleteService(Service service) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Service'),
        content: Text('Are you sure you want to delete "${service.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          CustomButton(
            text: 'Delete',
            onPressed: () => Navigator.pop(context, true),
            variant: ButtonVariant.danger,
            size: ButtonSize.sm,
          ),
        ],
      ),
    );

    if (confirm == true) {
      final adminProvider = context.read<AdminProvider>();
      await adminProvider.deleteService(service.id);
      widget.onShowToast('Service deleted successfully');
      await _loadServices();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final categories = _services.map((s) => s.category).toSet().toList();
    categories.sort();

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Manage Services',
                style: TextStyle(
                  color: AppTheme.primaryAccent,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              CustomButton(
                text: 'Add Service',
                onPressed: () => _showServiceDialog(),
                variant: ButtonVariant.primary,
                icon: const Icon(Icons.add, size: 18),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              final categoryServices = _services.where((s) => s.category == category).toList();

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      category,
                      style: const TextStyle(
                        color: AppTheme.primaryAccent,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  ...categoryServices.map((service) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: CustomCard(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            if (service.image != null)
                              Container(
                                width: 48,
                                height: 48,
                                margin: const EdgeInsets.only(right: 16),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(6),
                                  color: AppTheme.darkGray,
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: Image.memory(
                                    base64Decode(service.image!.split(',').last),
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return const Icon(
                                        Icons.content_cut,
                                        color: AppTheme.textSecondary,
                                      );
                                    },
                                  ),
                                ),
                              ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    service.name,
                                    style: const TextStyle(
                                      color: AppTheme.textPrimary,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${service.isStartsFrom ? 'Starts from ' : ''}₹${service.price.toStringAsFixed(0)}',
                                    style: const TextStyle(
                                      color: AppTheme.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => _showServiceDialog(service: service),
                              icon: const Icon(Icons.edit_outlined, size: 18),
                              color: Colors.blue,
                            ),
                            IconButton(
                              onPressed: () => _deleteService(service),
                              icon: const Icon(Icons.delete_outline, size: 18),
                              color: AppTheme.errorColor,
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                  const SizedBox(height: 8),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

// Service Dialog
class _ServiceDialog extends StatefulWidget {
  final Service? service;
  final List<String> categories;
  final Function(Service) onSave;

  const _ServiceDialog({
    this.service,
    required this.categories,
    required this.onSave,
  });

  @override
  State<_ServiceDialog> createState() => _ServiceDialogState();
}

class _ServiceDialogState extends State<_ServiceDialog> {
  late String _name;
  late String _category;
  late String _price;
  late bool _isStartsFrom;
  String? _image;
  String _newCategory = '';

  @override
  void initState() {
    super.initState();
    _name = widget.service?.name ?? '';
    _category = widget.service?.category ?? (widget.categories.isNotEmpty ? widget.categories.first : '');
    _price = widget.service?.price.toString() ?? '';
    _isStartsFrom = widget.service?.isStartsFrom ?? false;
    _image = widget.service?.image;
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      final base64Image = 'data:image/png;base64,${base64Encode(bytes)}';
      setState(() {
        _image = base64Image;
      });
    }
  }

  void _handleSave() {
    if (_name.isEmpty || _category.isEmpty || _price.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all required fields'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    final price = double.tryParse(_price);
    if (price == null || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid price'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    final service = Service(
      id: widget.service?.id ?? const Uuid().v4(),
      name: _name,
      category: _category,
      price: price,
      isStartsFrom: _isStartsFrom,
      image: _image,
    );

    widget.onSave(service);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: 500,
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.service == null ? 'Add Service' : 'Edit Service',
                style: const TextStyle(
                  color: AppTheme.primaryAccent,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 24),
              CustomInput(
                label: 'Service Name *',
                value: _name,
                onChanged: (value) => setState(() => _name = value),
                hint: 'e.g., Regular Haircut',
              ),
              const SizedBox(height: 16),
              if (widget.categories.isNotEmpty)
                CustomSelect(
                  label: 'Category *',
                  value: _category,
                  items: [...widget.categories, 'Add New']
                      .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                      .toList(),
                  onChanged: (value) {
                    if (value == 'Add New') {
                      setState(() => _category = '');
                    } else {
                      setState(() => _category = value ?? '');
                    }
                  },
                ),
              if (_category.isEmpty || !widget.categories.contains(_category)) ...[
                const SizedBox(height: 16),
                CustomInput(
                  label: 'New Category Name *',
                  value: _newCategory,
                  onChanged: (value) => setState(() {
                    _newCategory = value;
                    _category = value;
                  }),
                  hint: 'Enter category name',
                ),
              ],
              const SizedBox(height: 16),
              CustomInput(
                label: 'Price (₹) *',
                value: _price,
                onChanged: (value) => setState(() => _price = value),
                keyboardType: TextInputType.number,
                hint: 'e.g., 250',
              ),
              const SizedBox(height: 16),
              if (_image != null) ...[
                Container(
                  width: 128,
                  height: 128,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: AppTheme.darkGray,
                  ),
                  child: Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.memory(
                          base64Decode(_image!.split(',').last),
                          width: 128,
                          height: 128,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned(
                        top: 4,
                        right: 4,
                        child: IconButton(
                          onPressed: () => setState(() => _image = null),
                          icon: const Icon(Icons.close, size: 16),
                          style: IconButton.styleFrom(
                            backgroundColor: AppTheme.errorColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.all(4),
                            minimumSize: const Size(24, 24),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              CustomButton(
                text: _image != null ? 'Change Image' : 'Upload Image',
                onPressed: _pickImage,
                variant: ButtonVariant.secondary,
                icon: const Icon(Icons.upload, size: 16),
                fullWidth: true,
              ),
              const SizedBox(height: 16),
              CustomToggle(
                label: 'Starts From Pricing',
                value: _isStartsFrom,
                onChanged: (value) => setState(() => _isStartsFrom = value),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      text: 'Cancel',
                      onPressed: () => Navigator.pop(context),
                      variant: ButtonVariant.secondary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomButton(
                      text: 'Save',
                      onPressed: _handleSave,
                      variant: ButtonVariant.primary,
                      icon: const Icon(Icons.save, size: 16),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Staff Tab
class _StaffTab extends StatefulWidget {
  final Function(String, {bool isError}) onShowToast;

  const _StaffTab({required this.onShowToast});

  @override
  State<_StaffTab> createState() => _StaffTabState();
}

class _StaffTabState extends State<_StaffTab> {
  List<Staff> _staff = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStaff();
  }

  Future<void> _loadStaff() async {
    final adminProvider = context.read<AdminProvider>();
    final staff = await adminProvider.getStaff();
    setState(() {
      _staff = staff;
      _isLoading = false;
    });
  }

  Future<void> _showStaffDialog({Staff? staff}) async {
    String name = staff?.name ?? '';
    bool active = staff?.active ?? true;

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Dialog(
          child: Container(
            width: 400,
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  staff == null ? 'Add Staff' : 'Edit Staff',
                  style: const TextStyle(
                    color: AppTheme.primaryAccent,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 24),
                CustomInput(
                  label: 'Staff Name *',
                  value: name,
                  onChanged: (value) => name = value,
                  hint: 'Enter staff name',
                ),
                const SizedBox(height: 16),
                CustomToggle(
                  label: 'Active',
                  value: active,
                  onChanged: (value) => setState(() => active = value),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: CustomButton(
                        text: 'Cancel',
                        onPressed: () => Navigator.pop(context),
                        variant: ButtonVariant.secondary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomButton(
                        text: 'Save',
                        onPressed: () => Navigator.pop(context, {'name': name, 'active': active}),
                        variant: ButtonVariant.primary,
                        icon: const Icon(Icons.save, size: 16),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (result != null && result['name'].toString().isNotEmpty) {
      final adminProvider = context.read<AdminProvider>();
      final newStaff = Staff(
        id: staff?.id ?? const Uuid().v4(),
        name: result['name'],
        active: result['active'],
      );

      if (staff != null) {
        await adminProvider.updateStaff(newStaff);
        widget.onShowToast('Staff updated successfully');
      } else {
        await adminProvider.addStaff(newStaff);
        widget.onShowToast('Staff added successfully');
      }
      await _loadStaff();
    }
  }

  Future<void> _deleteStaff(Staff staff) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Staff'),
        content: Text('Are you sure you want to delete "${staff.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          CustomButton(
            text: 'Delete',
            onPressed: () => Navigator.pop(context, true),
            variant: ButtonVariant.danger,
            size: ButtonSize.sm,
          ),
        ],
      ),
    );

    if (confirm == true) {
      final adminProvider = context.read<AdminProvider>();
      await adminProvider.deleteStaff(staff.id);
      widget.onShowToast('Staff deleted successfully');
      await _loadStaff();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Manage Staff',
                style: TextStyle(
                  color: AppTheme.primaryAccent,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              CustomButton(
                text: 'Add Staff',
                onPressed: () => _showStaffDialog(),
                variant: ButtonVariant.primary,
                icon: const Icon(Icons.add, size: 18),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _staff.length,
            itemBuilder: (context, index) {
              final staff = _staff[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: CustomCard(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              staff.name,
                              style: const TextStyle(
                                color: AppTheme.textPrimary,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              staff.active ? 'Active' : 'Inactive',
                              style: TextStyle(
                                color: staff.active ? AppTheme.successColor : AppTheme.errorColor,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => _showStaffDialog(staff: staff),
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        color: Colors.blue,
                      ),
                      IconButton(
                        onPressed: () => _deleteStaff(staff),
                        icon: const Icon(Icons.delete_outline, size: 18),
                        color: AppTheme.errorColor,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// Settings Tab
class _SettingsTab extends StatefulWidget {
  final Function(String, {bool isError}) onShowToast;

  const _SettingsTab({required this.onShowToast});

  @override
  State<_SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<_SettingsTab> {
  late SalonSettings _settings;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final adminProvider = context.read<AdminProvider>();
    final settings = await adminProvider.getSettings();
    setState(() {
      _settings = settings;
      _isLoading = false;
    });
  }

  Future<void> _saveSettings() async {
    final adminProvider = context.read<AdminProvider>();
    await adminProvider.updateSettings(_settings);
    widget.onShowToast('Settings saved successfully');
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        CustomCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Salon Details',
                style: TextStyle(
                  color: AppTheme.primaryAccent,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              CustomInput(
                label: 'Salon Name',
                value: _settings.name,
                onChanged: (value) => setState(() {
                  _settings = _settings.copyWith(name: value);
                }),
              ),
              const SizedBox(height: 16),
              CustomInput(
                label: 'Logo (Emoji)',
                value: _settings.logo,
                onChanged: (value) => setState(() {
                  _settings = _settings.copyWith(logo: value);
                }),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        CustomCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Tax Settings',
                style: TextStyle(
                  color: AppTheme.primaryAccent,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              CustomToggle(
                label: 'GST Enabled',
                value: _settings.gstEnabled,
                onChanged: (value) => setState(() {
                  _settings = _settings.copyWith(gstEnabled: value);
                }),
              ),
              const SizedBox(height: 16),
              CustomInput(
                label: 'GST Rate (%)',
                value: _settings.gstRate.toString(),
                onChanged: (value) {
                  final rate = double.tryParse(value) ?? 18;
                  setState(() {
                    _settings = _settings.copyWith(gstRate: rate);
                  });
                },
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        CustomCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Bill Settings',
                style: TextStyle(
                  color: AppTheme.primaryAccent,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              CustomInput(
                label: 'Bill Footer Message',
                value: _settings.billFooter,
                onChanged: (value) => setState(() {
                  _settings = _settings.copyWith(billFooter: value);
                }),
                hint: 'Thank you message',
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        CustomButton(
          text: 'Save Settings',
          onPressed: _saveSettings,
          variant: ButtonVariant.primary,
          size: ButtonSize.lg,
          fullWidth: true,
          icon: const Icon(Icons.save, size: 18),
        ),
      ],
    );
  }
}
