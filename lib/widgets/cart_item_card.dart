import 'package:flutter/material.dart';
import '../models/cart_item.dart';
import '../models/staff.dart';
import '../theme/app_theme.dart';
import 'custom_card.dart';
import 'custom_select.dart';

class CartItemCard extends StatelessWidget {
  final CartItem item;
  final List<Staff> staff;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;
  final VoidCallback onRemove;
  final ValueChanged<String> onStaffChanged;

  const CartItemCard({
    Key? key,
    required this.item,
    required this.staff,
    required this.onIncrease,
    required this.onDecrease,
    required this.onRemove,
    required this.onStaffChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Service name and price
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.serviceName,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '₹${item.price.toStringAsFixed(0)} × ${item.quantity}',
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              
              // Quantity controls
              Row(
                children: [
                  IconButton(
                    onPressed: onDecrease,
                    icon: const Icon(Icons.remove, size: 14),
                    style: IconButton.styleFrom(
                      backgroundColor: AppTheme.cardBackground,
                      foregroundColor: AppTheme.textPrimary,
                      minimumSize: const Size(32, 32),
                      padding: EdgeInsets.zero,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${item.quantity}',
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: onIncrease,
                    icon: const Icon(Icons.add, size: 14),
                    style: IconButton.styleFrom(
                      backgroundColor: AppTheme.cardBackground,
                      foregroundColor: AppTheme.textPrimary,
                      minimumSize: const Size(32, 32),
                      padding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
            ],
          ),
          
          const SizedBox(height: 8),
          
          // Staff selection and remove button
          Row(
            children: [
              Expanded(
                child: CustomSelect(
                  value: item.staffId,
                  items: staff
                      .map((s) => DropdownMenuItem(
                            value: s.id,
                            child: Text(s.name),
                          ))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      onStaffChanged(value);
                    }
                  },
                  hint: 'Select Staff *',
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: onRemove,
                icon: const Icon(Icons.delete_outline, size: 18),
                style: IconButton.styleFrom(
                  backgroundColor: AppTheme.errorColor.withOpacity(0.2),
                  foregroundColor: AppTheme.errorColor,
                  minimumSize: const Size(40, 40),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
