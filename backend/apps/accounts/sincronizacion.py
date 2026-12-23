"""Copia de los empleados con acceso a Soporte, desde la vista soporte_usuarios_v de Capital Humano."""
import psycopg
from django.conf import settings
from django.db import transaction
from django.utils import timezone
from psycopg.rows import dict_row

from .models import BusinessUnit, User

COLUMNAS = (
    "external_id, user_id, username, nombre, apellidos, correo, telefono, nomina, "
    "unidad_codigo, puesto, debe_cambiar_contrasena"
)


def leer_vista():
    with psycopg.connect(**settings.CCHH_DB, connect_timeout=10, row_factory=dict_row) as conexion:
        return conexion.execute(f"SELECT {COLUMNAS} FROM soporte_usuarios_v").fetchall()


def _unidad(codigo, unidades):
    """La unidad o la que contiene a la subunidad: GPA-TEC-01.01.02 pertenece a GPA-TEC-01.01."""
    for u in unidades:
        if codigo and (codigo == u.cchh_unit_code or codigo.startswith(u.cchh_unit_code + ".")):
            return u
    return None


def sincronizar_usuarios():
    """Aplica la foto completa de la vista, toda o nada. Devuelve (vigentes, desactivados)."""
    filas = leer_vista()
    if not filas:
        raise ValueError("la vista de Capital Humano llegó vacía; no se modificó a nadie")
    unidades, ahora = list(BusinessUnit.objects.all()), timezone.now()
    usuarios = [
        User(
            id=f["user_id"],
            external_id=f["external_id"],
            username=f["username"],
            first_name=f["nombre"],
            last_name=f["apellidos"] or "",
            email=f["correo"] or "",
            phone=f["telefono"] or "",
            payroll_number=f["nomina"] or "",
            job_title=f["puesto"] or "",
            business_unit=_unidad(f["unidad_codigo"], unidades),
            must_change_password=f["debe_cambiar_contrasena"],
            is_active=True,
            synced_at=ahora,
        )
        for f in filas
    ]
    # role queda fuera: se asigna en Soporte y una sincronización no debe pisarlo
    campos = [c.name for c in User._meta.concrete_fields if c.name not in ("id", "role")]
    with transaction.atomic():
        User.objects.bulk_create(usuarios, update_conflicts=True, unique_fields=["id"], update_fields=campos)
        bajas = User.objects.filter(is_active=True).exclude(id__in=[u.id for u in usuarios])
        return len(usuarios), bajas.update(is_active=False, synced_at=ahora)
