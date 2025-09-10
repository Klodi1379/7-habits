import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/controllers.dart';
import '../../utils/constants.dart';
import '../../widgets/habit_card.dart';
import 'habit_detail_screen.dart';

class HabitsScreen extends StatelessWidget {
  final HabitsController _habitsController = Get.find<HabitsController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('7 Habits'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.primaryTextColor,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              _showHabitsInfoDialog(context);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search habits...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: Obx(() => _habitsController.searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => _habitsController.clearSearch(),
                      )
                    : const SizedBox.shrink()),
              ),
              onChanged: (value) => _habitsController.searchHabits(value),
            ),
          ),
          
          // Habits List
          Expanded(
            child: Obx(() {
              if (_habitsController.isLoading) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              final habits = _habitsController.filteredHabits;
              
              if (habits.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.search_off,
                        size: 64,
                        color: AppColors.mutedTextColor,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _habitsController.searchQuery.isNotEmpty
                            ? 'No habits found'
                            : 'No habits available',
                        style: AppTextStyles.h4.copyWith(
                          color: AppColors.mutedTextColor,
                        ),
                      ),
                      if (_habitsController.searchQuery.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Try a different search term',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.mutedTextColor,
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () => _habitsController.loadHabits(),
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.defaultPadding,
                  ),
                  itemCount: habits.length,
                  itemBuilder: (context, index) {
                    final habit = habits[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: HabitCard(
                        habit: habit,
                        onTap: () {
                          Get.to(() => HabitDetailScreen(habit: habit));
                        },
                      ),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
      
      // Floating Action Button for quick habit selection
      floatingActionButton: Obx(() {
        final nextHabit = _habitsController.getNextHabitToPractice();
        
        if (nextHabit == null) return const SizedBox.shrink();
        
        return FloatingActionButton.extended(
          onPressed: () {
            Get.to(() => HabitDetailScreen(habit: nextHabit));
          },
          icon: const Icon(Icons.auto_awesome),
          label: const Text('Practice Next'),
          backgroundColor: AppColors.primaryColor,
        );
      }),
    );
  }

  void _showHabitsInfoDialog(BuildContext context) {
    Get.dialog(
      AlertDialog(
        title: const Text('The 7 Habits'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Based on Stephen R. Covey\'s groundbreaking book "The 7 Habits of Highly Effective People".',
                style: AppTextStyles.bodyMedium,
              ),
              const SizedBox(height: 16),
              
              _buildHabitCategory(
                'Private Victory (Personal Mastery)',
                'Habits 1-3: Focus on self-mastery and independence',
                AppColors.habit1Color,
              ),
              
              const SizedBox(height: 12),
              
              _buildHabitCategory(
                'Public Victory (Relationship Mastery)', 
                'Habits 4-6: Focus on teamwork and collaboration',
                AppColors.habit4Color,
              ),
              
              const SizedBox(height: 12),
              
              _buildHabitCategory(
                'Renewal',
                'Habit 7: Focus on continuous self-improvement',
                AppColors.habit7Color,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  Widget _buildHabitCategory(String title, String description, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.secondaryTextColor,
            ),
          ),
        ],
      ),
    );
  }
}
