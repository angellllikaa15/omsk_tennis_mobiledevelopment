import 'package:flutter/material.dart';
import '../models/tournament.dart';
import '../utils/app_colors.dart';
import '../utils/app_text_styles.dart';

class ConfirmationDialog extends StatelessWidget {
  final Tournament tournament;
  final VoidCallback onConfirm;
  final VoidCallback onDecline;

  const ConfirmationDialog({
    super.key,
    required this.tournament,
    required this.onConfirm,
    required this.onDecline,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Подтвердите участие',
            style: AppTextStyles.headline,
          ),
          const SizedBox(height: 12),
          const Text(
            'До начала турнира осталось менее 24 часов. Подтвердите или отклоните участие.',
            style: AppTextStyles.bodyLight,
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onDecline,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: const BorderSide(color: AppColors.textLight),
                  ),
                  child: const Text(
                    'Отклонить',
                    style: TextStyle(color: AppColors.textDark),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: onConfirm,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    backgroundColor: AppColors.primaryGreen,
                  ),
                  child: const Text(
                    'Подтвердить',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

