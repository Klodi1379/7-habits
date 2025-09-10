from django.contrib import admin
from .models import DailyReflection, WeeklyReview


@admin.register(DailyReflection)
class DailyReflectionAdmin(admin.ModelAdmin):
    """
    Admin configuration for DailyReflection model
    """
    list_display = ('user', 'habit', 'date', 'mood', 'goals_achieved', 'created_at')
    list_filter = ('mood', 'goals_achieved', 'date', 'habit', 'created_at')
    search_fields = ('user__username', 'habit__name', 'reflection')
    ordering = ('-date', 'habit__order')
    date_hierarchy = 'date'
    
    fieldsets = (
        ('Basic Information', {
            'fields': ('user', 'habit', 'date')
        }),
        ('Reflection Content', {
            'fields': ('reflection', 'mood', 'goals_achieved')
        }),
        ('Additional Details', {
            'fields': ('challenges_faced', 'lessons_learned'),
            'classes': ('collapse',)
        }),
    )
    
    readonly_fields = ('created_at', 'updated_at')


@admin.register(WeeklyReview)
class WeeklyReviewAdmin(admin.ModelAdmin):
    """
    Admin configuration for WeeklyReview model
    """
    list_display = ('user', 'week_start_date', 'week_end_date', 'overall_mood', 'created_at')
    list_filter = ('overall_mood', 'week_start_date', 'created_at')
    search_fields = ('user__username', 'overall_reflection')
    ordering = ('-week_start_date',)
    date_hierarchy = 'week_start_date'
    
    fieldsets = (
        ('Week Information', {
            'fields': ('user', 'week_start_date', 'week_end_date', 'overall_mood')
        }),
        ('Reflection', {
            'fields': ('overall_reflection',)
        }),
        ('Analysis', {
            'fields': ('achievements', 'areas_for_improvement', 'next_week_goals'),
            'classes': ('collapse',)
        }),
    )
    
    readonly_fields = ('created_at', 'updated_at')
