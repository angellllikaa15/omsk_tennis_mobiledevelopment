import 'dart:async';

import 'package:flutter/material.dart';

import '../services/demo_service.dart';
import '../utils/app_colors.dart';
import '../utils/app_text_styles.dart';
import '../widgets/demo_timer_indicator.dart';
import '../widgets/tournament_card.dart';
import 'profile_screen.dart';
import 'tournament_application_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    DemoService.instance.addListener(_onDemoServiceChanged);
  }

  @override
  void dispose() {
    DemoService.instance.removeListener(_onDemoServiceChanged);
    _timer?.cancel();
    super.dispose();
  }

  void _onDemoServiceChanged() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final demoService = DemoService.instance;
    final tournament = demoService.tournament;
    final application = demoService.application;

    return Scaffold(
      backgroundColor: AppColors.darkGreen,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: const Text(
                'Добро пожаловать!',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                  ),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.backgroundGray,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Демонстрация функционала',
                                    style: AppTextStyles.headline,
                                  ),
                                ),
                                DemoTimerIndicator(),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              demoService.stageDescription,
                              style: AppTextStyles.bodyLight,
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: demoService.canGoPrevious
                                        ? () {
                                            demoService.previousStage();
                                          }
                                        : null,
                                    icon: const Icon(Icons.arrow_back),
                                    label: const Text('Назад'),
                                    style: OutlinedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 12),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: demoService.canGoNext
                                        ? () {
                                            demoService.nextStage();
                                          }
                                        : null,
                                    icon: const Icon(Icons.arrow_forward),
                                    label: const Text('Вперед'),
                                    style: ElevatedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 12),
                                      backgroundColor: AppColors.primaryGreen,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Text(
                                  'Этап ${demoService.currentStage.index + 1} из ${DemoStage.values.length}',
                                  style: AppTextStyles.caption,
                                ),
                                const Spacer(),
                                ...DemoStage.values
                                    .asMap()
                                    .entries
                                    .map((entry) {
                                  final index = entry.key;
                                  final isActive =
                                      index == demoService.currentStage.index;
                                  return Container(
                                    margin: const EdgeInsets.only(left: 4),
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: isActive
                                          ? AppColors.primaryGreen
                                          : AppColors.textLight
                                              .withOpacity(0.3),
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (tournament != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: TournamentCard(
                            tournament: tournament,
                            application: application,
                            onTap: () {
                              if (demoService.currentStage ==
                                      DemoStage.initial ||
                                  demoService.currentStage ==
                                      DemoStage.waitingConfirmation) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const TournamentApplicationScreen(),
                                  ),
                                );
                              }
                            },
                          ),
                        ),
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 1.0,
                        children: [
                          _buildFeatureCard(
                            title: 'Бронь кортов',
                            icon: Icons.grid_view,
                            onTap: () {},
                          ),
                          _buildFeatureCard(
                            title: 'Поиск матчей',
                            icon: Icons.sports_tennis,
                            onTap: () {},
                          ),
                          _buildFeatureCard(
                            title: 'Тренировки',
                            icon: Icons.school,
                            onTap: () {},
                          ),
                          _buildFeatureCard(
                            title: 'Турниры',
                            icon: Icons.emoji_events,
                            onTap: () {},
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });

          if (index == 3) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const ProfileScreen(),
              ),
            ).then((_) {
              setState(() {
                _currentIndex = 0;
              });
            });
          }
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.darkGreen,
        unselectedItemColor: AppColors.textLight,
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
        unselectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.normal,
          fontSize: 12,
        ),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Главная',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people),
            label: 'Комьюнити',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications_outlined),
            label: 'Уведомления',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Профиль',
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCard({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: AppColors.backgroundGray,
                ),
              ),
            ),
            Positioned(
              bottom: 16,
              left: 0,
              right: 0,
              child: Column(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.cardGray.withOpacity(0.8),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.textDark,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
