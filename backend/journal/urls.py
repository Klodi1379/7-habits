from django.urls import path
from . import views

app_name = 'journal'

urlpatterns = [
    path('reflections/', views.DailyReflectionListCreateView.as_view(), name='reflection_list_create'),
    path('reflections/<int:pk>/', views.DailyReflectionDetailView.as_view(), name='reflection_detail'),
    path('reflections/by-date/', views.ReflectionsByDateView.as_view(), name='reflections_by_date'),
    path('reflections/by-habit/<int:habit_id>/', views.ReflectionsByHabitView.as_view(), name='reflections_by_habit'),
    path('weekly-reviews/', views.WeeklyReviewListCreateView.as_view(), name='weekly_review_list_create'),
    path('weekly-reviews/<int:pk>/', views.WeeklyReviewDetailView.as_view(), name='weekly_review_detail'),
]
