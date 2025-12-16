import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/demo_service.dart';
import '../utils/app_colors.dart';

class DemoTimerIndicator extends StatelessWidget {
  const DemoTimerIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: DemoService.instance,
      builder: (context, _) {
        final demoService = DemoService.instance;
        final timeFormat = DateFormat('dd.MM.yyyy HH:mm');
        
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.cardGray.withOpacity(0.9),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            'Демо: ${timeFormat.format(demoService.demoTime)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        );
      },
    );
  }
}
