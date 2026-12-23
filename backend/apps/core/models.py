import uuid

from django.db import models
from django.utils import timezone


class SoftDeleteQuerySet(models.QuerySet):
    def delete(self):
        return self.update(is_deleted=True, deleted_at=timezone.now())


class SoftDeleteManager(models.Manager.from_queryset(SoftDeleteQuerySet)):
    def get_queryset(self):
        return super().get_queryset().filter(is_deleted=False)


class BaseAuditModel(models.Model):
    """Base de las tablas operativas: UUID, quién y cuándo, y borrado lógico."""

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    created_by = models.ForeignKey("accounts.User", models.PROTECT, null=True, blank=True, related_name="+")
    created_at = models.DateTimeField(auto_now_add=True)
    updated_by = models.ForeignKey("accounts.User", models.PROTECT, null=True, blank=True, related_name="+")
    updated_at = models.DateTimeField(auto_now=True)
    is_deleted = models.BooleanField(default=False)
    deleted_by = models.ForeignKey("accounts.User", models.PROTECT, null=True, blank=True, related_name="+")
    deleted_at = models.DateTimeField(null=True, blank=True)

    objects = SoftDeleteManager()  # sin borrados
    all_objects = models.Manager()

    class Meta:
        abstract = True

    def delete(self, by=None, **kwargs):
        self.is_deleted, self.deleted_by, self.deleted_at = True, by, timezone.now()
        self.save(update_fields=["is_deleted", "deleted_by", "deleted_at"])


VIGENTE = models.Q(is_deleted=False)  # condición de los únicos: un borrado no impide volver a registrar
