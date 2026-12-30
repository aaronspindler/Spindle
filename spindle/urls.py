from django.contrib import admin
from django.urls import path

from spindle.core import views

admin.site.site_header = "Spindle"
urlpatterns = [
    path("", views.home, name="home"),
    path("health/", views.health, name="health"),
    path("admin/", admin.site.urls),
]
