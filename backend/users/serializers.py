from rest_framework import serializers
from django.contrib.auth import get_user_model
from django.contrib.auth.password_validation import validate_password

User = get_user_model()


class UserRegistrationSerializer(serializers.ModelSerializer):
    """
    Serializer for user registration
    """
    password = serializers.CharField(
        write_only=True, 
        validators=[validate_password]
    )
    password_confirm = serializers.CharField(write_only=True)

    class Meta:
        model = User
        fields = ('username', 'email', 'first_name', 'last_name', 'password', 'password_confirm')

    def validate(self, attrs):
        if attrs['password'] != attrs['password_confirm']:
            raise serializers.ValidationError("Passwords don't match")
        return attrs

    def create(self, validated_data):
        validated_data.pop('password_confirm')
        user = User.objects.create_user(**validated_data)
        return user


class UserProfileSerializer(serializers.ModelSerializer):
    """
    Serializer for user profile information
    """
    class Meta:
        model = User
        fields = (
            'id', 'username', 'email', 'first_name', 'last_name', 
            'bio', 'avatar', 'streak_days', 'points', 'badges',
            'date_joined', 'last_login'
        )
        read_only_fields = ('id', 'username', 'date_joined', 'last_login', 'streak_days', 'points', 'badges')


class UserStatsSerializer(serializers.ModelSerializer):
    """
    Serializer for user statistics
    """
    total_reflections = serializers.SerializerMethodField()
    habits_in_progress = serializers.SerializerMethodField()
    average_mood = serializers.SerializerMethodField()
    current_level = serializers.SerializerMethodField()

    class Meta:
        model = User
        fields = (
            'streak_days', 'points', 'badges', 'total_reflections',
            'habits_in_progress', 'average_mood', 'current_level'
        )

    def get_total_reflections(self, obj):
        return obj.reflections.count()

    def get_habits_in_progress(self, obj):
        return obj.habit_progress.count()

    def get_average_mood(self, obj):
        reflections = obj.reflections.all()
        if reflections:
            avg = sum(r.mood for r in reflections) / len(reflections)
            return round(avg, 2)
        return 0

    def get_current_level(self, obj):
        progress = obj.habit_progress.all()
        if progress:
            avg_level = sum(p.level for p in progress) / len(progress)
            return round(avg_level, 2)
        return 0
