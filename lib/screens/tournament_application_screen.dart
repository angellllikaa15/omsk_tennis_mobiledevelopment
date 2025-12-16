import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/demo_service.dart';
import '../utils/app_colors.dart';
import '../utils/app_text_styles.dart';
import 'payment_confirmation_screen.dart';

class TournamentApplicationScreen extends StatefulWidget {
  const TournamentApplicationScreen({super.key});

  @override
  State<TournamentApplicationScreen> createState() =>
      _TournamentApplicationScreenState();
}

class _TournamentApplicationScreenState
    extends State<TournamentApplicationScreen> {
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final demoService = DemoService.instance;
    final tournament = demoService.tournament;

    if (tournament == null) {
      return const Scaffold(
        body: Center(child: Text('Турнир не найден')),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Заявка на турнир',
          style: AppTextStyles.title,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.cardGray,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tournament.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Стоимость участия: ${tournament.price.toStringAsFixed(0)} ₽',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.orange.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline,
                      color: AppColors.orange,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Оплатите участие и дождитесь подтверждения от организатора. Статус можно будет увидеть на главной странице.',
                        style: AppTextStyles.bodyLight.copyWith(
                          color: AppColors.textDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              if (tournament.isPaid) ...[
                const Text(
                  'Способ оплаты',
                  style: AppTextStyles.headline,
                ),
                const SizedBox(height: 12),

                if (tournament.paymentDetails != null) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.backgroundGray,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            tournament.paymentDetails!,
                            style: AppTextStyles.body,
                          ),
                        ),
                        const SizedBox(width: 12),
                        IconButton(
                          icon: const Icon(Icons.copy,
                              color: AppColors.primaryGreen),
                          onPressed: () {
                            Clipboard.setData(ClipboardData(
                                text: tournament.paymentDetails!));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Реквизиты скопированы'),
                                backgroundColor: AppColors.primaryGreen,
                                duration: Duration(seconds: 2),
                              ),
                            );
                          },
                          tooltip: 'Скопировать реквизиты',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                if (tournament.hasPaymentLink)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        final uri = Uri.parse(tournament.paymentLink!);
                        if (await canLaunchUrl(uri)) {
                          await launchUrl(uri,
                              mode: LaunchMode.externalApplication);
                        }

                        if (context.mounted) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const PaymentConfirmationScreen(),
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: AppColors.primaryGreen,
                      ),
                      child: const Text(
                        'Оплатить',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  )
                else if (tournament.paymentDetails != null)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.backgroundGray,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Реквизиты для оплаты:',
                              style: AppTextStyles.body.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.copy,
                                  color: AppColors.primaryGreen),
                              onPressed: () {
                                Clipboard.setData(ClipboardData(
                                    text: tournament.paymentDetails!));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Реквизиты скопированы'),
                                    backgroundColor: AppColors.primaryGreen,
                                    duration: Duration(seconds: 2),
                                  ),
                                );
                              },
                              tooltip: 'Скопировать реквизиты',
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          tournament.paymentDetails!,
                          style: AppTextStyles.bodyLight,
                        ),
                      ],
                    ),
                  ),
              ],

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
