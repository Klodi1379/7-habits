from rest_framework import serializers
from .models import Habit, UserHabitProgress


class HabitSerializer(serializers.ModelSerializer):
    """
    Serializer for Habit model
    """
    class Meta:
        model = Habit
        fields = (
            'id', 'name', 'description', 'order', 'icon', 'color',
            'quote', 'tips', 'created_at', 'updated_at'
        )
        read_only_fields = ('id', 'created_at', 'updated_at')


class UserHabitProgressSerializer(serializers.ModelSerializer):
    """
    Serializer for UserHabitProgress model
    """
    habit = HabitSerializer(read_only=True)
    level_display = serializers.CharField(source='get_level_display', read_only=True)

    class Meta:
        model = UserHabitProgress
        fields = (
            'id', 'habit', 'level', 'level_display', 'last_practiced',
            'total_reflections', 'created_at', 'updated_at'
        )
        read_only_fields = ('id', 'last_practiced', 'total_reflections', 'created_at', 'updated_at')


class HabitWithProgressSerializer(serializers.ModelSerializer):
    """
    Serializer that includes user's progress for each habit
    """
    user_progress = serializers.SerializerMethodField()

    class Meta:
        model = Habit
        fields = (
            'id', 'name', 'description', 'order', 'icon', 'color',
            'quote', 'tips', 'user_progress'
        )

    def get_user_progress(self, obj):
        request = self.context.get('request')
        if request and request.user.is_authenticated:
            try:
                progress = UserHabitProgress.objects.get(user=request.user, habit=obj)
                return {
                    'level': progress.level,
                    'level_display': progress.get_level_display(),
                    'total_reflections': progress.total_reflections,
                    'last_practiced': progress.last_practiced
                }
            except UserHabitProgress.DoesNotExist:
                return {
                    'level': 1,
                    'level_display': 'Beginner',
                    'total_reflections': 0,
                    'last_practiced': None
                }
        return None
