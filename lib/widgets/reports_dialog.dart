import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/admin_provider.dart';
import '../models/bill.dart';
import '../models/expense.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_input.dart';

class ReportsDialog extends StatefulWidget {
  const ReportsDialog({Key? key}) : super(key: key);

  @override
  State<ReportsDialog> createState() => _ReportsDialogState();
}

class _ReportsDialogState extends State<ReportsDialog> {
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = true;
  List<Bill> _bills = [];
  List<Expense> _expenses = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final adminProvider = context.read<AdminProvider>();
    final allBills = await adminProvider.getBills();
    final allExpenses = await adminProvider.getExpenses();

    // filter by date
    _bills = allBills.where((b) => 
      b.date.year == _selectedDate.year &&
      b.date.month == _selectedDate.month &&
      b.date.day == _selectedDate.day
    ).toList();
    
    _expenses = allExpenses.where((e) => 
      e.date.year == _selectedDate.year &&
      e.date.month == _selectedDate.month &&
      e.date.day == _selectedDate.day
    ).toList();

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  void _changeDate(int days) {
    setState(() {
      _selectedDate = _selectedDate.add(Duration(days: days));
    });
    _loadData();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppTheme.primaryAccent,
              onPrimary: Colors.black,
              surface: AppTheme.cardBackground,
              onSurface: AppTheme.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (date != null) {
      setState(() => _selectedDate = date);
      _loadData();
    }
  }

  void _showAddExpenseDialog() {
    final descController = TextEditingController();
    final amountController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.cardBackground,
        title: const Text('Add Expense', style: TextStyle(color: AppTheme.textPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomInput(
              label: 'Description',
              value: '',
              controller: descController,
              onChanged: (_) {},
              hint: 'e.g. Electricity Bill',
            ),
            const SizedBox(height: 12),
            CustomInput(
              label: 'Amount (₹)',
              value: '',
              controller: amountController,
              onChanged: (_) {},
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              hint: '0.00',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryAccent),
            onPressed: () async {
              final amount = double.tryParse(amountController.text) ?? 0;
              if (descController.text.isNotEmpty && amount > 0) {
                final expense = Expense(
                  description: descController.text,
                  amount: amount,
                  date: _selectedDate,
                );
                await context.read<AdminProvider>().addExpense(expense);
                if (mounted) {
                  Navigator.pop(context);
                  _loadData();
                }
              }
            },
            child: const Text('Add', style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Dialog(
        backgroundColor: Colors.transparent,
        child: Center(
          child: CircularProgressIndicator(color: AppTheme.primaryAccent),
        ),
      );
    }

    double totalRevenue = _bills.fold(0, (sum, bill) => sum + bill.total);
    double totalExpenses = _expenses.fold(0, (sum, exp) => sum + exp.amount);
    double netProfit = totalRevenue - totalExpenses;

    Map<String, double> workerProfits = {};
    for (var bill in _bills) {
      for (var item in bill.items) {
        if (item.staffName.isNotEmpty) {
          workerProfits[item.staffName] = (workerProfits[item.staffName] ?? 0) + item.total;
        }
      }
    }

    return Dialog(
      backgroundColor: AppTheme.primaryBackground,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        width: 600,
        height: 700,
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Daily Reports',
                  style: TextStyle(
                    color: AppTheme.primaryAccent,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: AppTheme.textSecondary),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left, color: AppTheme.primaryAccent),
                  onPressed: () => _changeDate(-1),
                ),
                InkWell(
                  onTap: _pickDate,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppTheme.cardBackground,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppTheme.cardBorder),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today, size: 16, color: AppTheme.textSecondary),
                        const SizedBox(width: 8),
                        Text(
                          DateFormat('EEEE, MMM d, yyyy').format(_selectedDate),
                          style: const TextStyle(color: AppTheme.textPrimary, fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right, color: AppTheme.primaryAccent),
                  onPressed: () => _changeDate(1),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Expanded(
              child: ListView(
                children: [
                  Row(
                    children: [
                      Expanded(child: _buildSummaryCard('Revenue', totalRevenue, AppTheme.successColor)),
                      const SizedBox(width: 16),
                      Expanded(child: _buildSummaryCard('Expenses', totalExpenses, AppTheme.errorColor)),
                      const SizedBox(width: 16),
                      Expanded(child: _buildSummaryCard('Net Profit', netProfit, netProfit >= 0 ? AppTheme.primaryAccent : AppTheme.errorColor)),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Worker Earnings (Revenue generated)',
                    style: TextStyle(color: AppTheme.textSecondary, fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  if (workerProfits.isEmpty)
                    const Text('No earnings recorded for this day', style: TextStyle(color: AppTheme.textSecondary))
                  else
                    ...workerProfits.entries.map((e) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.cardBackground,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.person, color: AppTheme.primaryAccent, size: 20),
                              const SizedBox(width: 8),
                              Text(e.key, style: const TextStyle(color: AppTheme.textPrimary, fontSize: 16)),
                            ],
                          ),
                          Text('₹${e.value.toStringAsFixed(2)}', style: const TextStyle(color: AppTheme.successColor, fontSize: 16, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    )),
                  
                  const SizedBox(height: 24),
                  Row(
                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
                     children: [
                       const Text(
                         'Expenses Details',
                         style: TextStyle(color: AppTheme.textSecondary, fontSize: 16, fontWeight: FontWeight.w600),
                       ),
                       TextButton.icon(
                         icon: const Icon(Icons.add, color: AppTheme.primaryAccent, size: 18),
                         label: const Text('Add Expense', style: TextStyle(color: AppTheme.primaryAccent)),
                         onPressed: _showAddExpenseDialog,
                       ),
                     ],
                   ),
                   const SizedBox(height: 8),
                   if (_expenses.isEmpty)
                     const Text('No expenses recorded for this day', style: TextStyle(color: AppTheme.textSecondary))
                   else
                     ..._expenses.map((e) => Container(
                       margin: const EdgeInsets.only(bottom: 8),
                       padding: const EdgeInsets.all(12),
                       decoration: BoxDecoration(
                         color: AppTheme.cardBackground,
                         borderRadius: BorderRadius.circular(8),
                       ),
                       child: Row(
                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
                         children: [
                           Text(e.description, style: const TextStyle(color: AppTheme.textPrimary, fontSize: 16)),
                           Text('-₹${e.amount.toStringAsFixed(2)}', style: const TextStyle(color: AppTheme.errorColor, fontSize: 16, fontWeight: FontWeight.bold)),
                         ],
                       ),
                     )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(String title, double amount, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
          const SizedBox(height: 8),
          Text(
            '₹${amount.toStringAsFixed(2)}',
            style: TextStyle(color: color, fontSize: 24, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
