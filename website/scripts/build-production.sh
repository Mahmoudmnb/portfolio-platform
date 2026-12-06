#!/bin/sh
set -eu

cd "$(dirname "$0")/.."

production_api_url='https://api.mahmoudbannan.com/api/v1'

dart pub get --enforce-lockfile
jaspr build \
  --dart-define="API_BASE_URL=$production_api_url" \
  --dart-define=ANALYTICS_ENABLED=false

if grep -R -a -E 'API_BASE_URL=http://(localhost|127\.0\.0\.1|10\.0\.2\.2)|http://(localhost|127\.0\.0\.1|10\.0\.2\.2):[0-9]+/api/v1' build/jaspr >/dev/null 2>&1; then
  echo 'Production website artifact contains a localhost API URL.' >&2
  exit 1
fi

echo "Production website targets $production_api_url"
