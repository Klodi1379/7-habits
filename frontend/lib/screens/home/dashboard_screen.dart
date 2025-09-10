import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/controllers.dart';
import '../../utils/constants.dart';
import '../../utils/helpers.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/quick_action_card.dart';
import '../../widgets/habit_progress_card.dart';
import '../habits/habit_detail_screen.dart';
import '../journal/create_reflection_screen.dart';

class DashboardScreen extends StatelessWidget {
  final AuthController _authController = Get.find<AuthController>();
  final HabitsController _habitsController = Get.find<HabitsController>();
  final ReflectionsController _reflectionsController = Get.find<ReflectionsController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppConstants.appName),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.primaryTextColor,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              // TODO: Implement notifications
              AppHelpers.showToast('Notifications coming soon!');
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Section
              _buildWelcomeSection(),
              
              const SizedBox(height: 24),
              
              // Stats Cards
              _buildStatsSection(),
              
              const SizedBox(height: 24),
              
              // Today's Progress
              _buildTodayProgressSection(),
              
              const SizedBox(height: 24),
              
              // Quick Actions
              _buildQuickActionsSection(),
              
              const SizedBox(height: 24),
              
              // Recommended Habits
              _buildRecommendedHabitsSection(),
              
              const SizedBox(height: 24),
              
              // Motivational Quote
              _buildMotivationalSection(),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _refreshData() async {
    await Future.wait([
      _authController.refreshUserData(),
      _habitsController.loadHabits(),
      _reflectionsController.refreshAll(),
    ]);
  }

  Widget _buildWelcomeSection() {
    return Obx(() => Container(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primaryColor,
            AppColors.primaryColor.withOpacity(0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: Colors.white.withOpacity(0.2),
                child: Text(
                  _authController.getUserInitials(),
                  style: AppTextStyles.h3.copyWith(color: Colors.white),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome back,',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                    Text(
                      _authController.getUserDisplayName(),
                      style: AppTextStyles.h3.copyWith(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            _reflectionsController.getMotivationalMessage(),
            style: AppTextStyles.bodyMedium.copyWith(
              color: Colors.white.withOpacity(0.9),
            ),
          ),
        ],
      ),
    ));
  }

  Widget _buildStatsSection() {
    return Obx(() {
      final user = _authController.currentUser;
      final stats = _authController.userStats;
      final streak = _reflectionsController.getCurrentStreak();
      
      return Row(
        children: [
          Expanded(
            child: StatCard(
              title: 'Streak',
              value: '${user?.streakDays ?? streak}',
              subtitle: 'days',
              icon: Icons.local_fire_department,
              color: AppColors.habit1Color,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: StatCard(
              title: 'Points',
              value: '${user?.points ?? 0}',
              subtitle: 'earned',
              icon: Icons.star,
              color: AppColors.accentColor,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: StatCard(
              title: 'Reflections',
              value: '${stats?.totalReflections ?? 0}',
              subtitle: 'total',
              icon: Icons.book,
              color: AppColors.habit3Color,
            ),
          ),
        ],
      );
    });
  }

  Widget _buildTodayProgressSection() {
    return Obx(() {
      final habits = _habitsController.habits;
      final todayReflections = _reflectionsController.todayReflections;
      final completedCount = todayReflections.length;
      final totalCount = habits.length;
      final progress = totalCount > 0 ? completedCount / totalCount : 0.0;

      return Card(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Today\'s Progress',
                    style: AppTextStyles.h4,
                  ),
                  Text(
                    '$completedCount / $totalCount',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: progress,
                backgroundColor: AppColors.mutedTextColor.withOpacity(0.2),
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryColor),
              ),
              const SizedBox(height: 8),
              Text(
                progress == 1.0
                    ? 'Excellent! You\'ve completed all habits today!'
                    : progress > 0.5
                        ? 'Great progress! Keep going!'
                        : 'Start your day with a reflection!',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.secondaryTextColor,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildQuickActionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: AppTextStyles.h4,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: QuickActionCard(
                title: 'Reflect Today',
                subtitle: 'Add a reflection',
                icon: Icons.edit_note,
                color: AppColors.primaryColor,
                onTap: () {
                  final nextHabit = _habitsController.getNextHabitToPractice();
                  if (nextHabit != null) {
                    Get.to(() => CreateReflectionScreen(habit: nextHabit));
                  } else {
                    AppHelpers.showToast('All habits completed for today!');
                  }
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: QuickActionCard(
                title: 'View Habits',
                subtitle: 'Explore all 7 habits',
                icon: Icons.psychology,
                color: AppColors.secondaryColor,
                onTap: () {
                  // Navigate to habits tab or screen
                  // TODO: Implement proper navigation
                  print('Navigate to habits');
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRecommendedHabitsSection() {
    return Obx(() {
      final recommendedHabits = _habitsController.recommendedHabits;
      
      if (recommendedHabits.isEmpty) {
        return const SizedBox.shrink();
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Recommended for You',
            style: AppTextStyles.h4,
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 160,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: recommendedHabits.length,
              itemBuilder: (context, index) {
                final habit = recommendedHabits[index];
                return Container(
                  width: 140,
                  margin: const EdgeInsets.only(right: 12),
                  child: HabitProgressCard(
                    habit: habit,
                    onTap: () {
                      Get.to(() => HabitDetailScreen(habit: habit));
                    },
                  ),
                );
              },
            ),
          ),
        ],
      );
    });
  }

  Widget _buildMotivationalSection() {
    return Obx(() {
      final motivationalMessage = _habitsController.getMotivationalMessage();
      
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        decoration: BoxDecoration(
          color: AppColors.accentColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppConstants.borderRadius),
          border: Border.all(
            color: AppColors.accentColor.withOpacity(0.3),
          ),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.format_quote,
              size: 32,
              color: AppColors.accentColor,
            ),
            const SizedBox(height: 8),
            Text(
              motivationalMessage,
              style: AppTextStyles.bodyMedium.copyWith(
                fontStyle: FontStyle.italic,
                color: AppColors.primaryTextColor,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    });
  }
}
