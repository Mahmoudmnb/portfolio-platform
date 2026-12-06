# Brothers-Tech website

The Brothers-Tech portfolio rebuilt as a statically generated Jaspr application.

The page structure is made from Dart/Jaspr components, custom styles use Jaspr
`StyleRule` objects, and all browser interactions are implemented in Dart. The
`web/` directory contains only public images and favicons.

## Run locally

```sh
jaspr serve \
  --dart-define=API_BASE_URL=https://api.mahmoudbannan.com/api/v1 \
  --dart-define=ANALYTICS_ENABLED=false
```

The website development server is available at `http://localhost:8080`, but
all content requests go to the deployed backend at
`https://api.mahmoudbannan.com/api/v1`.

## Production build

```sh
./scripts/build-production.sh
```

The generated site is written to `build/jaspr/`.

`API_BASE_URL` must use HTTP(S) and end in `/api/v1`. Analytics remains off
unless it is explicitly enabled after the applicable consent requirements are
addressed. The backend must include the website's exact origin in
`SITE_ORIGINS`. Never put an administrator token in website source or build
configuration.

The tracked production example is in `config/production.example.json`. The
production build script passes the deployed API URL explicitly and checks the
generated artifact for accidental localhost API configuration.

## Regenerating the converted components

The conversion utilities read the original sibling project and emit Dart source:

```sh
dart run tool/import_legacy_pages.dart
dart run tool/import_tailwind_theme.dart
dart format lib/components/generated lib/styles/tailwind_theme.g.dart
```

The application never reads or renders the original HTML at runtime.
