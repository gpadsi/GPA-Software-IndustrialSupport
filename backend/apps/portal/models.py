import uuid

from django.db import models
from django.db.models import Q


class ServiceRequest(models.Model):
    """Solicitud de un contacto. No es un ticket ni consume folio hasta que se acepta."""

    class Status(models.TextChoices):
        PENDING = "pending", "Pendiente"
        ACCEPTED = "accepted", "Aceptada"
        REJECTED = "rejected", "Rechazada"

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    contact = models.ForeignKey("catalog.Contact", models.PROTECT, related_name="requests")
    machine = models.ForeignKey("catalog.Machine", models.PROTECT, null=True, blank=True, related_name="+")
    machine_description = models.TextField(blank=True)
    description = models.TextField()
    status = models.CharField(max_length=10, choices=Status, default=Status.PENDING)
    rejection_reason = models.TextField(blank=True)
    ticket = models.OneToOneField(
        "tickets.Ticket", models.PROTECT, null=True, blank=True, related_name="service_request"
    )
    resolved_by = models.ForeignKey("accounts.User", models.PROTECT, null=True, blank=True, related_name="+")
    resolved_at = models.DateTimeField(null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "service_requests"
        constraints = [
            models.CheckConstraint(
                condition=Q(machine__isnull=False) | ~Q(machine_description=""), name="solicitud_con_maquina"
            )
        ]


class PortalLoginToken(models.Model):
    """Enlace de un solo uso. Se guarda la huella, nunca el token. `used_at` es también el registro de acceso."""

    contact = models.ForeignKey("catalog.Contact", models.PROTECT, related_name="login_tokens")
    token_hash = models.CharField(max_length=64, unique=True)
    created_at = models.DateTimeField(auto_now_add=True)
    expires_at = models.DateTimeField()
    used_at = models.DateTimeField(null=True, blank=True)
    ip_address = models.CharField(max_length=45, blank=True)

    class Meta:
        db_table = "portal_login_tokens"
