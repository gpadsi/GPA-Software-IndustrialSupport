"""Sincronización de usuarios (ST-20)."""
import uuid
from io import StringIO
from unittest.mock import patch

import psycopg
from django.core.management import call_command
from django.core.management.base import CommandError
from django.db import connection
from django.test import SimpleTestCase, TestCase, override_settings

from . import sincronizacion
from .models import User


def fila(username, unidad="GPA-TEC-01.01", **extra):
    return {
        "external_id": uuid.uuid4(), "user_id": uuid.uuid4(), "username": username, "nombre": "Ana",
        "apellidos": "Prueba", "correo": None, "telefono": None, "nomina": "1", "unidad_codigo": unidad,
        "puesto": None, "debe_cambiar_contrasena": False, **extra,
    }


def sincronizar(*filas):
    with patch.object(sincronizacion, "leer_vista", return_value=list(filas)):
        return sincronizacion.sincronizar_usuarios()


class SincronizacionTests(TestCase):
    def test_st20_ca2_crea_y_actualiza_sin_tocar_el_rol(self):
        ana = fila("ana")
        self.assertEqual(sincronizar(ana), (1, 0))
        u = User.objects.get()
        self.assertEqual((u.id, u.role, u.is_active, u.email), (ana["user_id"], "technician", True, ""))
        User.objects.update(role="coordinator")
        sincronizar({**ana, "nombre": "Ana María", "correo": "ana@ejemplo.test", "debe_cambiar_contrasena": True})
        u.refresh_from_db()
        self.assertEqual(
            (u.first_name, u.email, u.must_change_password, u.role),
            ("Ana María", "ana@ejemplo.test", True, "coordinator"),
        )

    def test_st20_ca3_baja_y_regreso_con_su_rol(self):
        ana, luis = fila("ana"), fila("luis")
        sincronizar(ana, luis)
        User.objects.filter(username="ana").update(role="admin")
        self.assertEqual(sincronizar(luis), (1, 1))
        self.assertFalse(User.objects.get(username="ana").is_active)
        self.assertEqual(sincronizar(luis), (1, 0))  # no se vuelve a contar
        sincronizar(ana, luis)
        u = User.objects.get(username="ana")
        self.assertEqual((u.is_active, u.role), (True, "admin"))

    def test_st20_ca4_vista_vacia_o_error_no_cambia_nada(self):
        sincronizar(fila("ana"))
        antes = list(User.objects.values())
        fallas = [
            {"return_value": []},
            {"side_effect": psycopg.OperationalError("sin conexión\nDETAIL: dato personal")},
            {"return_value": [fila("nuevo"), fila("x" * 151)]},  # falla a la mitad: no entra ninguno
        ]
        for falla in fallas:
            with patch.object(sincronizacion, "leer_vista", **falla):
                with self.assertRaises(CommandError) as e:
                    call_command("sincronizar_usuarios")
            self.assertIn("No se sincronizaron", str(e.exception))
            self.assertNotIn("DETAIL", str(e.exception))
            self.assertEqual(list(User.objects.values()), antes)

    def test_st20_ca5_unidad_incluye_subunidades(self):
        casos = {
            "GPA-TEC-01.01": "TS", "GPA-TEC-01.01.02": "TS", "GPA-ADV-01.08.05": "IS",
            "GPA-TEC-01.011": None, "GPA-TEC-01": None, None: None,
        }
        sincronizar(*(fila(f"u{i}", codigo) for i, codigo in enumerate(casos)))
        for i, unidad in enumerate(casos.values()):
            u = User.objects.get(username=f"u{i}").business_unit
            self.assertEqual(u and u.code, unidad)

    def test_username_o_empleado_reutilizado_no_detiene_la_sincronizacion(self):
        ana = fila("ana")
        sincronizar(ana)
        sincronizar(fila("ana", external_id=ana["external_id"]))  # misma persona, cuenta nueva
        self.assertEqual(User.objects.filter(is_active=True).count(), 1)
        self.assertEqual(User.objects.count(), 2)

    def test_st20_ca1_a_mano_y_en_ciclo_aunque_falle(self):
        salida = StringIO()
        with patch.object(sincronizacion, "leer_vista", return_value=[fila("ana")]):
            call_command("sincronizar_usuarios", stdout=salida)
        self.assertIn("1 vigentes, 0 desactivados", salida.getvalue())

        class Alto(Exception):
            pass

        trabajos = "apps.core.management.commands.trabajos"
        with (
            patch.object(sincronizacion, "leer_vista", side_effect=[OSError("caída"), [fila("luis")]]),
            patch(f"{trabajos}.time.sleep", side_effect=[None, Alto]) as espera,
            patch(f"{trabajos}.connection.close"),
            override_settings(SYNC_MINUTOS=5),
            self.assertLogs("soporte.trabajos", "ERROR"),
            self.assertRaises(Alto),
        ):
            call_command("trabajos", stdout=StringIO())
        espera.assert_called_with(300)
        self.assertTrue(User.objects.filter(username="luis", is_active=True).exists())


class LecturaTests(SimpleTestCase):
    databases = {"default"}

    def test_lee_las_columnas_de_la_vista(self):
        """Contra PostgreSQL real, con las columnas que publica Capital Humano."""
        with connection.cursor() as c:
            c.execute("""CREATE VIEW soporte_usuarios_v AS SELECT gen_random_uuid() external_id,
                gen_random_uuid() user_id, 'ana' username, 'Ana' nombre, 'Prueba' apellidos, NULL correo,
                NULL telefono, '1' nomina, 'GPA' empresa_codigo, 'GPA' empresa_nombre, NULL unidad_codigo,
                NULL unidad_nombre, NULL puesto, false debe_cambiar_contrasena""")
        self.addCleanup(lambda: connection.cursor().execute("DROP VIEW soporte_usuarios_v"))
        d = connection.settings_dict
        dsn = {"host": d["HOST"], "dbname": d["NAME"], "user": d["USER"], "password": d["PASSWORD"]}
        with override_settings(CCHH_DB=dsn):
            self.assertEqual([f["username"] for f in sincronizacion.leer_vista()], ["ana"])
