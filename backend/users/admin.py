from django.contrib import admin
from django.contrib.auth.admin import UserAdmin
from .models import CustomUser


@admin.register(CustomUser)
class CustomUserAdmin(UserAdmin):
    """
    Admin configuration for CustomUser model
    """
    list_display = ('username', 'email', 'first_name', 'last_name', 'streak_days', 'points', 'is_staff')
    list_filter = ('is_staff', 'is_superuser', 'is_active', 'date_joined')
    search_fields = ('username', 'email', 'first_name', 'last_name')
    ordering = ('-date_joined',)
    
    # Add custom fields to the user admin form
    fieldsets = UserAdmin.fieldsets + (
        ('7Habits Profile', {
            'fields': ('bio', 'avatar', 'streak_days', 'points', 'badges', 'last_login_date')
        }),
    )
    
    # Fields to show when adding a new user
    add_fieldsets = UserAdmin.add_fieldsets + (
        ('7Habits Profile', {
            'fields': ('bio', 'avatar')
        }),
    )
    
    readonly_fields = ('date_joined', 'last_login')
