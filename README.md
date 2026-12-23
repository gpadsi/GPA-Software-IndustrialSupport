# GPA Soporte Técnico

Sistema de tickets de servicio para Technical Services (TS) e Industrial Services (IS): registro del caso,
fallas, intervenciones, refacciones, cierre con conformidad del cliente, medición y portal de clientes.

Los empleados entran con su cuenta de Capital Humano; Soporte no guarda sus contraseñas.

- `backend/`: Django + DRF + PostgreSQL (API en el puerto 8001).
- `frontend/`: Flutter web (puerto 5174).

## Ramas y commits

- `dev` es la rama más adelantada: ahí se integra todo. La rama de producción está por definir.
- Rama de trabajo: `Desarrollador-Tema`, por ejemplo `Alonso-Login`.
- Commit breve: `desarrollador-caracteristica|fix|mejora: qué cambia`, por ejemplo `alonso-fix: folio repetido`.
