"""Sesión con la cuenta de Capital Humano: cada token se comprueba allá; aquí no hay contraseñas ni claves."""
import hashlib
import json
import urllib.error
import urllib.request

from django.conf import settings
from django.core.cache import cache
from drf_spectacular.extensions import OpenApiAuthenticationExtension
from rest_framework.authentication import BaseAuthentication, get_authorization_header
from rest_framework.exceptions import APIException, AuthenticationFailed, PermissionDenied

from .models import User

SIN_ACCESO = "Tu cuenta no tiene acceso a Soporte Técnico. Solicítalo a Capital Humano"
SIN_UNIDAD = "Tu cuenta no tiene unidad asignada en Soporte Técnico"
CACHE_SEGUNDOS = 120  # un token ya comprobado se acepta este tiempo sin volver a preguntar


class CapitalHumanoNoDisponible(APIException):
    status_code = 503
    default_detail = "No se pudo validar tu cuenta. Intenta de nuevo en unos minutos"


def _rechazo(mensaje, codigo):
    return PermissionDenied({"detail": mensaje, "code": codigo})


def consultar_cuenta(token):
    """GET /users/me/ de Capital Humano: id y si debe cambiar su contraseña."""
    peticion = urllib.request.Request(
        f"{settings.CCHH_API_URL}/users/me/", headers={"Authorization": f"Bearer {token}", **settings.CCHH_API_HEADERS}
    )
    try:
        with urllib.request.urlopen(peticion, timeout=10) as r:
            return json.load(r)
    except urllib.error.HTTPError as e:
        if e.code == 401:
            raise AuthenticationFailed("Tu sesión ha caducado. Inicia sesión nuevamente") from None
        raise CapitalHumanoNoDisponible from e
    except (OSError, ValueError) as e:
        raise CapitalHumanoNoDisponible from e


class SesionCapitalHumano(BaseAuthentication):
    def authenticate_header(self, request):
        return "Bearer"  # con esto DRF responde 401, que es lo que hace renovar la sesión al cliente

    def authenticate(self, request):
        partes = get_authorization_header(request).split()
        if len(partes) != 2 or partes[0].lower() != b"bearer":
            return None
        token = partes[1].decode("latin-1")
        llave = "sesion:" + hashlib.sha256(partes[1]).hexdigest()
        user_id = cache.get(llave)
        if user_id is None:
            cuenta = consultar_cuenta(token)
            if cuenta["debe_cambiar_contrasena"]:
                raise _rechazo("Debes cambiar tu contraseña antes de continuar.", "cambio_de_contrasena_requerido")
            user_id = cuenta["id"]
            cache.set(llave, user_id, CACHE_SEGUNDOS)
        # El acceso, el rol y la unidad se leen siempre de la base: un cambio aplica en la siguiente petición
        user = User.objects.select_related("business_unit").filter(id=user_id, is_active=True).first()
        if user is None:
            raise _rechazo(SIN_ACCESO, "sin_acceso")
        if user.business_unit is None and user.role != User.Role.ADMIN:
            raise _rechazo(SIN_UNIDAD, "sin_acceso")
        return user, None


class _EsquemaSesion(OpenApiAuthenticationExtension):
    target_class = SesionCapitalHumano
    name = "Sesión de Capital Humano"

    def get_security_definition(self, auto_schema):
        return {"type": "http", "scheme": "bearer"}
