#!/bin/sh
# Arranca Soporte en local: base de datos y API en Docker, y la app web en http://localhost:5174
#   ./dev.sh         todo
#   ./dev.sh api     solo base de datos y API
set -e
cd "$(dirname "$0")"
if [ ! -f .env ]; then
  clave() { python3 -c "import secrets; print(secrets.token_urlsafe(48))"; }
  sed -e "s|^DJANGO_SECRET_KEY=$|DJANGO_SECRET_KEY=$(clave)|" -e "s|^POSTGRES_PASSWORD=$|POSTGRES_PASSWORD=$(clave)|" .env.example > .env
fi
docker compose up -d --build --wait
echo "API lista: http://localhost:8001/api/soporte/docs/"
[ "$1" = "api" ] && exit 0
command -v flutter >/dev/null || PATH="$HOME/development/flutter/bin:$PATH"
cd frontend
exec flutter run -d web-server --web-port 5174 --web-hostname localhost
