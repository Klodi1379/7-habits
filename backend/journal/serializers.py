from rest_framework import serializers
from .models import DailyReflection, WeeklyReview
from habits.serializers import HabitSerializer


class DailyReflectionSerializer(serializers.ModelSerializer):
    """
    Serializer for DailyReflection model
    """
    habit = HabitSerializer(read_only=True)
    habit_id = serializers.IntegerField(write_only=True)
    mood_display = serializers.CharField(source='get_mood_display', read_only=True)
    mood_emoji = serializers.CharField(source='get_mood_display_with_emoji', read_only=True)

    class Meta:
        model = DailyReflection
        fields = (
            'id', 'habit', 'habit_id', 'date', 'reflection', 'mood', 
            'mood_display', 'mood_emoji', 'goals_achieved', 
            'challenges_faced', 'lessons_learned', 'created_at', 'updated_at'
        )
        read_only_fields = ('id', 'created_at', 'updated_at')

    def create(self, validated_data):
        validated_data['user'] = self.context['request'].user
        return super().create(validated_data)


class DailyReflectionCreateSerializer(serializers.ModelSerializer):
    """
    Simplified serializer for creating daily reflections
    """
    habit_id = serializers.IntegerField()

    class Meta:
        model = DailyReflection
        fields = (
            'habit_id', 'date', 'reflection', 'mood', 
            'goals_achieved', 'challenges_faced', 'lessons_learned'
        )

    def create(self, validated_data):
        validated_data['user'] = self.context['request'].user
        # Convert habit_id to habit instance
        from habits.models import Habit
        habit_id = validated_data.pop('habit_id')
        habit = Habit.objects.get(id=habit_id)
        validated_data['habit'] = habit
        return super().create(validated_data)


class WeeklyReviewSerializer(serializers.ModelSerializer):
    """
    Serializer for WeeklyReview model
    """
    overall_mood_display = serializers.CharField(source='get_overall_mood_display', read_only=True)

    class Meta:
        model = WeeklyReview
        fields = (
            'id', 'week_start_date', 'week_end_date', 'overall_reflection',
            'achievements', 'areas_for_improvement', 'next_week_goals',
            'overall_mood', 'overall_mood_display', 'created_at', 'updated_at'
        )
        read_only_fields = ('id', 'created_at', 'updated_at')

    def create(self, validated_data):
        validated_data['user'] = self.context['request'].user
        return super().create(validated_data)
