import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../models/models.dart';
import '../../controllers/controllers.dart';
import '../../utils/constants.dart';
import '../../utils/helpers.dart';
import '../journal/create_reflection_screen.dart';

class HabitDetailScreen extends StatelessWidget {
  final Habit habit;

  const HabitDetailScreen({
    Key? key,
    required this.habit,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final habitColor = AppColors.getHabitColor(habit.order);
    final reflectionsController = Get.find<ReflectionsController>();

    return Scaffold(
      appBar: AppBar(
        title: Text('Habit ${habit.order}'),
        backgroundColor: habitColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppConstants.defaultPadding),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    habitColor,
                    habitColor.withOpacity(0.8),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Column(
                children: [
                  // Habit Icon
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(
                      AppHelpers.getHabitIcon(habit.icon),
                      size: 48,
                      color: Colors.white,
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Habit Name
                  Text(
                    habit.name,
                    style: AppTextStyles.h2.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  
                  const SizedBox(height: 8),
                  
                  // Level and Progress
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          'Level ${habit.currentLevel} - ${habit.levelDisplay}',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            // Content Section
            Padding(
              padding: const EdgeInsets.all(AppConstants.defaultPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Description
                  _buildSection(
                    'About This Habit',
                    habit.description,
                    Icons.info_outline,
                    habitColor,
                  ),
                  
                  // Quote (if available)
                  if (habit.quote != null && habit.quote!.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    _buildQuoteSection(habit.quote!, habitColor),
                  ],
                  
                  // Tips
                  if (habit.tips.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    _buildTipsSection(habit.tips, habitColor),
                  ],
                  
                  // Progress Section
                  const SizedBox(height: 24),
                  _buildProgressSection(habit, habitColor),
                  
                  // Today's Status
                  const SizedBox(height: 24),
                  _buildTodayStatusSection(habit, reflectionsController, habitColor),
                  
                  const SizedBox(height: 80), // Space for FAB
                ],
              ),
            ),
          ],
        ),
      ),
      
      // Floating Action Button
      floatingActionButton: Obx(() {
        final hasReflectionToday = reflectionsController.hasReflectionForHabitAndDate(
          habit.id,
          DateTime.now(),
        );
        
        return FloatingActionButton.extended(
          onPressed: () {
            Get.to(() => CreateReflectionScreen(habit: habit));
          },
          icon: Icon(hasReflectionToday ? Icons.edit : Icons.add),
          label: Text(hasReflectionToday ? 'Edit Reflection' : 'Reflect Today'),
          backgroundColor: habitColor,
        );
      }),
    );
  }

  Widget _buildSection(String title, String content, IconData icon, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Text(
              title,
              style: AppTextStyles.h4.copyWith(color: color),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          content,
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.primaryTextColor,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildQuoteSection(String quote, Color color) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.format_quote,
            color: color,
            size: 32,
          ),
          const SizedBox(height: 12),
          Text(
            quote,
            style: AppTextStyles.quote.copyWith(
              color: AppColors.primaryTextColor,
              fontSize: 16,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildTipsSection(List<String> tips, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.lightbulb_outline, color: color, size: 20),
            const SizedBox(width: 8),
            Text(
              'Practical Tips',
              style: AppTextStyles.h4.copyWith(color: color),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...tips.asMap().entries.map((entry) {
          final index = entry.key;
          final tip = entry.value;
          
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: color.withOpacity(0.3)),
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: AppTextStyles.caption.copyWith(
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    tip,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.primaryTextColor,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ],
    );
  }

  Widget _buildProgressSection(Habit habit, Color color) {
    final progress = habit.userProgress?.progressPercentage ?? 0.0;
    final totalReflections = habit.totalReflections;
    final level = habit.currentLevel;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.trending_up, color: color, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Your Progress',
                  style: AppTextStyles.h4.copyWith(color: color),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Progress bar
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Level $level - ${AppHelpers.getLevelText(level)}',
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${(progress * 100).toInt()}%',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: progress,
                  backgroundColor: AppColors.mutedTextColor.withOpacity(0.2),
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Stats
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    'Total Reflections',
                    '$totalReflections',
                    Icons.book,
                    color,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildStatItem(
                    'Current Level',
                    '$level',
                    Icons.star,
                    color,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTextStyles.h3.copyWith(color: color),
        ),
        Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: AppColors.secondaryTextColor,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildTodayStatusSection(
    Habit habit,
    ReflectionsController reflectionsController,
    Color color,
  ) {
    return Obx(() {
      final hasReflectionToday = reflectionsController.hasReflectionForHabitAndDate(
        habit.id,
        DateTime.now(),
      );
      
      final todayReflection = reflectionsController.getReflectionForHabitAndDate(
        habit.id,
        DateTime.now(),
      );

      return Card(
        color: hasReflectionToday 
            ? AppColors.successColor.withOpacity(0.1)
            : AppColors.warningColor.withOpacity(0.1),
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    hasReflectionToday ? Icons.check_circle : Icons.pending,
                    color: hasReflectionToday ? AppColors.successColor : AppColors.warningColor,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Today\'s Status',
                    style: AppTextStyles.h4.copyWith(
                      color: hasReflectionToday ? AppColors.successColor : AppColors.warningColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              
              if (hasReflectionToday && todayReflection != null) ...[
                Text(
                  'You\'ve reflected on this habit today! 🎉',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.successColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      'Mood: ${todayReflection.moodEmoji}',
                      style: AppTextStyles.bodyMedium,
                    ),
                    const SizedBox(width: 16),
                    if (todayReflection.goalsAchieved)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.successColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Goals Achieved ✓',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.successColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
              ] else ...[
                Text(
                  'You haven\'t reflected on this habit today yet.',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.warningColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Take a moment to reflect on how you practiced "${habit.name}" today.',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.secondaryTextColor,
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    });
  }
}
