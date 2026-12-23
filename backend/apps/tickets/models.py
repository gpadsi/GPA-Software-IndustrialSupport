import uuid

from django.db import models
from django.db.models import F, Q

from apps.core.models import BaseAuditModel


class Ticket(BaseAuditModel):
    class Origin(models.TextChoices):
        PHONE = "phone", "Llamada"
        EMAIL = "email", "Correo"
        WHATSAPP = "whatsapp", "WhatsApp"
        SCHEDULED_VISIT = "scheduled_visit", "Visita programada"
        ON_SITE = "on_site", "Detectado en sitio"
        PORTAL = "portal", "Portal"

    class Status(models.TextChoices):
        OPEN = "open", "Abierto"
        IN_PROGRESS = "in_progress", "En proceso"
        PAUSED = "paused", "Pausado"
        COMPLETED = "completed", "Completado"
        CLOSED = "closed", "Cerrado"
        CANCELLED = "cancelled", "Cancelado"

    class Priority(models.TextChoices):
        CRITICAL = "critical", "Crítica"
        HIGH = "high", "Alta"
        MEDIUM = "medium", "Media"
        LOW = "low", "Baja"

    business_unit = models.ForeignKey("accounts.BusinessUnit", models.PROTECT)
    folio = models.CharField(max_length=10, unique=True)
    machine = models.ForeignKey("catalog.Machine", models.PROTECT, related_name="tickets")
    origin = models.CharField(max_length=20, choices=Origin)
    status = models.CharField(max_length=20, choices=Status, default=Status.OPEN)
    priority = models.CharField(max_length=10, choices=Priority, default=Priority.HIGH)
    description = models.TextField()
    responsible_technician = models.ForeignKey(
        "accounts.User", models.PROTECT, null=True, blank=True, related_name="tickets"
    )
    scheduled_date = models.DateField(null=True, blank=True)
    previous_ticket = models.ForeignKey("self", models.PROTECT, null=True, blank=True, related_name="following_tickets")
    last_activity_at = models.DateTimeField()  # base de «Requiere seguimiento», que se calcula y no se guarda
    follow_up_notified_at = models.DateTimeField(null=True, blank=True)
    conformity_name = models.CharField(max_length=200, blank=True)
    conformity_date = models.DateField(null=True, blank=True)
    conformity_contact = models.ForeignKey("catalog.Contact", models.PROTECT, null=True, blank=True, related_name="+")

    class Meta:
        db_table = "service_tickets"
        indexes = [models.Index(fields=["business_unit", "status"], name="ticket_unidad_estatus")]
        constraints = [
            models.CheckConstraint(
                condition=~Q(status="closed") | (~Q(conformity_name="") & Q(conformity_date__isnull=False)),
                name="cerrar_requiere_conformidad",
            )
        ]

    def __str__(self):
        return self.folio


class TicketStatusChange(models.Model):
    """Historial de estatus: solo se agrega, nunca se edita."""

    ticket = models.ForeignKey(Ticket, models.PROTECT, related_name="status_changes")
    from_status = models.CharField(max_length=20, choices=Ticket.Status, blank=True)  # vacío al crear
    to_status = models.CharField(max_length=20, choices=Ticket.Status)
    reason = models.ForeignKey("catalog.StatusReason", models.PROTECT, null=True, blank=True)
    note = models.TextField(blank=True)
    authorized_by_name = models.CharField(max_length=200, blank=True)
    changed_by_user = models.ForeignKey("accounts.User", models.PROTECT, null=True, blank=True, related_name="+")
    changed_by_contact = models.ForeignKey("catalog.Contact", models.PROTECT, null=True, blank=True, related_name="+")
    changed_at = models.DateTimeField()

    class Meta:
        db_table = "ticket_status_changes"
        ordering = ["changed_at", "id"]


class TicketIssue(BaseAuditModel):
    ticket = models.ForeignKey(Ticket, models.PROTECT, related_name="issues")
    description = models.TextField()
    error_code = models.CharField(max_length=100, blank=True)
    reported_by_customer = models.BooleanField(default=False)

    class Meta:
        db_table = "ticket_issues"


