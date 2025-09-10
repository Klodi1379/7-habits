import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/controllers.dart';
import '../../models/models.dart';
import '../../utils/constants.dart';
import '../../utils/helpers.dart';
import '../../widgets/reflection_card.dart';
import 'create_reflection_screen.dart';

class JournalScreen extends StatelessWidget {
  final ReflectionsController _reflectionsController = Get.find<ReflectionsController>();
  final HabitsController _habitsController = Get.find<HabitsController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Journal'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.primaryTextColor,
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () {
              _showDatePicker(context);
            },
          ),
          IconButton(
            icon: const Icon(Icons.analytics),
            onPressed: () {
              _showStatsDialog(context);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Date selector and stats
          Padding(
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            child: _buildDateSelector(),
          ),
          
          // Reflections list
          Expanded(
            child: Obx(() {
              if (_reflectionsController.isLoading) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              final reflections = _reflectionsController.reflectionsForSelectedDate;
              
              if (reflections.isEmpty) {
                return _buildEmptyState();
              }

              return RefreshIndicator(
                onRefresh: () => _reflectionsController.refreshAll(),
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.defaultPadding,
                  ),
                  itemCount: reflections.length,
                  itemBuilder: (context, index) {
                    final reflection = reflections[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: ReflectionCard(
                        reflection: reflection,
                        onTap: () {
                          _showReflectionDetails(context, reflection);
                        },
                        onEdit: () {
                          Get.to(() => CreateReflectionScreen(
                            habit: reflection.habit,
                            existingReflection: reflection,
                          ));
                        },
                        onDelete: () {
                          _confirmDeleteReflection(context, reflection);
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
      
      // Floating Action Button
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showHabitSelectionDialog(context);
        },
        child: const Icon(Icons.add),
        backgroundColor: AppColors.primaryColor,
      ),
    );
  }

  Widget _buildDateSelector() {
    return Obx(() {
      final selectedDate = _reflectionsController.selectedDate;
      final isToday = _isToday(selectedDate);
      
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Row(
            children: [
              Icon(
                Icons.calendar_today,
                color: AppColors.primaryColor,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isToday ? 'Today' : AppHelpers.formatDateDisplay(selectedDate),
                      style: AppTextStyles.h4.copyWith(
                        color: AppColors.primaryColor,
                      ),
                    ),
                    Text(
                      AppHelpers.formatDate(selectedDate),
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.secondaryTextColor,
                      ),
                    ),
                  ],
                ),
              ),
              
              // Navigation buttons
              IconButton(
                onPressed: () {
                  final previousDay = selectedDate.subtract(const Duration(days: 1));
                  _reflectionsController.setSelectedDate(previousDay);
                },
                icon: const Icon(Icons.chevron_left),
                color: AppColors.primaryColor,
              ),
              
              if (!isToday)
                IconButton(
                  onPressed: () {
                    final nextDay = selectedDate.add(const Duration(days: 1));
                    final today = DateTime.now();
                    if (nextDay.isBefore(today.add(const Duration(days: 1)))) {
                      _reflectionsController.setSelectedDate(nextDay);
                    }
                  },
                  icon: const Icon(Icons.chevron_right),
                  color: AppColors.primaryColor,
                ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildEmptyState() {
    return Obx(() {
      final selectedDate = _reflectionsController.selectedDate;
      final isToday = _isToday(selectedDate);
      
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.book_outlined,
              size: 64,
              color: AppColors.mutedTextColor,
            ),
            const SizedBox(height: 16),
            Text(
              isToday ? 'No reflections today yet' : 'No reflections for this date',
              style: AppTextStyles.h4.copyWith(
                color: AppColors.mutedTextColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isToday 
                  ? 'Start your day by reflecting on a habit'
                  : 'Select a different date or add a reflection',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.mutedTextColor,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                _showHabitSelectionDialog(Get.context!);
              },
              icon: const Icon(Icons.add),
              label: const Text('Add Reflection'),
            ),
          ],
        ),
      );
    });
  }

  void _showDatePicker(BuildContext context) async {
    final selectedDate = _reflectionsController.selectedDate;
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    
    if (pickedDate != null) {
      _reflectionsController.setSelectedDate(pickedDate);
    }
  }

  void _showHabitSelectionDialog(BuildContext context) {
    final habits = _habitsController.habits;
    
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppConstants.borderRadius),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select a Habit to Reflect On',
              style: AppTextStyles.h4,
            ),
            const SizedBox(height: 16),
            ...habits.map((habit) {
              final habitColor = AppColors.getHabitColor(habit.order);
              return ListTile(
                leading: Container(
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
                title: Text(habit.name),
                subtitle: Text('Level ${habit.currentLevel}'),
                onTap: () {
                  Get.back();
                  Get.to(() => CreateReflectionScreen(habit: habit));
                },
              );
            }).toList(),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  void _showReflectionDetails(BuildContext context, DailyReflection reflection) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppConstants.borderRadius),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    reflection.habit.name,
                    style: AppTextStyles.h4,
                  ),
                ),
                Text(
                  reflection.moodEmoji,
                  style: const TextStyle(fontSize: 24),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              AppHelpers.formatDateDisplay(reflection.date),
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.secondaryTextColor,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              reflection.reflection,
              style: AppTextStyles.bodyMedium,
            ),
            if (reflection.challengesFaced != null) ...[
              const SizedBox(height: 16),
              Text(
                'Challenges Faced:',
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                reflection.challengesFaced!,
                style: AppTextStyles.bodyMedium,
              ),
            ],
            if (reflection.lessonsLearned != null) ...[
              const SizedBox(height: 16),
              Text(
                'Lessons Learned:',
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                reflection.lessonsLearned!,
                style: AppTextStyles.bodyMedium,
              ),
            ],
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Get.back();
                      Get.to(() => CreateReflectionScreen(
                        habit: reflection.habit,
                        existingReflection: reflection,
                      ));
                    },
                    icon: const Icon(Icons.edit),
                    label: const Text('Edit'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => Get.back(),
                    icon: const Icon(Icons.close),
                    label: const Text('Close'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  void _confirmDeleteReflection(BuildContext context, DailyReflection reflection) {
    Get.dialog(
      AlertDialog(
        title: const Text('Delete Reflection'),
        content: Text(
          'Are you sure you want to delete this reflection for "${reflection.habit.name}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Get.back();
              await _reflectionsController.deleteReflection(reflection.id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorColor,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showStatsDialog(BuildContext context) {
    Get.dialog(
      AlertDialog(
        title: const Text('Journal Statistics'),
        content: Obx(() {
          final stats = _reflectionsController.stats;
          if (stats == null) {
            return const Text('No statistics available');
          }
          
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildStatRow('Total Reflections', '${stats.totalReflections}'),
              _buildStatRow('Current Streak', '${stats.currentStreak} days'),
              _buildStatRow('Average Mood', '${stats.averageMoodEmoji} ${stats.averageMoodText}'),
              _buildStatRow('Goals Achieved', '${stats.goalsAchievedCount}/${stats.totalReflections}'),
            ],
          );
        }),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.bodyMedium),
          Text(
            value,
            style: AppTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  bool _isToday(DateTime date) {
    final today = DateTime.now();
    return date.year == today.year &&
           date.month == today.month &&
           date.day == today.day;
  }
}
