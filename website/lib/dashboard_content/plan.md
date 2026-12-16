<proposed_plan>
# Website Site Settings Integration Plan

## Summary

Connect the existing Jaspr website components to the complete Site Settings payload managed by the dashboard screen. Change only `website/`; do not modify the dashboard, backend, database, or shared API package.

The dashboard saves Site Settings as one complete document, grouped into Studio, Branding, Navigation and social links, Footer and calls to action, and Search appearance. The website will consume those existing values from `GET /api/v1/site-settings`.

## Website Data Model

Replace raw settings maps with typed website models for:

- Studio details: site title, tagline, introduction, contact email, availability, phone, location, and availability text.
- Branding: default, light, and dark logos plus favicon.
- Navigation and social links, including sort order and new-tab behavior where provided.
- Footer: description, copyright, established year, footer links, and practice links.
- Shared CTA: eyebrow, title, description, button label, and button URL.
- Legal links: Privacy Policy, Terms, and Security Policy URLs.
- Default SEO title and description.

All newly added API fields remain nullable so older or partially configured settings do not break website rendering.

## Existing Component Connections

### Header and branding

Update the existing header to:

- Use `site_title`.
- Use the configured light/dark logo in the existing brand area when available.
- Fall back to the site-title text when no usable logo is returned.
- Render the dashboard-managed navigation in API order.
- Preserve the existing page-selection behavior.
- Honor internal and external URLs and `open_in_new_tab`.

Do not add a new header or navigation component.

### Footer

Update the existing footer to render:

- Footer description.
- Navigation links from the separate Navigation setting.
- Practice links, including the two `/services` links from `site_settings.md`.
- Visible social links.
- Optional Footer Links only when the dashboard array contains items.
- Copyright text and established year.
- Legal links only when a real non-empty URL exists.

Remove the static `#` legal destinations. Empty Privacy, Terms, and Security fields must produce no legal-link elements.

Honor visibility, ordering, and new-tab behavior. External/new-tab links must use safe `target` and `rel` attributes.

### Existing Shared CTA

Connect `shared_cta` to the existing `GetInTouchView` call-to-action component:

- Eyebrow → existing CTA badge.
- Title → existing CTA heading.
- Description → existing CTA paragraph.
- Button label and URL → existing CTA button.
- Keep the current component copy as its fallback if Shared CTA is null, malformed, or the settings request fails.
- Do not create a new CTA component.
- Keep backend page-specific CTA sections unchanged; this task only makes existing `GetInTouchView` instances use the shared setting.

### Metadata

Update the existing metadata component to:

- Continue preferring published page-specific SEO.
- Use Site Settings’ default SEO title and description when page SEO cannot be loaded.
- Continue using the backend favicon when available.
- Retain the current hard-coded metadata only as the final API-failure fallback.

### Unused Studio fields

Parse contact email, phone, location, availability, availability text, tagline, and introduction, but do not invent new website sections for them.

Only connect one of these values when an existing component already displays the same information. Page hero copy remains controlled by page content rather than being replaced by Site Settings tagline or introduction.

## Tests and Acceptance

Add website tests covering the exact dashboard wire shape:

- Complete parsing of all Site Settings sections.
- Footer and practice-link ordering.
- Visible and hidden link handling.
- Internal links and new-tab links.
- Null branding, footer, CTA, and legal sections.
- Empty legal URLs producing no legal links.
- Shared CTA values appearing in the existing `GetInTouchView`.
- Existing CTA fallback when Shared CTA is unavailable.
- Default SEO fallback and backend favicon selection.
- Malformed API data falling back without crashing the page.

Run Dart formatting, static analysis, website unit tests, and the production Jaspr build.

Acceptance requires:

- The configured footer description, copyright, and established year appear.
- Both practice links navigate to `/services`.
- Empty Footer Links and Legal Links render nothing.
- Navigation, social links, logos, and favicon reflect the dashboard settings.
- The existing Get In Touch component displays Shared CTA values where that component is already used.
- Page-specific CTAs continue working.
- API failure leaves the existing website usable through static fallbacks.
- No dashboard, backend, shared-package, or production-data changes occur.
</proposed_plan>