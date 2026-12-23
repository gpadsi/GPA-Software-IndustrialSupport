"""Pruebas de la base del proyecto. Cada una cita el criterio que comprueba."""
import uuid
from datetime import timedelta

from django.db import IntegrityError, transaction
from django.test import TestCase
from django.utils import timezone
from rest_framework import serializers, viewsets
from rest_framework.permissions import IsAuthenticated
from rest_framework.test import APIRequestFactory, force_authenticate

from apps.accounts.models import BusinessUnit, User
from apps.catalog.models import Contact, Customer, Machine, MachineType, Part, Plant, ServiceType, StatusReason
from apps.core.viewsets import AuditMixin
from apps.portal.models import ServiceRequest
from apps.tickets.models import Attachment, ServiceRecord, ServiceRecordHelper, ServiceRecordPart, Ticket


def crear_usuario(username="tecnico", unidad="TS", **extra):
    return User.objects.create(
        id=uuid.uuid4(), external_id=uuid.uuid4(), username=username, first_name="Ana", last_name="Prueba",
        business_unit=BusinessUnit.objects.get(code=unidad), synced_at=timezone.now(), **extra,
    )


def crear_maquina(serie="S-1"):
    cliente = Customer.objects.create(name="Cliente ficticio")
    planta = Plant.objects.create(customer=cliente, name="Planta 1", city="Torreón")
    return Machine.objects.create(
        plant=planta, machine_type=MachineType.objects.first(), brand="GPA", model="C1", serial_number=serie
    )


def crear_ticket(**extra):
    datos = {
        "business_unit": BusinessUnit.objects.get(code="TS"), "folio": "TS-000001", "origin": "phone",
        "description": "No enciende", "last_activity_at": timezone.now(),
    }
    return Ticket.objects.create(**{**datos, **extra, "machine": extra.get("machine") or crear_maquina()})


class CustomerSerializer(serializers.ModelSerializer):
    class Meta:
        model = Customer
        fields = ["id", "name"]


class CustomerViewSet(AuditMixin, viewsets.ModelViewSet):
    queryset = Customer.objects.all()
    serializer_class = CustomerSerializer
    permission_classes = [IsAuthenticated]


class BaseTests(TestCase):
    def rechaza(self, crear):
        with self.assertRaises(IntegrityError), transaction.atomic():
            crear()

    def test_st19_ca1_salud(self):
        r = self.client.get("/api/soporte/salud/")
        self.assertEqual((r.status_code, r.json()), (200, {"estado": "ok"}))

    def test_st19_ca2_unidades_y_catalogos_iniciales(self):
        self.assertEqual(
            dict(BusinessUnit.objects.values_list("code", "cchh_unit_code")),
            {"TS": "GPA-TEC-01.01", "IS": "GPA-ADV-01.08"},
        )
        self.assertEqual(StatusReason.objects.filter(kind="pause").count(), 4)
        self.assertEqual(StatusReason.objects.filter(kind="cancel").count(), 4)
        self.assertTrue(MachineType.objects.exists() and ServiceType.objects.exists())

    def test_usuario_sin_contrasena(self):  # B-0503: la valida Capital Humano
        self.assertNotIn("password", [f.name for f in User._meta.get_fields()])

    def _llamar(self, metodo, accion, usuario, datos=None, **kw):
        peticion = getattr(APIRequestFactory(), metodo)("/", datos, format="json")
        if usuario:
            force_authenticate(peticion, usuario)
        return CustomerViewSet.as_view({metodo: accion})(peticion, **kw)

    def test_st19_ca3_quien_y_cuando(self):
        ana, luis = crear_usuario("ana"), crear_usuario("luis")
        r = self._llamar("post", "create", ana, {"name": "Uno"})
        self.assertEqual(r.status_code, 201)
        c = Customer.objects.get()
        self.assertEqual((c.created_by, c.updated_by), (ana, ana))
        self._llamar("patch", "partial_update", luis, {"name": "Dos"}, pk=c.pk)
        antes = c.updated_at
        c.refresh_from_db()
        self.assertEqual((c.name, c.created_by, c.updated_by), ("Dos", ana, luis))
        self.assertGreater(c.updated_at, antes)

    def test_st19_ca3_borrado_logico(self):
        ana = crear_usuario()
        c = Customer.objects.create(name="Uno")
        self.assertEqual(self._llamar("delete", "destroy", ana, pk=c.pk).status_code, 204)
        self.assertFalse(Customer.objects.exists())
        borrado = Customer.all_objects.get()
        self.assertTrue(borrado.is_deleted and borrado.deleted_at)
        self.assertEqual(borrado.deleted_by, ana)
        Customer.objects.create(name="Dos")
        Customer.objects.all().delete()  # también en bloque
        self.assertEqual(Customer.all_objects.filter(is_deleted=True).count(), 2)

    def test_sin_sesion_no_entra(self):
        self.assertIn(self._llamar("get", "list", None).status_code, (401, 403))

    def test_maquina_unica_salvo_borrada(self):
        m = crear_maquina()
        otra = dict(plant=m.plant, machine_type=m.machine_type, brand=m.brand, model=m.model, serial_number="S-1")
        self.rechaza(lambda: Machine.objects.create(**otra))
        m.delete()
        Machine.objects.create(**otra)

    def test_contacto_correo_unico_y_portal(self):
        planta = crear_maquina().plant
        base = {"customer": planta.customer, "plant": planta, "name": "Eva"}
        Contact.objects.create(**base, email="eva@ejemplo.test", portal_access=True)
        self.rechaza(lambda: Contact.objects.create(**base, email="EVA@ejemplo.test"))
        self.rechaza(lambda: Contact.objects.create(**base, portal_access=True))
        Contact.objects.create(**base)
        Contact.objects.create(**base)  # varios sin correo

    def test_reglas_de_ticket_e_intervencion(self):
        t, ana, ahora = crear_ticket(), crear_usuario(), timezone.now()
        self.assertEqual((t.status, t.priority), ("open", "high"))
        self.rechaza(lambda: crear_ticket(machine=t.machine))  # folio repetido
        self.rechaza(lambda: Ticket.objects.filter(pk=t.pk).update(status="closed"))  # sin conformidad
        Ticket.objects.filter(pk=t.pk).update(status="closed", conformity_name="Eva", conformity_date=ahora.date())
        base = dict(ticket=t, service_type=ServiceType.objects.first(), modality="remote", responsible_technician=ana,
                    start_at=ahora, result="resolved")
        self.rechaza(lambda: ServiceRecord.objects.create(**base, end_at=ahora - timedelta(hours=1)))
        s = ServiceRecord.objects.create(**base)
        s.helpers.add(crear_usuario("luis"))
        self.assertEqual(ServiceRecordHelper.objects.count(), 1)
        parte = Part.objects.create(part_number="P-1", name="Banda")
        self.rechaza(lambda: ServiceRecordPart.objects.create(service_record=s, part=parte, quantity=0))

    def test_adjunto_y_solicitud_con_origen(self):
        maquina = crear_maquina()
        contacto = Contact.objects.create(customer=maquina.plant.customer, plant=maquina.plant, name="Eva")
        self.rechaza(lambda: Attachment.objects.create(file="x.jpg", original_name="x", content_type="image/jpeg", size_bytes=1))
        self.rechaza(lambda: ServiceRequest.objects.create(contact=contacto, description="Falla"))
        ServiceRequest.objects.create(contact=contacto, description="Falla", machine=maquina)
