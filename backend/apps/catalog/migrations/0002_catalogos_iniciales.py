# Valores iniciales; después se administran desde la aplicación (ST-21).
# Tipos de máquina y de servicio son una propuesta por validar con TS e IS.
from django.db import migrations

TIPOS_MAQUINA = ["Sistema de corte", "Otro"]
TIPOS_SERVICIO = ["Correctivo", "Preventivo", "Diagnóstico", "Instalación", "Capacitación"]
MOTIVOS = {
    "pause": ["Espera de refacción", "Cliente no disponible", "Espera de autorización", "Otro"],
    "cancel": ["Irresoluble", "Cliente no autoriza costo", "Duplicado", "Otro"],
}


def crear(apps, schema_editor):
    for modelo, nombres in (("MachineType", TIPOS_MAQUINA), ("ServiceType", TIPOS_SERVICIO)):
        apps.get_model("catalog", modelo).objects.bulk_create(
            [apps.get_model("catalog", modelo)(name=n) for n in nombres]
        )
    StatusReason = apps.get_model("catalog", "StatusReason")
    StatusReason.objects.bulk_create([StatusReason(kind=k, name=n) for k, ns in MOTIVOS.items() for n in ns])


class Migration(migrations.Migration):
    dependencies = [("catalog", "0001_initial")]
    operations = [migrations.RunPython(crear, migrations.RunPython.noop)]
