import 'package:flutter/material.dart';

import '../models/match.dart';
import '../utils/app_colors.dart';
import '../utils/app_text_styles.dart';

class MatchDetailsScreen extends StatelessWidget {
  final Match match;

  const MatchDetailsScreen({super.key, required this.match});

  List<Match> _getMatchHistory() {
    if (match.player1Name == null || match.player2Name == null) {
      return [];
    }

    return [
      Match(
        id: 'prev1',
        tournamentId: 'prev_tournament_1',
        startTime: DateTime.now().subtract(const Duration(days: 30)),
        endTime: DateTime.now()
            .subtract(const Duration(days: 30))
            .add(const Duration(hours: 1, minutes: 30)),
        player1Name: match.player1Name,
        player2Name: match.player2Name,
        player1Score: '6',
        player2Score: '3',
        isCompleted: true,
        courtNumber: 2,
      ),
      Match(
        id: 'prev2',
        tournamentId: 'prev_tournament_2',
        startTime: DateTime.now().subtract(const Duration(days: 60)),
        endTime: DateTime.now()
            .subtract(const Duration(days: 60))
            .add(const Duration(hours: 1, minutes: 30)),
        player1Name: match.player1Name,
        player2Name: match.player2Name,
        player1Score: '4',
        player2Score: '6',
        isCompleted: true,
        courtNumber: 4,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final matchHistory = _getMatchHistory();
    final hasHistory = matchHistory.isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.darkGreen,
      appBar: AppBar(
        backgroundColor: AppColors.darkGreen,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Детали матча',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.cardGray,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (match.isCompleted)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.primaryGreen.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Завершен',
                        style: TextStyle(
                          color: AppColors.primaryGreen,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.orange.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Предстоящий',
                        style: TextStyle(
                          color: AppColors.orange,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                  const SizedBox(height: 20),

                  if (match.player1Name != null ||
                      match.player2Name != null) ...[
                    _buildPlayerRow(
                      name: match.player1Name ?? 'Игрок 1',
                      rating: match.player1Rating,
                      score: match.player1Score,
                      isWinner: match.isCompleted &&
                          match.player1Score != null &&
                          match.player2Score != null &&
                          int.tryParse(match.player1Score!) != null &&
                          int.tryParse(match.player2Score!) != null &&
                          int.parse(match.player1Score!) >
                              int.parse(match.player2Score!),
                    ),
                    const SizedBox(height: 16),
                    const Divider(color: Colors.white24, height: 1),
                    const SizedBox(height: 16),
                    _buildPlayerRow(
                      name: match.player2Name ?? 'Игрок 2',
                      rating: match.player2Rating,
                      score: match.player2Score,
                      isWinner: match.isCompleted &&
                          match.player1Score != null &&
                          match.player2Score != null &&
                          int.tryParse(match.player1Score!) != null &&
                          int.tryParse(match.player2Score!) != null &&
                          int.parse(match.player2Score!) >
                              int.parse(match.player1Score!),
                    ),
                  ] else ...[
                    const Text(
                      'Участники будут определены',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),

                  _buildInfoRow(
                    icon: Icons.access_time,
                    label: 'Время',
                    value:
                        '${_formatTime(match.startTime)} - ${_formatTime(match.endTime)}',
                  ),

                  if (match.courtNumber != null) ...[
                    const SizedBox(height: 12),
                    _buildInfoRow(
                      icon: Icons.sports_tennis,
                      label: 'Корт',
                      value: 'Корт ${match.courtNumber}',
                    ),
                  ],

                  const SizedBox(height: 12),
                  _buildInfoRow(
                    icon: Icons.calendar_today,
                    label: 'Дата',
                    value: _formatDate(match.startTime),
                  ),
                ],
              ),
            ),

            if (hasHistory) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'История встреч',
                  style: AppTextStyles.headline.copyWith(
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ...matchHistory
                  .map((historyMatch) => _buildHistoryMatchCard(historyMatch)),
              const SizedBox(height: 16),
            ],

            if (match.nextMatch != null) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Следующий матч',
                  style: AppTextStyles.headline.copyWith(
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.cardGray,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (match.nextMatch!.player1Name != null &&
                        match.nextMatch!.player2Name != null) ...[
                      Text(
                        '${match.nextMatch!.player1Name} vs ${match.nextMatch!.player2Name}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    _buildInfoRow(
                      icon: Icons.access_time,
                      label: 'Время',
                      value:
                          '${_formatTime(match.nextMatch!.startTime)} - ${_formatTime(match.nextMatch!.endTime)}',
                    ),
                    if (match.nextMatch!.courtNumber != null) ...[
                      const SizedBox(height: 12),
                      _buildInfoRow(
                        icon: Icons.sports_tennis,
                        label: 'Корт',
                        value: 'Корт ${match.nextMatch!.courtNumber}',
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPlayerRow({
    required String name,
    double? rating,
    String? score,
    bool isWinner = false,
  }) {
    return Row(
      children: [
        if (isWinner)
          Container(
            margin: const EdgeInsets.only(right: 12),
            child: const Icon(
              Icons.emoji_events,
              color: AppColors.orange,
              size: 24,
            ),
          )
        else
          const SizedBox(width: 36),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (rating != null) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primaryGreen.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        rating.toStringAsFixed(1),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),

        if (score != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isWinner
                  ? AppColors.primaryGreen
                  : Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              score,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          color: Colors.white70,
          size: 20,
        ),
        const SizedBox(width: 12),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 14,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildHistoryMatchCard(Match historyMatch) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardGray,
        borderRadius: BorderRadius.circular(12),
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
                    if (historyMatch.player1Name != null &&
                        historyMatch.player2Name != null)
                      Text(
                        '${historyMatch.player1Name} vs ${historyMatch.player2Name}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_today,
                          color: Colors.white70,
                          size: 14,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _formatDate(historyMatch.startTime),
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                        if (historyMatch.courtNumber != null) ...[
                          const SizedBox(width: 12),
                          const Icon(
                            Icons.sports_tennis,
                            color: Colors.white70,
                            size: 14,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Корт ${historyMatch.courtNumber}',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              if (historyMatch.player1Score != null &&
                  historyMatch.player2Score != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primaryGreen,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    historyMatch.scoreDisplay,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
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
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}
