from rest_framework import generics, permissions, status
from rest_framework.response import Response
from rest_framework.views import APIView
from django.utils import timezone
from django.db.models import Q
from datetime import datetime, timedelta
from .models import DailyReflection, WeeklyReview
from .serializers import (
    DailyReflectionSerializer,
    DailyReflectionCreateSerializer, 
    WeeklyReviewSerializer
)


class DailyReflectionListCreateView(generics.ListCreateAPIView):
    """
    List user's reflections or create a new one
    """
    permission_classes = [permissions.IsAuthenticated]
    pagination_class = None  # Disable pagination

    def get_serializer_class(self):
        if self.request.method == 'POST':
            return DailyReflectionCreateSerializer
        return DailyReflectionSerializer

    def get_queryset(self):
        queryset = DailyReflection.objects.filter(user=self.request.user)
        
        # Filter by date if provided
        date_param = self.request.query_params.get('date')
        if date_param:
            try:
                filter_date = datetime.strptime(date_param, '%Y-%m-%d').date()
                queryset = queryset.filter(date=filter_date)
            except ValueError:
                pass
        
        # Filter by habit if provided
        habit_id = self.request.query_params.get('habit_id')
        if habit_id:
            queryset = queryset.filter(habit_id=habit_id)
        
        return queryset.order_by('-date', 'habit__order')

    def perform_create(self, serializer):
        try:
            reflection = serializer.save()
            
            # Update user habit progress
            from habits.models import UserHabitProgress
            progress, created = UserHabitProgress.objects.get_or_create(
                user=self.request.user, 
                habit=reflection.habit,
                defaults={'level': 1, 'total_reflections': 0}
            )
            progress.increment_reflections()
            
        except Exception as e:
            print(f"Error in perform_create: {e}")
            raise


class DailyReflectionDetailView(generics.RetrieveUpdateDestroyAPIView):
    """
    Get, update, or delete a specific reflection
    """
    serializer_class = DailyReflectionSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        return DailyReflection.objects.filter(user=self.request.user)


class ReflectionsByDateView(APIView):
    """
    Get all reflections for a specific date
    """
    permission_classes = [permissions.IsAuthenticated]

    def get(self, request):
        date_param = request.query_params.get('date')
        if not date_param:
            date_param = timezone.now().date().isoformat()
        
        try:
            filter_date = datetime.strptime(date_param, '%Y-%m-%d').date()
        except ValueError:
            return Response(
                {'error': 'Invalid date format. Use YYYY-MM-DD'}, 
                status=status.HTTP_400_BAD_REQUEST
            )
        
        reflections = DailyReflection.objects.filter(
            user=request.user, 
            date=filter_date
        ).order_by('habit__order')
        
        serializer = DailyReflectionSerializer(reflections, many=True)
        return Response({
            'date': filter_date,
            'reflections': serializer.data,
            'count': reflections.count()
        })


class ReflectionsByHabitView(generics.ListAPIView):
    """
    Get all reflections for a specific habit
    """
    serializer_class = DailyReflectionSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        habit_id = self.kwargs['habit_id']
        return DailyReflection.objects.filter(
            user=self.request.user, 
            habit_id=habit_id
        ).order_by('-date')


class WeeklyReviewListCreateView(generics.ListCreateAPIView):
    """
    List user's weekly reviews or create a new one
    """
    serializer_class = WeeklyReviewSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        return WeeklyReview.objects.filter(user=self.request.user).order_by('-week_start_date')


class WeeklyReviewDetailView(generics.RetrieveUpdateDestroyAPIView):
    """
    Get, update, or delete a specific weekly review
    """
    serializer_class = WeeklyReviewSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        return WeeklyReview.objects.filter(user=self.request.user)
