from rest_framework import serializers
from rest_framework.generics import RetrieveAPIView

from .models import BusinessUnit, User


class UnidadSerializer(serializers.ModelSerializer):
    class Meta:
        model = BusinessUnit
        fields = ["code", "name"]


class YoSerializer(serializers.ModelSerializer):
    role_name = serializers.CharField(source="get_role_display")
    business_unit = UnidadSerializer(allow_null=True)

    class Meta:
        model = User
        fields = ["id", "username", "first_name", "last_name", "role", "role_name", "business_unit"]


class YoView(RetrieveAPIView):
    """La cuenta en sesión, con su rol y unidad en Soporte."""

    serializer_class = YoSerializer

    def get_object(self):
        return self.request.user
