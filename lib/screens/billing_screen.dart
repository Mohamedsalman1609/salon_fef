import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';
import '../models/bill.dart';
import '../models/customer.dart';
import 'package:intl/intl.dart';
import '../providers/billing_provider.dart';
import '../providers/admin_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_card.dart';
import '../widgets/custom_input.dart';
import '../widgets/custom_toggle.dart';
import '../widgets/service_card.dart';
import '../widgets/cart_item_card.dart';
import '../widgets/reports_dialog.dart';
import 'admin_login_screen.dart';
import 'bill_preview_screen.dart';

class BillingScreen extends StatefulWidget {
  const BillingScreen({Key? key}) : super(key: key);

  @override
  State<BillingScreen> createState() => _BillingScreenState();
}

class _BillingScreenState extends State<BillingScreen> {
    late TextEditingController _discountController;
    bool _isUpdatingDiscountController = false;
  late TextEditingController _cashController;
  late TextEditingController _upiController;
  late FocusNode _cashFocusNode;
  late FocusNode _upiFocusNode;
    late FocusNode _discountFocusNode;
    double? _prevDiscount;
  double? _prevCash;
  double? _prevUpi;
  void _showToast(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppTheme.errorColor : AppTheme.successColor,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _onDiscountControllerChanged() {
    if (_isUpdatingDiscountController || !mounted) return;
    final billingProvider = context.read<BillingProvider>();
    final text = _discountController.text.trim();
    if (text.isEmpty) {
      billingProvider.setDiscount(0);
      return;
    }
    final parsed = double.tryParse(text) ?? 0;
    double value = parsed;
    if (value < 0) value = 0;
    if (value > 20) {
      value = 20;
      _isUpdatingDiscountController = true;
      _discountController.text = value.toString();
      _discountController.selection = TextSelection.collapsed(offset: _discountController.text.length);
      _isUpdatingDiscountController = false;
      if (mounted) _showToast('Discount capped at 20%', isError: true);
    }
    billingProvider.setDiscount(value);
  }

  Future<void> _showAdminLogin() async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const AdminLoginScreen(),
        fullscreenDialog: true,
      ),
    );

    if (result == true) {
      // Refresh data after admin changes
      if (mounted) {
        final billingProvider = context.read<BillingProvider>();
        await billingProvider.refreshServices();
        await billingProvider.refreshStaff();
        await billingProvider.refreshSettings();
      }
    }
  }

  Future<void> _handlePrintBill() async {
    final billingProvider = context.read<BillingProvider>();
    
    final error = billingProvider.validateBill();
    if (error != null) {
      _showToast(error, isError: true);
      return;
    }

    final bill = await billingProvider.saveBill();

    if (mounted) {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => BillPreviewScreen(bill: bill),
          fullscreenDialog: true,
        ),
      );
    }

    _showToast('Bill printed successfully!');
  }

  Future<void> _handleSaveBill() async {
    final billingProvider = context.read<BillingProvider>();
    final error = billingProvider.validateBill();
    if (error != null) {
      _showToast(error, isError: true);
      return;
    }

    await billingProvider.saveBill();
    _showToast('Bill saved successfully!');
  }

  Future<void> _handlePrintOnly() async {
    final billingProvider = context.read<BillingProvider>();
    final error = billingProvider.validateBill();
    if (error != null) {
      _showToast(error, isError: true);
      return;
    }

    final bill = _buildPreviewBill(billingProvider);
    if (mounted) {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => BillPreviewScreen(bill: bill),
          fullscreenDialog: true,
        ),
      );
    }
  }

  Future<void> _handleSaveAndPrint() async {
    final billingProvider = context.read<BillingProvider>();
    final error = billingProvider.validateBill();
    if (error != null) {
      _showToast(error, isError: true);
      return;
    }

    final bill = await billingProvider.saveBill();

    if (mounted) {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => BillPreviewScreen(bill: bill),
          fullscreenDialog: true,
        ),
      );
    }

    _showToast('Bill saved and printed!');
  }

  Bill _buildPreviewBill(BillingProvider billingProvider) {
    final customer = billingProvider.customerHistory ?? (billingProvider.customerName.isEmpty
        ? null
        : Customer(
            id: const Uuid().v4(),
            name: billingProvider.customerName,
            phone: billingProvider.customerPhone,
            totalVisits: 0,
            totalHaircuts: 0,
          ));

    return Bill(
      id: const Uuid().v4(),
      billNumber: billingProvider.currentBillNumber,
      date: DateTime.now(),
      customer: customer,
      items: List.from(billingProvider.cart),
      subtotal: billingProvider.subtotal,
      discount: billingProvider.discount,
      gstEnabled: billingProvider.gstEnabled,
      gstAmount: billingProvider.gstAmount,
      total: billingProvider.grandTotal,
      cashPaid: billingProvider.cashPaid,
      upiPaid: billingProvider.upiPaid,
    );
  }

  @override
  Widget build(BuildContext context) {
    // ensure controllers are initialized with provider values on first build
    final billingProviderInit = Provider.of<BillingProvider>(context, listen: false);
    _prevCash ??= billingProviderInit.cashPaid;
    _prevUpi ??= billingProviderInit.upiPaid;

    // (discount controller initialized in initState)
    return Scaffold(
      backgroundColor: AppTheme.primaryBackground,
      body: Consumer<BillingProvider>(
        builder: (context, billingProvider, child) {
          final now = DateTime.now();
          final dateFormat = DateFormat('dd/MM/yyyy');
          final timeFormat = DateFormat('HH:mm');

          // Sync provider -> controllers when provider changes programmatically
          void _maybeSyncController(TextEditingController controller, FocusNode focusNode,
              double providerValue, double? prevValue) {
            if (providerValue != prevValue) {
              // don't clobber while user is editing - schedule update after build
              if (!focusNode.hasFocus) {
                final text = providerValue == 0 ? '' : _formatForController(providerValue);
                if (controller.text != text) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted && !focusNode.hasFocus) controller.text = text;
                  });
                }
              }
            }
          }

          _maybeSyncController(_cashController, _cashFocusNode, billingProvider.cashPaid, _prevCash);
          _maybeSyncController(_upiController, _upiFocusNode, billingProvider.upiPaid, _prevUpi);

          // Sync discount controller separately to avoid triggering provider updates during build
          if (billingProvider.discount != _prevDiscount) {
            if (!_discountFocusNode.hasFocus) {
              final text = billingProvider.discount == 0 ? '' : _formatForController(billingProvider.discount);
              if (_discountController.text != text) {
                _isUpdatingDiscountController = true;
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted && !_discountFocusNode.hasFocus) {
                    _discountController.text = text;
                  }
                  _isUpdatingDiscountController = false;
                });
              }
            }
          }

          _prevCash = billingProvider.cashPaid;
          _prevUpi = billingProvider.upiPaid;
          _prevDiscount = billingProvider.discount;

          return Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.darkGray,
                      AppTheme.primaryBackground,
                    ],
                  ),
                  border: const Border(
                    bottom: BorderSide(color: AppTheme.cardBorder),
                  ),
                ),
                child: SafeArea(
                  bottom: false,
                  child: Row(
                    children: [
                      // Logo and name
                      Row(
                        children: [
                          Text(
                            billingProvider.settings.logo,
                            style: const TextStyle(fontSize: 24),
                          ),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                billingProvider.settings.name,
                                style: const TextStyle(
                                  color: AppTheme.primaryAccent,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const Text(
                                'Premium Male Grooming',
                                style: TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      
                      const Spacer(),
                      
                      // Date, Time, Bill Number
                      Row(
                        children: [
                          _buildHeaderInfo(
                            Icons.calendar_today,
                            dateFormat.format(now),
                          ),
                          const SizedBox(width: 16),
                          _buildHeaderInfo(
                            Icons.access_time,
                            timeFormat.format(now),
                          ),
                          const SizedBox(width: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.cardBackground,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'Bill #${billingProvider.currentBillNumber}',
                              style: const TextStyle(
                                color: AppTheme.textPrimary,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(width: 16),
                      
                      // Reports button
                      IconButton(
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (context) => const ReportsDialog(),
                          );
                        },
                        icon: const Icon(Icons.bar_chart),
                        color: AppTheme.primaryAccent,
                        tooltip: 'Reports',
                      ),
                      const SizedBox(width: 8),

                      // Admin button
                      IconButton(
                        onPressed: _showAdminLogin,
                        icon: const Icon(Icons.lock_outline),
                        color: AppTheme.primaryAccent,
                        tooltip: 'Admin',
                      ),
                    ],
                  ),
                ),
              ),

              // Main Content
              Expanded(
                child: Row(
                  children: [
                    // Left sidebar - Categories
                    Container(
                      width: 200,
                      decoration: const BoxDecoration(
                        color: AppTheme.darkGray,
                        border: Border(
                          right: BorderSide(color: AppTheme.cardBorder),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.all(12),
                            child: Text(
                              'CATEGORIES',
                              style: TextStyle(
                                color: AppTheme.primaryAccent,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ),
                          Expanded(
                            child: ListView(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              children: billingProvider.categories.map((category) {
                                final isSelected = category == billingProvider.selectedCategory;
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 6),
                                  child: Material(
                                    color: isSelected
                                        ? AppTheme.primaryAccent
                                        : AppTheme.cardBackground,
                                    borderRadius: BorderRadius.circular(8),
                                    child: InkWell(
                                      onTap: () => billingProvider.setSelectedCategory(category),
                                      borderRadius: BorderRadius.circular(8),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 10,
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.content_cut,
                                              size: 14,
                                              color: isSelected
                                                  ? Colors.black
                                                  : AppTheme.textSecondary,
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                category,
                                                style: TextStyle(
                                                  color: isSelected
                                                      ? Colors.black
                                                      : AppTheme.textPrimary,
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Center - Services and Cart
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          // Customer Details
                          CustomCard(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Customer Details',
                                  style: TextStyle(
                                    color: AppTheme.primaryAccent,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: CustomInput(
                                        label: 'Phone Number *',
                                        value: billingProvider.customerPhone,
                                        onChanged: billingProvider.setCustomerPhone,
                                        keyboardType: TextInputType.phone,
                                        maxLength: 10,
                                        prefixIcon: billingProvider.isLoadingCustomer
                                            ? const Padding(
                                                padding: EdgeInsets.all(12),
                                                child: SizedBox(
                                                  width: 16,
                                                  height: 16,
                                                  child: CircularProgressIndicator(
                                                    strokeWidth: 2,
                                                    valueColor: AlwaysStoppedAnimation(
                                                      AppTheme.primaryAccent,
                                                    ),
                                                  ),
                                                ),
                                              )
                                            : const Icon(
                                                Icons.phone,
                                                size: 16,
                                                color: AppTheme.textSecondary,
                                              ),
                                        hint: '10-digit phone',
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Stack(
                                        children: [
                                          CustomInput(
                                            label: 'Customer Name',
                                            value: billingProvider.customerName,
                                            onChanged: billingProvider.setCustomerName,
                                            enabled: !billingProvider.isExistingCustomer,
                                            prefixIcon: const Icon(
                                              Icons.person,
                                              size: 16,
                                              color: AppTheme.textSecondary,
                                            ),
                                            hint: billingProvider.isExistingCustomer
                                                ? 'Auto-filled'
                                                : 'Enter name',
                                          ),
                                          if (!billingProvider.isExistingCustomer &&
                                              billingProvider.customerName.isNotEmpty &&
                                              billingProvider.customerPhone.length == 10)
                                            Positioned(
                                              right: 8,
                                              top: 28,
                                              child: ElevatedButton(
                                                onPressed: () async {
                                                  final error = await billingProvider.saveNewCustomer();
                                                  if (error != null) {
                                                    _showToast(error, isError: true);
                                                  } else {
                                                    _showToast('Customer saved!');
                                                  }
                                                },
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: AppTheme.successColor,
                                                  foregroundColor: Colors.white,
                                                  padding: const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 4,
                                                  ),
                                                  minimumSize: const Size(0, 28),
                                                  textStyle: const TextStyle(fontSize: 10),
                                                ),
                                                child: const Row(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    Icon(Icons.save, size: 12),
                                                    SizedBox(width: 4),
                                                    Text('Save'),
                                                  ],
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                if (billingProvider.customerHistory != null &&
                                    billingProvider.isExistingCustomer) ...[
                                  const SizedBox(height: 12),
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: AppTheme.cardBackground,
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                        color: AppTheme.primaryAccent.withOpacity(0.2),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.trending_up,
                                          size: 12,
                                          color: AppTheme.successColor,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          '${billingProvider.customerHistory!.totalVisits} Visits',
                                          style: const TextStyle(
                                            color: AppTheme.successColor,
                                            fontSize: 10,
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                        const Icon(
                                          Icons.content_cut,
                                          size: 12,
                                          color: AppTheme.primaryAccent,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          '${billingProvider.customerHistory!.totalHaircuts} Haircuts',
                                          style: const TextStyle(
                                            color: AppTheme.primaryAccent,
                                            fontSize: 10,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),

                          const SizedBox(height: 16),

                          // Services Grid
                          Text(
                            billingProvider.selectedCategory,
                            style: const TextStyle(
                              color: AppTheme.primaryAccent,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 12),
                          // Responsive services grid: columns and aspect ratio adapt to available width
                          // Responsive services grid: columns and aspect ratio adapt to available width
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final width = constraints.maxWidth;
                              int crossAxisCount;
                              if (width < 600) {
                                crossAxisCount = 2;
                              } else if (width < 900) {
                                crossAxisCount = 3;
                              } else {
                                crossAxisCount = 4;
                              }

                              final spacing = 8 * (crossAxisCount - 1);
                              final itemWidth = (width - spacing) / crossAxisCount;
                              final desiredHeight = itemWidth * 1.2;
                              final childAspectRatio = itemWidth / desiredHeight;

                              return GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: crossAxisCount,
                                  crossAxisSpacing: 8,
                                  mainAxisSpacing: 8,
                                  childAspectRatio: childAspectRatio,
                                ),
                                itemCount: billingProvider.filteredServices.length,
                                itemBuilder: (context, index) {
                                  final service = billingProvider.filteredServices[index];
                                  return ServiceCard(
                                    service: service,
                                    onTap: () {
                                      billingProvider.addToCart(service);
                                      _showToast('${service.name} added');
                                    },
                                  );
                                },
                              );
                            },
                          ),

                          // Cart Items
                          if (billingProvider.cart.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            const Text(
                              'Selected Services',
                              style: TextStyle(
                                color: AppTheme.primaryAccent,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ...billingProvider.cart.map((item) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: CartItemCard(
                                  item: item,
                                  staff: billingProvider.activeStaff,
                                  onIncrease: () => billingProvider.updateQuantity(item.id, 1),
                                  onDecrease: () => billingProvider.updateQuantity(item.id, -1),
                                  onRemove: () {
                                    billingProvider.removeFromCart(item.id);
                                    _showToast('Service removed');
                                  },
                                  onStaffChanged: (staffId) {
                                    final staff = billingProvider.staff
                                        .firstWhere((s) => s.id == staffId);
                                    billingProvider.updateStaff(item.id, staffId, staff.name);
                                  },
                                ),
                              );
                            }).toList(),
                          ],
                        ],
                      ),
                    ),

                    // Right panel - Bill Summary
                    Container(
                      width: 320,
                      decoration: const BoxDecoration(
                        color: AppTheme.darkGray,
                        border: Border(
                          left: BorderSide(color: AppTheme.cardBorder),
                        ),
                      ),
                      child: Column(
                        children: [
                          Expanded(
                            child: ListView(
                              padding: const EdgeInsets.all(16),
                              children: [
                                const Text(
                                  'Bill Summary',
                                  style: TextStyle(
                                    color: AppTheme.primaryAccent,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 16),

                                // Subtotal
                                _buildSummaryRow(
                                  'Subtotal',
                                  '₹${billingProvider.subtotal.toStringAsFixed(2)}',
                                ),
                                const SizedBox(height: 12),

                                // Discount
                                CustomInput(
                                  label: 'Discount % (Admin Only)',
                                  value: _discountController.text,
                                  controller: _discountController,
                                  onChanged: (_) {},
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                  hint: 'Enter discount %',
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                                  ],
                                ),
                                if (billingProvider.discount > 0) ...[
                                  const SizedBox(height: 8),
                                  _buildSummaryRow(
                                    'Discount (${billingProvider.discount}%)',
                                    '-₹${billingProvider.discountAmount.toStringAsFixed(2)}',
                                    color: AppTheme.errorColor,
                                  ),
                                ],

                                const SizedBox(height: 12),

                                // GST Toggle
                                CustomToggle(
                                  label: 'GST (${billingProvider.settings.gstRate}%)',
                                  value: billingProvider.gstEnabled,
                                  onChanged: (_) => billingProvider.toggleGst(),
                                ),
                                if (billingProvider.gstEnabled) ...[
                                  const SizedBox(height: 8),
                                  _buildSummaryRow(
                                    'GST Amount',
                                    '₹${billingProvider.gstAmount.toStringAsFixed(2)}',
                                  ),
                                ],

                                const SizedBox(height: 16),
                                const Divider(color: AppTheme.cardBorder),
                                const SizedBox(height: 16),

                                // Grand Total
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Grand Total',
                                      style: TextStyle(
                                        color: AppTheme.primaryAccent,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      '₹${billingProvider.grandTotal.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                        color: AppTheme.primaryAccent,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 24),

                                // Payment
                                const Text(
                                  'Split Payment',
                                  style: TextStyle(
                                    color: AppTheme.primaryAccent,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                CustomInput(
                                  label: 'Cash',
                                  value: _cashController.text,
                                  controller: _cashController,
                                  focusNode: _cashFocusNode,
                                  onChanged: (value) {
                                    // provider updated via controller listener too; keep here for safety
                                    final num = double.tryParse(value) ?? 0;
                                    billingProvider.setCashPaid(num);
                                  },
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                  hint: 'Enter cash amount',
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                CustomInput(
                                  label: 'UPI (GPay/PhonePe/Paytm)',
                                  value: _upiController.text,
                                  controller: _upiController,
                                  focusNode: _upiFocusNode,
                                  onChanged: (value) {
                                    final num = double.tryParse(value) ?? 0;
                                    billingProvider.setUpiPaid(num);
                                  },
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                  hint: 'Enter UPI amount',
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                                  ],
                                ),

                                const SizedBox(height: 12),

                                // Payment summary
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: AppTheme.cardBackground,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Column(
                                    children: [
                                      _buildSummaryRow(
                                        'Total Paid',
                                        '₹${billingProvider.totalPaid.toStringAsFixed(2)}',
                                        fontSize: 12,
                                      ),
                                      if (billingProvider.totalPaid > 0) ...[
                                        const SizedBox(height: 4),
                                        if (billingProvider.pendingAmount > 0)
                                          _buildSummaryRow(
                                            'Pending',
                                            '₹${billingProvider.pendingAmount.toStringAsFixed(2)}',
                                            color: AppTheme.errorColor,
                                            fontSize: 12,
                                          ),
                                        if (billingProvider.changeToReturn > 0)
                                          _buildSummaryRow(
                                            'Change to Return',
                                            '₹${billingProvider.changeToReturn.toStringAsFixed(2)}',
                                            color: AppTheme.successColor,
                                            fontSize: 12,
                                          ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Action Buttons: Save, Print, Save & Print
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: const BoxDecoration(
                              border: Border(
                                top: BorderSide(color: AppTheme.cardBorder),
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: CustomButton(
                                    text: 'Save Bill',
                                    onPressed: _handleSaveBill,
                                    icon: const Icon(Icons.save, size: 16),
                                    variant: ButtonVariant.secondary,
                                    size: ButtonSize.lg,
                                    fullWidth: true,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: CustomButton(
                                    text: 'Print Bill',
                                    onPressed: _handlePrintOnly,
                                    icon: const Icon(Icons.print, size: 16),
                                    variant: ButtonVariant.primary,
                                    size: ButtonSize.lg,
                                    fullWidth: true,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: CustomButton(
                                    text: 'Save & Print',
                                    onPressed: _handleSaveAndPrint,
                                    icon: const Icon(Icons.print, size: 16),
                                    variant: ButtonVariant.primary,
                                    size: ButtonSize.lg,
                                    fullWidth: true,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _cashController = TextEditingController();
    _upiController = TextEditingController();
    _cashFocusNode = FocusNode();
    _upiFocusNode = FocusNode();
    _discountController = TextEditingController();
    _discountFocusNode = FocusNode();

    // initialize discount controller from provider value (empty if zero)
    try {
      final billingProv = context.read<BillingProvider>();
      _prevDiscount = billingProv.discount;
      _discountController.text = billingProv.discount == 0 ? '' : _formatForController(billingProv.discount);
    } catch (_) {
      _prevDiscount = 0;
    }

    // listeners will update provider as user types (no forced formatting here)
    _cashController.addListener(() {
      final text = _cashController.text;
      final val = double.tryParse(text) ?? 0;
      if (mounted) {
        final prov = context.read<BillingProvider>();
        if (prov.cashPaid != val) prov.setCashPaid(val);
      }
    });

    _upiController.addListener(() {
      final text = _upiController.text;
      final val = double.tryParse(text) ?? 0;
      if (mounted) {
        final prov = context.read<BillingProvider>();
        if (prov.upiPaid != val) prov.setUpiPaid(val);
      }
    });

    _discountController.addListener(_onDiscountControllerChanged);
  }

  @override
  void dispose() {
    _cashController.dispose();
    _upiController.dispose();
    _cashFocusNode.dispose();
    _upiFocusNode.dispose();
    _discountController.dispose();
    _discountFocusNode.dispose();
    super.dispose();
  }

  Widget _buildHeaderInfo(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 12, color: AppTheme.textSecondary),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 10,
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryRow(String label, String value, {Color? color, double? fontSize}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: color ?? AppTheme.textSecondary,
            fontSize: fontSize ?? 14,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: color ?? AppTheme.textPrimary,
            fontSize: fontSize ?? 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  String _formatForController(double val) {
    if (val == val.roundToDouble()) return val.toInt().toString();
    return val.toString();
  }
}
