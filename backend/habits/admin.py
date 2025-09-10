from django.contrib import admin
from .models import Habit, UserHabitProgress


@admin.register(Habit)
class HabitAdmin(admin.ModelAdmin):
    """
    Admin configuration for Habit model
    """
    list_display = ('order', 'name', 'color', 'created_at')
    list_filter = ('created_at', 'updated_at')
    search_fields = ('name', 'description')
    ordering = ('order',)
    
    fieldsets = (
        ('Basic Information', {
            'fields': ('name', 'description', 'order')
        }),
        ('Visual Design', {
            'fields': ('icon', 'color')
        }),
        ('Content', {
            'fields': ('quote', 'tips')
        }),
    )


@admin.register(UserHabitProgress)
class UserHabitProgressAdmin(admin.ModelAdmin):
    """
    Admin configuration for UserHabitProgress model
    """
    list_display = ('user', 'habit', 'level', 'total_reflections', 'last_practiced')
    list_filter = ('level', 'habit', 'last_practiced')
    search_fields = ('user__username', 'user__email', 'habit__name')
    ordering = ('user', 'habit__order')
    
    fieldsets = (
        ('User & Habit', {
            'fields': ('user', 'habit')
        }),
        ('Progress', {
            'fields': ('level', 'total_reflections', 'last_practiced')
        }),
    )
    
    readonly_fields = ('last_practiced',)
