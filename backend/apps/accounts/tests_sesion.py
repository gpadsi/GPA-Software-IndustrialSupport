"""Entrar con la cuenta de Capital Humano (ST-1)."""
import io
import json
import urllib.error
import uuid
from unittest.mock import patch

from django.core.cache import cache
from django.test import TestCase, override_settings

from apps.core.tests import crear_usuario

URLOPEN = "apps.accounts.autenticacion.urllib.request.urlopen"


@override_settings(CCHH_API_URL="http://cchh.test/api/v1", CCHH_API_HEADERS={})
class SesionTests(TestCase):
    def setUp(self):
        cache.clear()
        self.ana = crear_usuario("ana")

    def yo(self, cuenta=None, error=None, token="t1"):
        """Llama a /yo/ como si Capital Humano respondiera `cuenta` o `error`."""
        cuerpo = {"id": str(self.ana.id), "debe_cambiar_contrasena": False, **(cuenta or {})}
        with patch(URLOPEN, side_effect=error or (lambda *a, **k: io.BytesIO(json.dumps(cuerpo).encode()))) as self.cchh:
            return self.client.get("/api/soporte/yo/", headers={"Authorization": f"Bearer {token}"})

    def test_st1_ca1_ca6_entra_y_ve_nombre_rol_y_unidad(self):
        r = self.yo()
        self.assertEqual(r.status_code, 200)
        d = r.json()
        self.assertEqual((d["first_name"], d["role_name"], d["business_unit"]["code"]), ("Ana", "Técnico", "TS"))
        peticion = self.cchh.call_args[0][0]
        self.assertEqual(peticion.full_url, "http://cchh.test/api/v1/users/me/")
        self.assertEqual(peticion.get_header("Authorization"), "Bearer t1")

    def test_st1_ca2_sin_acceso(self):
        mensaje = "Tu cuenta no tiene acceso a Soporte Técnico. Solicítalo a Capital Humano"
        r = self.yo({"id": str(uuid.uuid4())})
        self.assertEqual((r.status_code, r.json()), (403, {"detail": mensaje, "code": "sin_acceso"}))
        self.assertEqual(self.yo(token="t2").status_code, 200)
        type(self.ana).objects.update(is_active=False)
        self.assertEqual(self.yo(token="t2").status_code, 403)  # aunque el token siga en caché

    def test_cu01_5b_sin_unidad_solo_entra_el_administrador(self):
        type(self.ana).objects.update(business_unit=None)
        r = self.yo()
        self.assertEqual((r.status_code, r.json()["detail"]), (403, "Tu cuenta no tiene unidad asignada en Soporte Técnico"))
        type(self.ana).objects.update(role="admin")
        self.assertIsNone(self.yo().json()["business_unit"])

    def test_st1_ca4_cambio_de_contrasena_pendiente(self):
        r = self.yo({"debe_cambiar_contrasena": True})
        self.assertEqual((r.status_code, r.json()["code"]), (403, "cambio_de_contrasena_requerido"))
        self.assertEqual(self.yo().status_code, 200)  # al cambiarla entra de inmediato con el mismo token

    def test_st1_ca5_token_vencido_da_401(self):
        r = self.yo(error=urllib.error.HTTPError("", 401, "", {}, None))
        self.assertEqual(r.status_code, 401)
        self.assertEqual(self.client.get("/api/soporte/yo/").status_code, 401)

    def test_capital_humano_no_responde(self):
        for error in (urllib.error.URLError("caído"), TimeoutError(), urllib.error.HTTPError("", 502, "", {}, None)):
            r = self.yo(error=error)
            self.assertEqual((r.status_code, "No se pudo validar" in r.json()["detail"]), (503, True))

    def test_un_token_comprobado_no_vuelve_a_preguntar(self):
        self.yo()
        self.assertEqual(self.yo(error=AssertionError("no debe llamar")).status_code, 200)
        self.yo(token="otro")
        self.cchh.assert_called_once()

    def test_salud_no_depende_de_la_sesion(self):
        self.assertEqual(self.client.get("/api/soporte/salud/", headers={"Authorization": "Bearer x"}).status_code, 200)
