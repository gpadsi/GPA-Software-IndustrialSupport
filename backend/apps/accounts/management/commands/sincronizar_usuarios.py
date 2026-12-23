from django.core.management.base import BaseCommand, CommandError

from apps.accounts.sincronizacion import sincronizar_usuarios


class Command(BaseCommand):
    help = "Actualiza los usuarios de Soporte con los empleados que tienen acceso en Capital Humano."

    def handle(self, *args, **options):
        try:
            vigentes, bajas = sincronizar_usuarios()
        except Exception as e:
            # solo la primera línea: el detalle de PostgreSQL puede traer datos personales
            motivo = (str(e).splitlines() or [""])[0]
            raise CommandError(f"No se sincronizaron los usuarios ({type(e).__name__}): {motivo}") from None
        self.stdout.write(f"Usuarios sincronizados: {vigentes} vigentes, {bajas} desactivados.")
