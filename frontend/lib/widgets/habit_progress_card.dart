import 'package:flutter/material.dart';
import '../models/models.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';

class HabitProgressCard extends StatelessWidget {
  final Habit habit;
  final VoidCallback onTap;

  const HabitProgressCard({
    Key? key,
    required this.habit,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final habitColor = AppColors.getHabitColor(habit.order);
    final progress = habit.userProgress?.progressPercentage ?? 0.0;
    final level = habit.currentLevel;

    return Card(
      elevation: AppConstants.cardElevation,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Habit icon and level
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: habitColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      AppHelpers.getHabitIcon(habit.icon),
                      color: habitColor,
                      size: 20,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.getLevelColor(level).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'L$level',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.getLevelColor(level),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 8),
              
              // Habit name
              Text(
                habit.name,
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              
              const SizedBox(height: 8),
              
              // Progress indicator
              LinearProgressIndicator(
                value: progress,
                backgroundColor: AppColors.mutedTextColor.withOpacity(0.2),
                valueColor: AlwaysStoppedAnimation<Color>(habitColor),
              ),
              
              const SizedBox(height: 4),
              
              // Reflections count
              Text(
                '${habit.totalReflections} reflections',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.secondaryTextColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
