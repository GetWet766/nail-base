import 'package:flutter/material.dart';
import '../../../../core/utils/helpers.dart';

class AppointmentPricingSection extends StatelessWidget {
  final TextEditingController priceController;
  final TextEditingController discountValueController;
  final String discountType;
  final double finalPrice;
  final ValueSetter<String> onDiscountTypeChanged;
  final VoidCallback onChanged;

  const AppointmentPricingSection({
    super.key,
    required this.priceController,
    required this.discountValueController,
    required this.discountType,
    required this.finalPrice,
    required this.onDiscountTypeChanged,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final basePrice = double.tryParse(priceController.text) ?? 0.0;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Стоимость и скидка',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: priceController,
              decoration: const InputDecoration(
                labelText: 'Базовая стоимость (₽)',
                prefixIcon: Icon(Icons.payment),
              ),
              keyboardType: TextInputType.number,
              validator: (v) {
                if (v == null || v.isEmpty) return 'Укажите стоимость';
                if (double.tryParse(v) == null) return 'Некорректно';
                return null;
              },
              onChanged: (_) => onChanged(),
            ),
            const SizedBox(height: 16),
            const Text(
              'Тип скидки',
              style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: _buildDiscountTypeButton(context, 'percent', '% Скидка')),
                const SizedBox(width: 8),
                Expanded(child: _buildDiscountTypeButton(context, 'ruble', '₽ Скидка')),
                const SizedBox(width: 8),
                Expanded(child: _buildDiscountTypeButton(context, 'finalPrice', 'Итоговая')),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: discountValueController,
              decoration: InputDecoration(
                labelText: discountType == 'percent'
                    ? 'Процент скидки (%)'
                    : discountType == 'ruble'
                        ? 'Скидка в рублях (₽)'
                        : 'Итоговая стоимость (₽)',
                prefixIcon: const Icon(Icons.card_giftcard),
                suffixText: discountType == 'percent' ? '%' : '₽',
              ),
              keyboardType: TextInputType.number,
              validator: (v) {
                if (v == null || v.isEmpty) return 'Укажите значение';
                final numVal = double.tryParse(v);
                if (numVal == null || numVal < 0) return 'Некорректно';
                if (discountType == 'percent' && numVal > 100) return 'Скидка не может быть > 100%';
                if (discountType == 'finalPrice' && numVal > basePrice) return 'Цена не может превышать базовую';
                if (discountType == 'ruble' && numVal > basePrice) return 'Скидка не может превышать стоимость';
                return null;
              },
              onChanged: (_) => onChanged(),
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Итого к оплате:',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
                Text(
                  AppHelpers.formatCurrency(finalPrice),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDiscountTypeButton(BuildContext context, String value, String label) {
    final isSelected = discountType == value;
    final activeColor = Theme.of(context).colorScheme.primary;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: () => onDiscountTypeChanged(value),
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected 
            ? activeColor.withOpacity(0.12)
            : (isDark ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.02)),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? activeColor : (isDark ? Colors.white10 : Colors.black12),
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? activeColor : Colors.grey,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}
