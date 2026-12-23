import logging
import time

from django.conf import settings
from django.core.management import call_command
from django.core.management.base import BaseCommand, CommandError
from django.db import connection

log = logging.getLogger("soporte.trabajos")


class Command(BaseCommand):
    help = "Ejecuta en ciclo las tareas periódicas. Lo corre el contenedor soporte-jobs."

    def handle(self, *args, **options):
        while True:
            try:
                call_command("sincronizar_usuarios", stdout=self.stdout)
            except CommandError as e:
                log.error("%s", e)  # el ciclo sigue: se reintenta en la próxima vuelta
            connection.close()  # si la base se reinició, la siguiente vuelta abre otra conexión
            time.sleep(settings.SYNC_MINUTOS * 60)
