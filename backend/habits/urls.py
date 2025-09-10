from django.urls import path
from . import views

app_name = 'habits'

urlpatterns = [
    path('', views.HabitListView.as_view(), name='habit_list'),
    path('<int:pk>/', views.HabitDetailView.as_view(), name='habit_detail'),
    path('progress/', views.UserHabitProgressListView.as_view(), name='user_progress'),
    path('progress/<int:habit_id>/', views.UserHabitProgressDetailView.as_view(), name='user_progress_detail'),
    path('initialize/', views.InitializeUserHabitsView.as_view(), name='initialize_habits'),
]
