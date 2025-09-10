from django.urls import path
from . import views

app_name = 'users'

urlpatterns = [
    path('register/', views.RegisterView.as_view(), name='register'),
    path('me/', views.UserProfileView.as_view(), name='profile'),
    path('me/update/', views.UpdateProfileView.as_view(), name='update_profile'),
    path('stats/', views.UserStatsView.as_view(), name='user_stats'),
]
