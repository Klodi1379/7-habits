import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/controllers.dart';
import '../../utils/constants.dart';
import '../auth/login_screen.dart';

class ProfileScreen extends StatelessWidget {
  final AuthController _authController = Get.find<AuthController>();
  final HabitsController _habitsController = Get.find<HabitsController>();
  final ReflectionsController _reflectionsController = Get.find<ReflectionsController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.primaryTextColor,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              _showSettingsDialog(context);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          children: [
            // User Profile Header
            _buildProfileHeader(),
            
            const SizedBox(height: 24),
            
            // Statistics Cards
            _buildStatisticsSection(),
            
            const SizedBox(height: 24),
            
            // Progress Overview
            _buildProgressOverview(),
            
            const SizedBox(height: 24),
            
            // Menu Options
            _buildMenuOptions(context),
            
            const SizedBox(height: 24),
            
            // Logout Button
            _buildLogoutButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Obx(() {
      final user = _authController.currentUser;
      
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Column(
            children: [
              // Avatar
              CircleAvatar(
                radius: 50,
                backgroundColor: AppColors.primaryColor,
                child: user?.hasAvatar == true
                    ? ClipOval(
                        child: Image.network(
                          user!.avatar!,
                          width: 100,
                          height: 100,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Text(
                              _authController.getUserInitials(),
                              style: AppTextStyles.h2.copyWith(color: Colors.white),
                            );
                          },
                        ),
                      )
                    : Text(
                        _authController.getUserInitials(),
                        style: AppTextStyles.h2.copyWith(color: Colors.white),
                      ),
              ),
              
              const SizedBox(height: 16),
              
              // User name
              Text(
                _authController.getUserDisplayName(),
                style: AppTextStyles.h3.copyWith(
                  color: AppColors.primaryTextColor,
                ),
              ),
              
              if (user?.email != null) ...[
                const SizedBox(height: 4),
                Text(
                  user!.email,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.secondaryTextColor,
                  ),
                ),
              ],
              
              const SizedBox(height: 16),
              
              // User level and badges
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildProfileStat(
                    'Level',
                    '${_authController.getUserLevel()}',
                    Icons.star,
                    AppColors.accentColor,
                  ),
                  _buildProfileStat(
                    'Streak',
                    '${user?.streakDays ?? 0}',
                    Icons.local_fire_department,
                    AppColors.habit1Color,
                  ),
                  _buildProfileStat(
                    'Badges',
                    '${user?.badges.length ?? 0}',
                    Icons.military_tech,
                    AppColors.primaryColor,
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildProfileStat(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTextStyles.h4.copyWith(color: color),
        ),
        Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: AppColors.secondaryTextColor,
          ),
        ),
      ],
    );
  }

  Widget _buildStatisticsSection() {
    return Obx(() {
      final stats = _authController.userStats;
      
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Statistics',
            style: AppTextStyles.h4,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Total Reflections',
                  '${stats?.totalReflections ?? 0}',
                  Icons.book,
                  AppColors.habit3Color,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Average Mood',
                  '${stats?.averageMood.toStringAsFixed(1) ?? '0.0'}',
                  Icons.sentiment_satisfied,
                  AppColors.habit5Color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Habits in Progress',
                  '${stats?.habitsInProgress ?? 0}',
                  Icons.psychology,
                  AppColors.habit6Color,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Current Level',
                  '${stats?.currentLevel.toStringAsFixed(1) ?? '0.0'}',
                  Icons.trending_up,
                  AppColors.primaryColor,
                ),
              ),
            ],
          ),
        ],
      );
    });
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: AppTextStyles.h4.copyWith(color: color),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.secondaryTextColor,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressOverview() {
    return Obx(() {
      final overallProgress = _habitsController.getOverallProgress();
      final motivationalMessage = _habitsController.getMotivationalMessage();
      
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Overall Progress',
                style: AppTextStyles.h4,
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: overallProgress,
                backgroundColor: AppColors.mutedTextColor.withOpacity(0.2),
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryColor),
              ),
              const SizedBox(height: 8),
              Text(
                '${(overallProgress * 100).toInt()}% Complete',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                motivationalMessage,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.primaryTextColor,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildMenuOptions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Menu',
          style: AppTextStyles.h4,
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              _buildMenuItem(
                'Edit Profile',
                'Update your personal information',
                Icons.edit,
                () => _showEditProfileDialog(context),
              ),
              const Divider(height: 1),
              _buildMenuItem(
                'Achievements',
                'View your badges and milestones',
                Icons.emoji_events,
                () => _showAchievementsDialog(context),
              ),
              const Divider(height: 1),
              _buildMenuItem(
                'Export Data',
                'Download your reflections and progress',
                Icons.download,
                () => _showExportDialog(context),
              ),
              const Divider(height: 1),
              _buildMenuItem(
                'About',
                'Learn more about 7Habits+',
                Icons.info,
                () => _showAboutDialog(context),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMenuItem(String title, String subtitle, IconData icon, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primaryColor),
      title: Text(
        title,
        style: AppTextStyles.bodyMedium.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: AppTextStyles.bodySmall.copyWith(
          color: AppColors.secondaryTextColor,
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right,
        color: AppColors.mutedTextColor,
      ),
      onTap: onTap,
    );
  }

  Widget _buildLogoutButton() {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () => _confirmLogout(),
        icon: const Icon(Icons.logout, color: AppColors.errorColor),
        label: const Text(
          'Logout',
          style: TextStyle(
            color: AppColors.errorColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: AppColors.errorColor),
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }

  void _confirmLogout() {
    Get.dialog(
      AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Get.back();
              await _authController.logout();
              Get.offAll(() => LoginScreen());
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorColor,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  void _showSettingsDialog(BuildContext context) {
    Get.dialog(
      AlertDialog(
        title: const Text('Settings'),
        content: const Text('Settings panel coming soon!'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showEditProfileDialog(BuildContext context) {
    final firstNameController = TextEditingController();
    final lastNameController = TextEditingController();
    final bioController = TextEditingController();

    // Pre-fill with current data
    final user = _authController.currentUser;
    firstNameController.text = user?.firstName ?? '';
    lastNameController.text = user?.lastName ?? '';
    bioController.text = user?.bio ?? '';

    Get.dialog(
      AlertDialog(
        title: const Text('Edit Profile'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: firstNameController,
                decoration: const InputDecoration(labelText: 'First Name'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: lastNameController,
                decoration: const InputDecoration(labelText: 'Last Name'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: bioController,
                decoration: const InputDecoration(labelText: 'Bio'),
                maxLines: 3,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final updates = <String, dynamic>{};
              if (firstNameController.text.trim() != user?.firstName) {
                updates['first_name'] = firstNameController.text.trim();
              }
              if (lastNameController.text.trim() != user?.lastName) {
                updates['last_name'] = lastNameController.text.trim();
              }
              if (bioController.text.trim() != user?.bio) {
                updates['bio'] = bioController.text.trim();
              }

              if (updates.isNotEmpty) {
                Get.back();
                await _authController.updateProfile(updates);
              } else {
                Get.back();
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showAchievementsDialog(BuildContext context) {
    Get.dialog(
      AlertDialog(
        title: const Text('Achievements'),
        content: Obx(() {
          final badges = _authController.currentUser?.badges ?? [];
          
          if (badges.isEmpty) {
            return const Text('No badges earned yet. Keep practicing your habits!');
          }
          
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: badges.map((badge) => ListTile(
              leading: const Icon(Icons.emoji_events, color: AppColors.accentColor),
              title: Text(badge),
            )).toList(),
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

  void _showExportDialog(BuildContext context) {
    Get.dialog(
      AlertDialog(
        title: const Text('Export Data'),
        content: const Text('Data export feature coming soon! You\'ll be able to download your reflections and progress data.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    Get.dialog(
      AlertDialog(
        title: Text(AppConstants.appName),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Version ${AppConstants.appVersion}',
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'A personal development app based on Stephen R. Covey\'s "The 7 Habits of Highly Effective People".',
            ),
            const SizedBox(height: 16),
            const Text(
              'Transform your life by developing these powerful habits through daily reflection and practice.',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
