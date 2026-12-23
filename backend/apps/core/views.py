from django.db import connection
from drf_spectacular.utils import extend_schema
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from rest_framework.views import APIView


class SaludView(APIView):
    """Responde solo si la API alcanza su base de datos."""

    authentication_classes = []
    permission_classes = [AllowAny]

    @extend_schema(responses={200: {"type": "object", "properties": {"estado": {"type": "string"}}}})
    def get(self, request):
        with connection.cursor() as c:
            c.execute("SELECT 1")
        return Response({"estado": "ok"})
