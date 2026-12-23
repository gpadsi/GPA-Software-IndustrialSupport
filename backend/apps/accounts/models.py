from django.db import models


class BusinessUnit(models.Model):
    id = models.SmallAutoField(primary_key=True)
    code = models.CharField(max_length=5, unique=True)
    name = models.CharField(max_length=100)
    cchh_unit_code = models.CharField(max_length=50, unique=True)
    folio_prefix = models.CharField(max_length=3)
    next_folio = models.PositiveIntegerField(default=1)  # se toma con select_for_update al crear ticket

    class Meta:
        db_table = "business_units"

    def __str__(self):
        return self.code


class User(models.Model):
    """Copia de los empleados con acceso (soporte_usuarios_v de Capital Humano). Sin contraseña.

    Aquí solo se edita `role`; lo demás lo escribe la sincronización.
    La única llave es `id`: un usuario inactivo puede compartir username o empleado con uno vigente,
    y eso no debe detener la sincronización.
    """

    class Role(models.TextChoices):
        TECHNICIAN = "technician", "Técnico"
        COORDINATOR = "coordinator", "Coordinador"
        UNIT_MANAGER = "unit_manager", "Jefe de unidad"
        ADMIN = "admin", "Administrador"

    id = models.UUIDField(primary_key=True)  # el mismo del usuario en Capital Humano
    external_id = models.UUIDField()  # Empleado.id de Capital Humano
    username = models.CharField(max_length=150)
    first_name = models.CharField(max_length=150)
    last_name = models.CharField(max_length=201)  # dos apellidos de 100 y un espacio
    email = models.CharField(max_length=254, blank=True)
    phone = models.CharField(max_length=50, blank=True)
    payroll_number = models.CharField(max_length=50, blank=True)
    job_title = models.CharField(max_length=200, blank=True)
    business_unit = models.ForeignKey(BusinessUnit, models.PROTECT, null=True, blank=True)
    role = models.CharField(max_length=20, choices=Role, default=Role.TECHNICIAN)
    is_active = models.BooleanField(default=True)
    must_change_password = models.BooleanField(default=False)
    synced_at = models.DateTimeField()

    is_authenticated = True  # lo pide IsAuthenticated de DRF

    class Meta:
        db_table = "users"

    def __str__(self):
        return f"{self.first_name} {self.last_name}".strip()
