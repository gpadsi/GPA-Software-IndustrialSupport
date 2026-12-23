# GPA Soporte Técnico

Sistema de tickets de servicio para Technical Services (TS) e Industrial Services (IS): registro del caso,
fallas, intervenciones, refacciones, cierre con conformidad del cliente, medición y portal de clientes.

Los empleados entran con su cuenta de Capital Humano; Soporte no guarda sus contraseñas.

- `backend/`: Django + DRF + PostgreSQL (API en el puerto 8001).
- `frontend/`: Flutter web (puerto 5174).

## Arranque local

Requiere Docker y Flutter.

```sh
./dev.sh        # base de datos, API y app web en http://localhost:5174
./dev.sh api    # solo base de datos y API (documentación en http://localhost:8001/api/soporte/docs/)
docker compose stop    # detener; nunca `down -v`, que borra la base de datos
```

La primera vez crea `.env` con claves propias.

## Usuarios

Se entra con el usuario y la contraseña de Capital Humano, que debe estar levantado (API en `CCHH_API_URL`). El navegador
inicia y renueva la sesión allá; la API de Soporte comprueba cada token con `GET /users/me/` y decide el acceso con su copia.

La copia viene de Capital Humano. El contenedor `soporte-jobs` los actualiza cada `SYNC_MINUTOS`; para hacerlo a mano:

```sh
docker compose exec soporte-jobs python manage.py sincronizar_usuarios
```

Requiere haber levantado Capital Humano al menos una vez (se usa su red de Docker) y los datos `CCHH_DB_*` en `.env`.

## Pruebas

```sh
docker compose exec soporte-api python manage.py test
docker compose exec soporte-api python manage.py makemigrations --check --dry-run
cd frontend && flutter analyze && flutter test
```

## Ramas y commits

- `dev` es la rama más adelantada: ahí se integra todo. La rama de producción está por definir.
- Rama de trabajo: `Desarrollador-Tema`, por ejemplo `Alonso-Login`.
- Commit breve: `desarrollador-caracteristica|fix|mejora: qué cambia`, por ejemplo `alonso-fix: folio repetido`.
