import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../models/models.dart';
import '../../controllers/controllers.dart';
import '../../utils/constants.dart';
import '../../utils/helpers.dart';

class CreateReflectionScreen extends StatefulWidget {
  final Habit habit;
  final DailyReflection? existingReflection;

  const CreateReflectionScreen({
    Key? key,
    required this.habit,
    this.existingReflection,
  }) : super(key: key);

  @override
  _CreateReflectionScreenState createState() => _CreateReflectionScreenState();
}

class _CreateReflectionScreenState extends State<CreateReflectionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _reflectionController = TextEditingController();
  final _challengesController = TextEditingController();
  final _lessonsController = TextEditingController();
  
  final ReflectionsController _reflectionsController = Get.find<ReflectionsController>();
  
  int _selectedMood = 3;
  bool _goalsAchieved = false;
  DateTime _selectedDate = DateTime.now();

  bool get _isEditing => widget.existingReflection != null;

  @override
  void initState() {
    super.initState();
    
    // If editing, populate fields with existing data
    if (_isEditing) {
      final reflection = widget.existingReflection!;
      _reflectionController.text = reflection.reflection;
      _challengesController.text = reflection.challengesFaced ?? '';
      _lessonsController.text = reflection.lessonsLearned ?? '';
      _selectedMood = reflection.mood;
      _goalsAchieved = reflection.goalsAchieved;
      _selectedDate = reflection.date;
    }
  }

  @override
  void dispose() {
    _reflectionController.dispose();
    _challengesController.dispose();
    _lessonsController.dispose();
    super.dispose();
  }

  Future<void> _saveReflection() async {
    if (_formKey.currentState!.validate()) {
      bool success;
      
      if (_isEditing) {
        // Update existing reflection
        success = await _reflectionsController.updateReflection(
          widget.existingReflection!.id,
          {
            'reflection': _reflectionController.text.trim(),
            'mood': _selectedMood,
            'goals_achieved': _goalsAchieved,
            'challenges_faced': _challengesController.text.trim().isEmpty 
                ? null 
                : _challengesController.text.trim(),
            'lessons_learned': _lessonsController.text.trim().isEmpty 
                ? null 
                : _lessonsController.text.trim(),
          },
        );
      } else {
        // Create new reflection
        success = await _reflectionsController.createReflection(
          habitId: widget.habit.id,
          reflection: _reflectionController.text.trim(),
          mood: _selectedMood,
          goalsAchieved: _goalsAchieved,
          challengesFaced: _challengesController.text.trim().isEmpty 
              ? null 
              : _challengesController.text.trim(),
          lessonsLearned: _lessonsController.text.trim().isEmpty 
              ? null 
              : _lessonsController.text.trim(),
          date: _selectedDate,
        );
      }
      
      if (success) {
        Get.back();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final habitColor = AppColors.getHabitColor(widget.habit.order);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Reflection' : 'New Reflection'),
        backgroundColor: habitColor,
        foregroundColor: Colors.white,
        actions: [
          Obx(() => TextButton(
            onPressed: _reflectionsController.isCreating ? null : _saveReflection,
            child: Text(
              _isEditing ? 'Update' : 'Save',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          )),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Habit info header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppConstants.defaultPadding),
                decoration: BoxDecoration(
                  color: habitColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppConstants.borderRadius),
                  border: Border.all(color: habitColor.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: habitColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        AppHelpers.getHabitIcon(widget.habit.icon),
                        color: habitColor,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.habit.name,
                            style: AppTextStyles.h4.copyWith(
                              color: habitColor,
                            ),
                          ),
                          Text(
                            AppHelpers.formatDateDisplay(_selectedDate),
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.secondaryTextColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Date selector (only for new reflections)
              if (!_isEditing) ...[
                Text(
                  'Date',
                  style: AppTextStyles.h4,
                ),
                const SizedBox(height: 8),
                Card(
                  child: ListTile(
                    leading: Icon(Icons.calendar_today, color: habitColor),
                    title: Text(AppHelpers.formatDateDisplay(_selectedDate)),
                    subtitle: const Text('Tap to change date'),
                    onTap: () async {
                      final pickedDate = await showDatePicker(
                        context: context,
                        initialDate: _selectedDate,
                        firstDate: DateTime.now().subtract(const Duration(days: 30)),
                        lastDate: DateTime.now(),
                      );
                      
                      if (pickedDate != null) {
                        setState(() {
                          _selectedDate = pickedDate;
                        });
                      }
                    },
                  ),
                ),
                const SizedBox(height: 24),
              ],
              
              // Reflection text
              Text(
                'How did you practice this habit today?',
                style: AppTextStyles.h4,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _reflectionController,
                decoration: const InputDecoration(
                  hintText: 'Describe how you practiced this habit today...',
                  alignLabelWithHint: true,
                ),
                maxLines: 4,
                validator: (value) => AppHelpers.validateRequired(value, 'Reflection'),
              ),
              
              const SizedBox(height: 24),
              
              // Mood selector
              Text(
                'How do you feel about your practice?',
                style: AppTextStyles.h4,
              ),
              const SizedBox(height: 12),
              _buildMoodSelector(habitColor),
              
              const SizedBox(height: 24),
              
              // Goals achieved checkbox
              Card(
                child: CheckboxListTile(
                  title: const Text('I achieved my goals for this habit today'),
                  subtitle: const Text('Check if you successfully practiced this habit'),
                  value: _goalsAchieved,
                  activeColor: habitColor,
                  onChanged: (value) {
                    setState(() {
                      _goalsAchieved = value ?? false;
                    });
                  },
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Optional fields
              ExpansionTile(
                title: const Text('Additional Details (Optional)'),
                subtitle: const Text('Add challenges faced and lessons learned'),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(AppConstants.defaultPadding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Challenges faced
                        Text(
                          'Challenges Faced',
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _challengesController,
                          decoration: const InputDecoration(
                            hintText: 'What challenges did you face?',
                          ),
                          maxLines: 3,
                        ),
                        
                        const SizedBox(height: 16),
                        
                        // Lessons learned
                        Text(
                          'Lessons Learned',
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _lessonsController,
                          decoration: const InputDecoration(
                            hintText: 'What did you learn from this experience?',
                          ),
                          maxLines: 3,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 32),
              
              // Save button
              SizedBox(
                width: double.infinity,
                child: Obx(() => ElevatedButton(
                  onPressed: _reflectionsController.isCreating ? null : _saveReflection,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: habitColor,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _reflectionsController.isCreating
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Text(
                          _isEditing ? 'Update Reflection' : 'Save Reflection',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                )),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMoodSelector(Color habitColor) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(5, (index) {
                final mood = index + 1;
                final isSelected = _selectedMood == mood;
                final moodColor = AppColors.getMoodColor(mood);
                
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedMood = mood;
                    });
                  },
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: isSelected 
                          ? moodColor.withOpacity(0.2)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: isSelected ? moodColor : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          AppHelpers.getMoodEmoji(mood),
                          style: TextStyle(
                            fontSize: isSelected ? 24 : 20,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$mood',
                          style: AppTextStyles.caption.copyWith(
                            color: isSelected ? moodColor : AppColors.mutedTextColor,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 12),
            Text(
              AppHelpers.getMoodText(_selectedMood),
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.getMoodColor(_selectedMood),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
