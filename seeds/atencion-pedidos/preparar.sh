#!/bin/sh
# Deja «Atención y pedidos» de la empresa 1 (entorno local sembrado) como lo necesitan los videos:
# plano conocido, carta de restaurante, Cocina y Bar, pedidos en cada estado y un pedido y una
# reseña por el QR de Mesa 2. Usa los scripts de Germiva-api (GERMIVA_API, por omisión ../../Germiva-api).
# Con el argumento «funciones» además deja la Mesa 6 abierta por el mesero de prueba (video 06).
# Imprime en la salida estándar SOLO el token del QR de Mesa 2 (para "guardar_en").
set -e
API="${GERMIVA_API:-$(cd "$(dirname "$0")/../../../.." && pwd)/Germiva-api}"
cd "$API"
# Una base recién cargada trae el módulo apagado para la empresa: se activa primero.
docker exec -i germiva-dev-mysql mysql -uroot germiva -e \
  "INSERT INTO service_order_companies (company_id, enabled) VALUES (1, 1) ON DUPLICATE KEY UPDATE enabled=1"
node tests/qa/editor-plano/harness.mjs operation >&2
if [ "${1:-}" = "funciones" ]; then
  node tests/qa/editor-plano/restaurante.mjs --mesero >&2
else
  node tests/qa/editor-plano/restaurante.mjs >&2
fi
# El aviso «Configuración incompleta» de la empresa no es del tema: se marca como visto.
docker exec -i germiva-dev-mysql mysql -uroot germiva -e \
  "UPDATE user_company_preferences SET incomplete_config_notice_seen_at=NOW() WHERE user_id=1 AND company_id=1"
docker exec -i germiva-dev-mysql mysql -uroot germiva -N -e \
  "SELECT token FROM service_point_codes WHERE company_id=1 AND location_id=0 AND point_id='00000000-0000-4000-8000-000000000102' AND token IS NOT NULL LIMIT 1"
