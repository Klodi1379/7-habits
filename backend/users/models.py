from django.contrib.auth.models import AbstractUser
from django.db import models


class CustomUser(AbstractUser):
    """
    Custom User model that extends Django's AbstractUser
    with additional fields for the 7Habits app
    """
    bio = models.TextField(blank=True, null=True, help_text="User biography")
    avatar = models.ImageField(
        upload_to='avatars/', 
        blank=True, 
        null=True,
        help_text="User profile picture"
    )
    streak_days = models.IntegerField(
        default=0, 
        help_text="Number of consecutive days with reflections"
    )
    last_login_date = models.DateField(
        null=True, 
        blank=True,
        help_text="Last date user logged in"
    )
    points = models.IntegerField(
        default=0,
        help_text="Total points earned from completing challenges"
    )
    badges = models.JSONField(
        default=list,
        help_text="List of earned badges"
    )
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    def __str__(self):
        return self.username

    class Meta:
        db_table = 'custom_user'
        verbose_name = 'User'
        verbose_name_plural = 'Users'

    def add_points(self, points):
        """Add points to user's total"""
        self.points += points
        self.save(update_fields=['points'])

    def add_badge(self, badge_name):
        """Add a badge to user's collection if not already present"""
        if badge_name not in self.badges:
            self.badges.append(badge_name)
            self.save(update_fields=['badges'])

    def increment_streak(self):
        """Increment user's streak counter"""
        self.streak_days += 1
        self.save(update_fields=['streak_days'])

    def reset_streak(self):
        """Reset user's streak counter to 0"""
        self.streak_days = 0
        self.save(update_fields=['streak_days'])
