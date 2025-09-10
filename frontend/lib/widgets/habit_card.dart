import 'package:flutter/material.dart';
import '../models/models.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';

class HabitCard extends StatelessWidget {
  final Habit habit;
  final VoidCallback onTap;

  const HabitCard({
    Key? key,
    required this.habit,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final habitColor = AppColors.getHabitColor(habit.order);
    final progress = habit.userProgress?.progressPercentage ?? 0.0;
    final level = habit.currentLevel;
    final totalReflections = habit.totalReflections;

    return Card(
      elevation: AppConstants.cardElevation,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with habit number, icon and level
              Row(
                children: [
                  // Habit number
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: habitColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        '${habit.order}',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(width: 12),
                  
                  // Habit icon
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
                  
                  const Spacer(),
                  
                  // Level badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.getLevelColor(level).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.getLevelColor(level).withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          AppHelpers.getLevelIcon(level),
                          color: AppColors.getLevelColor(level),
                          size: 12,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          AppHelpers.getLevelText(level),
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.getLevelColor(level),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              // Habit name
              Text(
                habit.name,
                style: AppTextStyles.h4.copyWith(
                  color: AppColors.primaryTextColor,
                ),
              ),
              
              const SizedBox(height: 8),
              
              // Habit description
              Text(
                habit.description,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.secondaryTextColor,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              
              const SizedBox(height: 12),
              
              // Progress section
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Progress',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.secondaryTextColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        LinearProgressIndicator(
                          value: progress,
                          backgroundColor: AppColors.mutedTextColor.withOpacity(0.2),
                          valueColor: AlwaysStoppedAnimation<Color>(habitColor),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(width: 16),
                  
                  // Reflections count
                  Column(
                    children: [
                      Text(
                        '$totalReflections',
                        style: AppTextStyles.h4.copyWith(
                          color: habitColor,
                        ),
                      ),
                      Text(
                        'Reflections',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.secondaryTextColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              
              // Quote (if available)
              if (habit.quote != null && habit.quote!.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: habitColor.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: habitColor.withOpacity(0.2),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.format_quote,
                        color: habitColor,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          habit.quote!,
                          style: AppTextStyles.bodySmall.copyWith(
                            fontStyle: FontStyle.italic,
                            color: AppColors.primaryTextColor,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