class ServiceRecord(BaseAuditModel):
    """Una intervención: una tarea, aunque dure varios días o sea remota."""

    class Modality(models.TextChoices):
        ON_SITE = "on_site", "En sitio"
        WORKSHOP = "workshop", "En taller"
        REMOTE = "remote", "Remota"

    class Result(models.TextChoices):
        DIAGNOSED = "diagnosed", "Diagnosticada"
        RESOLVING = "resolving", "En resolución"
        PARTIALLY_RESOLVED = "partially_resolved", "Parcialmente resuelta"
        RESOLVED = "resolved", "Resuelta"
        UNRESOLVED = "unresolved", "No resuelta"

    ticket = models.ForeignKey(Ticket, models.PROTECT, related_name="service_records")
    issue = models.ForeignKey(TicketIssue, models.PROTECT, null=True, blank=True, related_name="service_records")
    service_type = models.ForeignKey("catalog.ServiceType", models.PROTECT)
    modality = models.CharField(max_length=10, choices=Modality)
    responsible_technician = models.ForeignKey("accounts.User", models.PROTECT, related_name="service_records")
    helpers = models.ManyToManyField(
        "accounts.User", through="ServiceRecordHelper", related_name="helped_records", blank=True
    )
    start_at = models.DateTimeField()
    end_at = models.DateTimeField(null=True, blank=True)
    travel_hours = models.DecimalField(max_digits=5, decimal_places=2, null=True, blank=True)
    overtime_hours = models.DecimalField(max_digits=5, decimal_places=2, null=True, blank=True)
    hour_meter_reading = models.DecimalField(max_digits=10, decimal_places=1, null=True, blank=True)
    result = models.CharField(max_length=20, choices=Result)
    diagnosis = models.TextField(blank=True)
    root_cause = models.TextField(blank=True)
    work_performed = models.TextField(blank=True)
    tests_performed = models.TextField(blank=True)
    observations = models.TextField(blank=True)

    class Meta:
        db_table = "service_records"
        constraints = [
            models.CheckConstraint(condition=Q(end_at__isnull=True) | Q(end_at__gte=F("start_at")), name="fin_no_antes_de_inicio")
        ]


class ServiceRecordHelper(models.Model):
    pk = models.CompositePrimaryKey("service_record_id", "user_id")
    service_record = models.ForeignKey(ServiceRecord, models.CASCADE)
    user = models.ForeignKey("accounts.User", models.PROTECT)

    class Meta:
        db_table = "service_record_helpers"


class ServiceRecordPart(models.Model):
    class Status(models.TextChoices):
        USED = "used", "Usada"
        REQUESTED = "requested", "Solicitada"

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    service_record = models.ForeignKey(ServiceRecord, models.PROTECT, related_name="parts")
    part = models.ForeignKey("catalog.Part", models.PROTECT)
    quantity = models.PositiveIntegerField()
    status = models.CharField(max_length=10, choices=Status, default=Status.USED)
    unit_cost = models.DecimalField(max_digits=12, decimal_places=2, null=True, blank=True)  # copia del catálogo
    created_by = models.ForeignKey("accounts.User", models.PROTECT, null=True, related_name="+")
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = "service_record_parts"
        constraints = [models.CheckConstraint(condition=Q(quantity__gt=0), name="cantidad_mayor_que_cero")]


class Attachment(models.Model):
    """Foto de una falla o de una solicitud. Al aceptar la solicitud queda ligada a ambas."""

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    issue = models.ForeignKey(TicketIssue, models.PROTECT, null=True, blank=True, related_name="attachments")
    service_request = models.ForeignKey(
        "portal.ServiceRequest", models.PROTECT, null=True, blank=True, related_name="attachments"
    )
    file = models.FileField(upload_to="adjuntos/%Y/%m/", max_length=255)
    original_name = models.CharField(max_length=255)
    content_type = models.CharField(max_length=50)
    size_bytes = models.PositiveIntegerField()
    uploaded_by_user = models.ForeignKey("accounts.User", models.PROTECT, null=True, blank=True, related_name="+")
    uploaded_by_contact = models.ForeignKey("catalog.Contact", models.PROTECT, null=True, blank=True, related_name="+")
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "attachments"
        constraints = [
            models.CheckConstraint(
                condition=Q(issue__isnull=False) | Q(service_request__isnull=False), name="adjunto_con_origen"
            )
        ]


class ServiceSheetSend(models.Model):
    ticket = models.ForeignKey(Ticket, models.PROTECT, related_name="sheet_sends")
    recipients = models.TextField()
    sent_by = models.ForeignKey("accounts.User", models.PROTECT, related_name="+")
    sent_at = models.DateTimeField()

    class Meta:
        db_table = "service_sheet_sends"
