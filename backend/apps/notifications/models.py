from django.db import models


class Notification(models.Model):
    class Kind(models.TextChoices):
        ASSIGNED = "assigned", "Ticket asignado"
        HELPER_ADDED = "helper_added", "Agregado como ayudante"
        STATUS_CHANGED = "status_changed", "Cambio de estatus"
        FOLLOW_UP = "follow_up", "Requiere seguimiento"
        NEW_REQUEST = "new_request", "Solicitud nueva"

    user = models.ForeignKey("accounts.User", models.PROTECT, related_name="notifications")
    kind = models.CharField(max_length=20, choices=Kind)
    ticket = models.ForeignKey("tickets.Ticket", models.PROTECT, null=True, blank=True, related_name="+")
    service_request = models.ForeignKey("portal.ServiceRequest", models.PROTECT, null=True, blank=True, related_name="+")
    message = models.CharField(max_length=300)
    read_at = models.DateTimeField(null=True, blank=True)
    emailed_at = models.DateTimeField(null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "notifications"
