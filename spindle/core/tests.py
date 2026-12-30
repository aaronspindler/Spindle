from unittest.mock import patch

from django.core.exceptions import ImproperlyConfigured
from django.db import OperationalError, connection
from django.test import SimpleTestCase, TestCase
from django.urls import reverse

from spindle.settings import required


class ConfigurationTests(SimpleTestCase):
    def test_empty_secret_is_rejected(self) -> None:
        with patch.dict("os.environ", DJANGO_SECRET_KEY=""):
            with self.assertRaisesMessage(ImproperlyConfigured, "DJANGO_SECRET_KEY"):
                required("DJANGO_SECRET_KEY")

    def test_database_failure_does_not_leak_connection_details(self) -> None:
        with patch("spindle.core.views.connection") as db:
            db.cursor.side_effect = OperationalError("private connection details")
            response = self.client.get(reverse("health"))
        self.assertEqual(response.status_code, 503)
        self.assertEqual(response.json(), {"status": "unavailable"})

    def test_missing_vector_extension_prevents_readiness(self) -> None:
        with patch("spindle.core.views.connection") as db:
            db.cursor.return_value.__enter__.return_value.fetchone.return_value = (False,)
            self.assertEqual(self.client.get(reverse("health")).status_code, 503)

    def test_home_still_loads_when_database_is_unavailable(self) -> None:
        with patch("spindle.core.views.connection") as db:
            db.cursor.side_effect = OperationalError("private connection details")
            response = self.client.get(reverse("home"))
        self.assertContains(response, "Check the database and migrations")
        self.assertNotContains(response, "private connection details")

    def test_status_views_reject_writes(self) -> None:
        for name in ("home", "health"):
            with self.subTest(name=name):
                self.assertEqual(self.client.post(reverse(name)).status_code, 405)


class DatabaseTests(TestCase):
    def test_migration_enables_vector_distance(self) -> None:
        with connection.cursor() as cursor:
            cursor.execute("SELECT '[1,0]'::vector <-> '[1,1]'::vector")
            self.assertEqual(cursor.fetchone()[0], 1.0)

    def test_healthy_database(self) -> None:
        response = self.client.get(reverse("health"))
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json(), {"status": "ok"})

    def test_development_home(self) -> None:
        response = self.client.get(reverse("home"))
        self.assertContains(response, "Spindle")
        self.assertContains(response, "PostgreSQL and pgvector are ready")
