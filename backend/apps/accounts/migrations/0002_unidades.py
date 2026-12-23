from django.db import migrations

UNIDADES = [
    # code, name, código de la unidad en Capital Humano
    ("TS", "Technical Services", "GPA-TEC-01.01"),
    ("IS", "Industrial Services", "GPA-ADV-01.08"),
]


def crear(apps, schema_editor):
    BusinessUnit = apps.get_model("accounts", "BusinessUnit")
    for code, name, cchh in UNIDADES:
        BusinessUnit.objects.create(code=code, name=name, cchh_unit_code=cchh, folio_prefix=code)


class Migration(migrations.Migration):
    dependencies = [("accounts", "0001_initial")]
    operations = [migrations.RunPython(crear, migrations.RunPython.noop)]
