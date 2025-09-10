from django.db import models
from django.contrib.auth import get_user_model

User = get_user_model()


class Habit(models.Model):
    """
    Model representing one of the 7 Habits of Highly Effective People
    """
    name = models.CharField(
        max_length=100, 
        help_text="Name of the habit"
    )
    description = models.TextField(
        help_text="Detailed description of the habit"
    )
    order = models.IntegerField(
        unique=True, 
        help_text="Order of the habit (1-7)"
    )
    icon = models.CharField(
        max_length=50, 
        help_text="Icon name for the habit"
    )
    color = models.CharField(
        max_length=7, 
        default="#007AFF",
        help_text="Hex color code for the habit theme"
    )
    quote = models.TextField(
        blank=True, 
        null=True,
        help_text="Inspirational quote related to the habit"
    )
    tips = models.JSONField(
        default=list,
        help_text="List of practical tips for implementing the habit"
    )
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'habit'
        ordering = ['order']
        verbose_name = 'Habit'
        verbose_name_plural = 'Habits'

    def __str__(self):
        return f"{self.order}. {self.name}"


class UserHabitProgress(models.Model):
    """
    Model tracking user's progress for each habit
    """
    LEVEL_CHOICES = [
        (1, 'Beginner'),
        (2, 'Developing'),
        (3, 'Practicing'),
        (4, 'Advanced'),
        (5, 'Master'),
    ]

    user = models.ForeignKey(
        User, 
        on_delete=models.CASCADE,
        related_name='habit_progress'
    )
    habit = models.ForeignKey(
        Habit, 
        on_delete=models.CASCADE,
        related_name='user_progress'
    )
    level = models.IntegerField(
        choices=LEVEL_CHOICES,
        default=1,
        help_text="User's mastery level of this habit"
    )
    last_practiced = models.DateField(
        auto_now=True,
        help_text="Last date this habit was practiced"
    )
    total_reflections = models.IntegerField(
        default=0,
        help_text="Total number of reflections for this habit"
    )
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'user_habit_progress'
        unique_together = ('user', 'habit')
        verbose_name = 'User Habit Progress'
        verbose_name_plural = 'User Habit Progress'

    def __str__(self):
        return f"{self.user.username} - {self.habit.name} (Level {self.level})"

    def increment_reflections(self):
        """Increment the reflection count and potentially level up"""
        self.total_reflections += 1
        
        # Level up logic based on reflection count
        if self.total_reflections >= 50 and self.level < 5:
            self.level = 5
        elif self.total_reflections >= 30 and self.level < 4:
            self.level = 4
        elif self.total_reflections >= 15 and self.level < 3:
            self.level = 3
        elif self.total_reflections >= 5 and self.level < 2:
            self.level = 2
            
        self.save()
