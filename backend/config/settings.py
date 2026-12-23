"""Configuración única: lo que cambia entre local y servidor viene de variables de entorno (.env)."""
import os
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent.parent


def lista(nombre):
    return [v for v in os.environ.get(nombre, "").split(",") if v]


DEBUG = os.environ.get("DJANGO_DEBUG") == "1"
SECRET_KEY = os.environ["DJANGO_SECRET_KEY"]
ALLOWED_HOSTS = lista("DJANGO_ALLOWED_HOSTS")
CORS_ALLOWED_ORIGINS = lista("CORS_ALLOWED_ORIGINS")

# Sin django.contrib.auth a propósito: los usuarios y sus contraseñas viven en Capital Humano.
INSTALLED_APPS = [
    "corsheaders",
    "rest_framework",
    "drf_spectacular",
    "apps.core",
    "apps.accounts",
    "apps.catalog",
    "apps.tickets",
    "apps.portal",
    "apps.notifications",
]

MIDDLEWARE = [
    "django.middleware.security.SecurityMiddleware",
    "corsheaders.middleware.CorsMiddleware",  # antes de CommonMiddleware
    "django.middleware.common.CommonMiddleware",
    "django.middleware.clickjacking.XFrameOptionsMiddleware",
]

ROOT_URLCONF = "config.urls"
WSGI_APPLICATION = "config.wsgi.application"
TEMPLATES = [{"BACKEND": "django.template.backends.django.DjangoTemplates", "APP_DIRS": True}]

DATABASES = {
    "default": {
        "ENGINE": "django.db.backends.postgresql",
        "NAME": os.environ["POSTGRES_DB"],
        "USER": os.environ["POSTGRES_USER"],
        "PASSWORD": os.environ["POSTGRES_PASSWORD"],
        "HOST": os.environ.get("POSTGRES_HOST", "soporte-db"),
        "PORT": os.environ.get("POSTGRES_PORT", "5432"),
    }
}
# Lectura de usuarios de Capital Humano, con el rol sync_reader (solo ve la vista soporte_usuarios_v)
CCHH_DB = {
    "host": os.environ.get("CCHH_DB_HOST", "capital-humano-db"),
    "dbname": os.environ.get("CCHH_DB_NAME", ""),
    "user": "sync_reader",
    "password": os.environ.get("CCHH_DB_PASSWORD", ""),
}
# API de Capital Humano por su URL pública; en local hay que indicar el host que ella acepta
CCHH_API_URL = os.environ.get("CCHH_API_URL", "")
CCHH_API_HEADERS = {"Host": h} if (h := os.environ.get("CCHH_API_HOST")) else {}
SYNC_MINUTOS = float(os.environ.get("SYNC_MINUTOS", "5"))
DEFAULT_AUTO_FIELD = "django.db.models.BigAutoField"

LANGUAGE_CODE = "es-mx"
TIME_ZONE = "America/Mexico_City"
USE_I18N = True
USE_TZ = True

MEDIA_ROOT = BASE_DIR / "media"

REST_FRAMEWORK = {
    "DEFAULT_AUTHENTICATION_CLASSES": ["apps.accounts.autenticacion.SesionCapitalHumano"],
    "DEFAULT_PERMISSION_CLASSES": ["rest_framework.permissions.IsAuthenticated"],
    "UNAUTHENTICATED_USER": None,
    "DEFAULT_RENDERER_CLASSES": ["rest_framework.renderers.JSONRenderer"],
    "DEFAULT_SCHEMA_CLASS": "drf_spectacular.openapi.AutoSchema",
}
SPECTACULAR_SETTINGS = {
    "TITLE": "Soporte Técnico API",
    "VERSION": "0.1.0",
    "SERVE_INCLUDE_SCHEMA": False,
}
