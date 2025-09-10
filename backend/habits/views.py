from rest_framework import generics, permissions, status
from rest_framework.response import Response
from rest_framework.views import APIView
from django.shortcuts import get_object_or_404
from .models import Habit, UserHabitProgress
from .serializers import (
    HabitSerializer, 
    UserHabitProgressSerializer, 
    HabitWithProgressSerializer
)


class HabitListView(generics.ListAPIView):
    """
    List all habits with user's progress
    """
    queryset = Habit.objects.all().order_by('order')
    serializer_class = HabitWithProgressSerializer
    permission_classes = [permissions.IsAuthenticated]
    pagination_class = None  # Disable pagination for habits


class HabitDetailView(generics.RetrieveAPIView):
    """
    Get detailed information about a specific habit
    """
    queryset = Habit.objects.all()
    serializer_class = HabitWithProgressSerializer
    permission_classes = [permissions.IsAuthenticated]


class UserHabitProgressListView(generics.ListAPIView):
    """
    List user's progress for all habits
    """
    serializer_class = UserHabitProgressSerializer
    permission_classes = [permissions.IsAuthenticated]
    pagination_class = None  # Disable pagination

    def get_queryset(self):
        return UserHabitProgress.objects.filter(user=self.request.user).order_by('habit__order')


class UserHabitProgressDetailView(generics.RetrieveAPIView):
    """
    Get user's progress for a specific habit
    """
    serializer_class = UserHabitProgressSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_object(self):
        habit_id = self.kwargs['habit_id']
        return get_object_or_404(
            UserHabitProgress, 
            user=self.request.user, 
            habit_id=habit_id
        )


class InitializeUserHabitsView(APIView):
    """
    Initialize user habits (create UserHabitProgress entries for all habits)
    This is called after user registration or if habits are missing
    """
    permission_classes = [permissions.IsAuthenticated]

    def post(self, request):
        user = request.user
        habits = Habit.objects.all()
        created_count = 0
        
        for habit in habits:
            progress, created = UserHabitProgress.objects.get_or_create(
                user=user, 
                habit=habit,
                defaults={'level': 1}
            )
            if created:
                created_count += 1
        
        return Response({
            'message': f'Initialized {created_count} new habit progress entries',
            'total_habits': habits.count()
        }, status=status.HTTP_200_OK)
