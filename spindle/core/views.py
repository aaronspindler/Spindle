from django.db import DatabaseError, connection
from django.http import HttpRequest, HttpResponse, JsonResponse
from django.shortcuts import render
from django.views.decorators.http import require_safe


def database_ready() -> bool:
    try:
        with connection.cursor() as cursor:
            cursor.execute("SELECT EXISTS (SELECT FROM pg_extension WHERE extname = 'vector')")
            return bool(cursor.fetchone()[0])
    except DatabaseError:
        return False


@require_safe
def home(request: HttpRequest) -> HttpResponse:
    return render(request, "home.html", {"ready": database_ready()})


@require_safe
def health(request: HttpRequest) -> JsonResponse:
    if database_ready():
        return JsonResponse({"status": "ok"})
    return JsonResponse({"status": "unavailable"}, status=503)
