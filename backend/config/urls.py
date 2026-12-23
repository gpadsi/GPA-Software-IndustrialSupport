from django.conf import settings
from django.urls import path
from drf_spectacular.views import SpectacularAPIView, SpectacularSwaggerView
from rest_framework.permissions import AllowAny

from apps.accounts.views import YoView
from apps.core.views import SaludView

urlpatterns = [
    path("api/soporte/salud/", SaludView.as_view()),
    path("api/soporte/yo/", YoView.as_view()),
]

if settings.DEBUG:
    abierta = {"permission_classes": [AllowAny], "authentication_classes": []}
    urlpatterns += [
        path("api/soporte/schema/", SpectacularAPIView.as_view(**abierta), name="schema"),
        path("api/soporte/docs/", SpectacularSwaggerView.as_view(url_name="schema", **abierta)),
    ]
