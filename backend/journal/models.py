from django.db import models
from django.contrib.auth import get_user_model
from habits.models import Habit

User = get_user_model()


class DailyReflection(models.Model):
    """
    Model for daily habit reflections by users
    """
    MOOD_CHOICES = [
        (1, 'Very Poor'),
        (2, 'Poor'),
        (3, 'Neutral'),
        (4, 'Good'),
        (5, 'Excellent'),
    ]

    user = models.ForeignKey(
        User, 
        on_delete=models.CASCADE,
        related_name='reflections'
    )
    habit = models.ForeignKey(
        Habit, 
        on_delete=models.CASCADE,
        related_name='reflections'
    )
    date = models.DateField(
        help_text="Date of the reflection"
    )
    reflection = models.TextField(
        help_text="User's reflection on how they practiced the habit"
    )
    mood = models.IntegerField(
        choices=MOOD_CHOICES,
        default=3,
        help_text="User's mood when practicing the habit (1-5)"
    )
    goals_achieved = models.BooleanField(
        default=False,
        help_text="Whether user achieved their goals for this habit today"
    )
    challenges_faced = models.TextField(
        blank=True,
        null=True,
        help_text="Challenges faced while practicing the habit"
    )
    lessons_learned = models.TextField(
        blank=True,
        null=True,
        help_text="Lessons learned from practicing the habit"
    )
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'daily_reflection'
        unique_together = ('user', 'habit', 'date')
        ordering = ['-date', 'habit__order']
        verbose_name = 'Daily Reflection'
        verbose_name_plural = 'Daily Reflections'

    def __str__(self):
        return f"{self.user.username} - {self.habit.name} ({self.date})"

    def get_mood_display_with_emoji(self):
        """Return mood with appropriate emoji"""
        mood_emojis = {
            1: "😞 Very Poor",
            2: "😕 Poor", 
            3: "😐 Neutral",
            4: "😊 Good",
            5: "😄 Excellent"
        }
        return mood_emojis.get(self.mood, "😐 Neutral")


class WeeklyReview(models.Model):
    """
    Model for weekly habit reviews and goal setting
    """
    user = models.ForeignKey(
        User, 
        on_delete=models.CASCADE,
        related_name='weekly_reviews'
    )
    week_start_date = models.DateField(
        help_text="Start date of the week being reviewed"
    )
    week_end_date = models.DateField(
        help_text="End date of the week being reviewed"
    )
    overall_reflection = models.TextField(
        help_text="Overall reflection on the week's progress"
    )
    achievements = models.TextField(
        blank=True,
        null=True,
        help_text="Key achievements during the week"
    )
    areas_for_improvement = models.TextField(
        blank=True,
        null=True,
        help_text="Areas identified for improvement"
    )
    next_week_goals = models.TextField(
        blank=True,
        null=True,
        help_text="Goals set for the upcoming week"
    )
    overall_mood = models.IntegerField(
        choices=DailyReflection.MOOD_CHOICES,
        default=3,
        help_text="Overall mood for the week (1-5)"
    )
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'weekly_review'
        unique_together = ('user', 'week_start_date')
        ordering = ['-week_start_date']
        verbose_name = 'Weekly Review'
        verbose_name_plural = 'Weekly Reviews'

    def __str__(self):
        return f"{self.user.username} - Week of {self.week_start_date}"
