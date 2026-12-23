import uuid

from django.db import models
from django.db.models.functions import Lower

from apps.core.models import VIGENTE, BaseAuditModel


class Customer(BaseAuditModel):
    name = models.CharField(max_length=200)
    rfc = models.CharField(max_length=13, blank=True)

    class Meta:
        db_table = "customers"

    def __str__(self):
        return self.name


class Plant(BaseAuditModel):
    customer = models.ForeignKey(Customer, models.PROTECT, related_name="plants")
    name = models.CharField(max_length=200)
    address_line_1 = models.CharField(max_length=200, blank=True)
    address_line_2 = models.CharField(max_length=200, blank=True)
    city = models.CharField(max_length=100)
    state = models.CharField(max_length=100, blank=True)
    country = models.CharField(max_length=100, default="México")

    class Meta:
        db_table = "plants"
        constraints = [models.UniqueConstraint("customer", "name", condition=VIGENTE, name="planta_unica_por_cliente")]

    def __str__(self):
        return self.name


class Contact(BaseAuditModel):
    customer = models.ForeignKey(Customer, models.PROTECT, related_name="contacts")
    plant = models.ForeignKey(Plant, models.PROTECT, related_name="contacts")
    name = models.CharField(max_length=200)
    job_title = models.CharField(max_length=200, blank=True)
    phone = models.CharField(max_length=50, blank=True)
    email = models.EmailField(null=True, blank=True)
    portal_access = models.BooleanField(default=False)

    class Meta:
        db_table = "contacts"
        constraints = [
            # sin distinguir mayúsculas: el correo es la llave para entrar al portal
            models.UniqueConstraint(Lower("email"), condition=VIGENTE, name="contacto_correo_unico"),
            models.CheckConstraint(
                condition=models.Q(portal_access=False) | (models.Q(email__isnull=False) & ~models.Q(email="")),
                name="portal_requiere_correo",
            ),
        ]

    def __str__(self):
        return self.name


class MachineType(models.Model):
    id = models.SmallAutoField(primary_key=True)
    name = models.CharField(max_length=100, unique=True)
    is_active = models.BooleanField(default=True)

    class Meta:
        db_table = "machine_types"

    def __str__(self):
        return self.name


class Machine(BaseAuditModel):
    class Ownership(models.TextChoices):
        CUSTOMER = "customer", "Del cliente"
        GPA_RENTAL = "gpa_rental", "GPA en renta"
        GPA_LOAN = "gpa_loan", "GPA en comodato"

    plant = models.ForeignKey(Plant, models.PROTECT, related_name="machines")
    machine_type = models.ForeignKey(MachineType, models.PROTECT)
    brand = models.CharField(max_length=100)
    model = models.CharField(max_length=100)
    submodel = models.CharField(max_length=100, blank=True)
    serial_number = models.CharField(max_length=100)
    part_number = models.CharField(max_length=100, blank=True)
    year = models.PositiveSmallIntegerField(null=True, blank=True)
    warranty_end_date = models.DateField(null=True, blank=True)
    ownership = models.CharField(max_length=20, choices=Ownership, default=Ownership.CUSTOMER)

    class Meta:
        db_table = "machines"
        constraints = [
            models.UniqueConstraint("serial_number", "brand", "model", condition=VIGENTE, name="maquina_unica")
        ]

    def __str__(self):
        return f"{self.brand} {self.model} ({self.serial_number})"


class ServiceType(models.Model):
    id = models.SmallAutoField(primary_key=True)
    name = models.CharField(max_length=100, unique=True)
    description = models.CharField(max_length=300, blank=True)
    is_active = models.BooleanField(default=True)

    class Meta:
        db_table = "service_types"

    def __str__(self):
        return self.name


class StatusReason(models.Model):
    class Kind(models.TextChoices):
        PAUSE = "pause", "Pausa"
        CANCEL = "cancel", "Cancelación"

    id = models.SmallAutoField(primary_key=True)
    kind = models.CharField(max_length=10, choices=Kind)
    name = models.CharField(max_length=100)
    is_active = models.BooleanField(default=True)

    class Meta:
        db_table = "status_reasons"
        constraints = [models.UniqueConstraint("kind", "name", name="motivo_unico_por_tipo")]

    def __str__(self):
        return self.name


class Part(models.Model):
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    part_number = models.CharField(max_length=100, unique=True)
    name = models.CharField(max_length=200)
    description = models.CharField(max_length=500, blank=True)
    unit_cost = models.DecimalField(max_digits=12, decimal_places=2, null=True, blank=True)
    is_active = models.BooleanField(default=True)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = "parts"

    def __str__(self):
        return f"{self.part_number} {self.name}"


class ImportBatch(models.Model):
    class Catalog(models.TextChoices):
        CUSTOMERS = "customers", "Clientes"
        MACHINES = "machines", "Máquinas"
        PARTS = "parts", "Refacciones"

    catalog = models.CharField(max_length=20, choices=Catalog)
    file_name = models.CharField(max_length=255)
    created_count = models.PositiveIntegerField()
    updated_count = models.PositiveIntegerField()
    created_by = models.ForeignKey("accounts.User", models.PROTECT, related_name="+")
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "import_batches"
