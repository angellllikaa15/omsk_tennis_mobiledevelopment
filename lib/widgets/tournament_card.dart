import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/application.dart';
import '../models/tournament.dart';
import '../services/demo_service.dart';
import '../utils/app_colors.dart';
import '../utils/app_text_styles.dart';
import 'confirmation_dialog.dart';
import 'match_card.dart';

class TournamentCard extends StatelessWidget {
  final Tournament tournament;
  final TournamentApplication? application;
  final VoidCallback? onTap;

  const TournamentCard({
    super.key,
    required this.tournament,
    this.application,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final demoService = DemoService.instance;
    final hoursUntilTournament =
        tournament.date.difference(demoService.demoTime).inHours;
    final showConfirmationDialog = hoursUntilTournament <= 24 &&
        hoursUntilTournament > 1 &&
        demoService.currentStage != DemoStage.accepted1h &&
        demoService.currentStage != DemoStage.accepted3h &&
        application?.status == ApplicationStatus.accepted;
    final isInitialStage = demoService.currentStage == DemoStage.initial;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (application != null &&
            application!.status != ApplicationStatus.accepted)
          _buildApplicationStatusCard(context),

        GestureDetector(
          onTap: onTap,
          child: Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.cardGray,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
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
                          const SizedBox(height: 8),
                          Text(
                            _formatDate(tournament.date),
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (onTap != null && !isInitialStage)
                      const Icon(
                        Icons.arrow_forward_ios,
                        color: Colors.white,
                        size: 20,
                      ),
                  ],
                ),

                if (tournament.currentMatch != null ||
                    tournament.nextMatch != null) ...[
                  const SizedBox(height: 20),
                  if (tournament.currentStage != null) _buildStageInfo(),
                  if (tournament.courtNumber != null) _buildCourtInfo(),
                  if (tournament.currentMatch != null) ...[
                    const SizedBox(height: 12),
                    MatchCard(match: tournament.currentMatch!),
                  ],
                  if (tournament.nextMatch != null) ...[
                    const SizedBox(height: 12),
                    const Text(
                      'Следующий матч:',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    MatchCard(match: tournament.nextMatch!),
                  ],
                ],
              ],
            ),
          ),
        ),

        if (isInitialStage && application == null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onTap,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: AppColors.primaryGreen,
                ),
                child: const Text(
                  'Отправить заявку',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),

        if (showConfirmationDialog)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ConfirmationDialog(
              tournament: tournament,
              onConfirm: () {
                demoService.confirmParticipation();
              },
              onDecline: () {},
            ),
          ),

        if (application != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextButton.icon(
              onPressed: () async {
                try {
                  final telegramUri =
                      Uri.parse('tg://resolve?domain=support');
                  final webUri = Uri.parse('https://t.me/support');

                  if (await canLaunchUrl(telegramUri)) {
                    await launchUrl(telegramUri,
                        mode: LaunchMode.externalApplication);
                  } else if (await canLaunchUrl(webUri)) {
                    await launchUrl(webUri,
                        mode: LaunchMode.externalApplication);
                  } else {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                              'Не удалось открыть ссылку. Установите Telegram или используйте браузер.'),
                        ),
                      );
                    }
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Ошибка: $e'),
                      ),
                    );
                  }
                }
              },
              icon: const Icon(Icons.support_agent,
                  color: AppColors.primaryGreen),
              label: const Text(
                'Связаться с поддержкой',
                style: AppTextStyles.button,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildApplicationStatusCard(BuildContext context) {
    String statusText;
    Color statusColor;

    switch (application!.status) {
      case ApplicationStatus.pending:
        statusText = 'Ожидает подтверждения';
        statusColor = AppColors.orange;
        break;
      case ApplicationStatus.paid:
        statusText = 'Оплачено, ожидает подтверждения';
        statusColor = AppColors.primaryGreen;
        break;
      case ApplicationStatus.accepted:
        statusText = 'Заявка принята';
        statusColor = AppColors.primaryGreen;
        break;
      default:
        statusText = 'Статус неизвестен';
        statusColor = AppColors.textLight;
    }

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundGray,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: statusColor.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: statusColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              statusText,
              style: AppTextStyles.body,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStageInfo() {
    String stageText;
    switch (tournament.currentStage!) {
      case TournamentStage.group:
        stageText = 'Групповой этап';
        break;
      case TournamentStage.quarterfinal:
        stageText = 'Четвертьфинал';
        break;
      case TournamentStage.semifinal:
        stageText = 'Полуфинал';
        break;
      case TournamentStage.final_:
        stageText = 'Финал';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.orange.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        stageText,
        style: const TextStyle(
          color: AppColors.orange,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildCourtInfo() {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          const Icon(Icons.sports_tennis, color: Colors.white70, size: 16),
          const SizedBox(width: 8),
          Text(
            'Корт ${tournament.courtNumber}',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      'января',
      'февраля',
      'марта',
      'апреля',
      'мая',
      'июня',
      'июля',
      'августа',
      'сентября',
      'октября',
      'ноября',
      'декабря'
    ];
    return '${date.day} ${months[date.month - 1]}, ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}
