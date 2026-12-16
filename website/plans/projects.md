# Connect the Projects Page to the Backend Without Changing Its UI

## Summary

Load page content from `GET /api/v1/pages/projects` and published projects from `GET /api/v1/entries?kind=project&per_page=100` during server rendering.

Preserve the existing introduction, flagship card, two-column project grid, delivery section, CTA, Tailwind classes, spacing, animations, and responsive layout. Each request fails independently to its corresponding static fallback.

## Implementation Changes

### Data Loading and Models

- Add typed Projects page and project-summary models using the existing media, SEO, heading, card, CTA, technology, platform, category, and store-link shapes.
- Start both public requests concurrently and make no requests from child components.
- Handle timeouts, network failures, non-200 responses, invalid JSON, unpublished pages, and malformed individual projects safely.
- Keep the current static Projects content in source as the final fallback.

### Introduction and Delivery

- Map `content.intro` into the existing eyebrow badge, title, highlighted gradient text, and description.
- Split a configured eyebrow containing `·` or `|` across the badge’s two existing text positions; otherwise retain the static secondary label.
- Populate the existing highlight strip from `content.highlights`, ordered by `sort_order`, excluding hidden items, and using safe Material Symbol fallbacks.
- Map `content.delivery_steps` into the existing delivery cards using `icon_key`, title, and description.
- Populate the delivery heading from `section_headings.delivery_steps`.
- Preserve the existing alternating primary/secondary card colors by rendered position.
- Fall back to the complete matching static section when its configured list is missing, empty, or unusable.

### Flagship and Project Grid

- Select the flagship project in this order:
  1. First usable item in page-level `featured_projects`, preserving dashboard-selected order.
  2. First usable collection entry with `featured: true`, using the API’s ascending `sort_order`.
  3. Existing static Quran Institute flagship.
- Exclude the selected flagship project from the normal grid by ID or slug.
- Preserve the collection’s backend order, which places featured and higher-priority projects first.
- Map cover, accessible image text, title, summary, category, project type, platforms, technologies, and Android/iOS store links into the existing card positions.
- Generate platform labels and `data-categories` from project type, platforms, and category slug.
- Leave normal-card bullet lists empty for dynamic projects because the collection endpoint does not provide case-study outcomes; do not make one detail request per project.
- Ignore repository, demo, external, and unsupported store-link platforms because the current cards have no matching UI controls.
- Exclude individual projects without a usable cover or title. If no usable collection projects remain, render the complete current static grid.
- Render additional valid projects through the existing two-column grid without adding a new layout or project-detail route.

### CTA and Metadata

- Connect only `content.cta` to the existing `GetInTouchView`; global `shared_cta` remains unused.
- Use Projects page SEO for title, description, canonical URL, robots directives, Open Graph, Twitter metadata, and OG image.
- Use fallback order: Projects page SEO, Site Settings defaults, then current static Projects metadata.
- Continue using the configured Site Settings favicon with the current local fallback.
- Do not render `section_headings.featured_projects`, because the current flagship/grid area has no separate heading position.

## Interfaces

- Keep backend contracts unchanged:
  - `GET /api/v1/pages/projects`
  - `GET /api/v1/entries?kind=project&per_page=100`
- Render all backend descriptions as plain text.
- Components receive typed values and remain responsible only for presentation.

## Test Plan

- Test complete, partial, empty, malformed, unpublished, timeout, network-failure, and non-200 responses independently for both endpoints.
- Verify intro highlighting without duplicated text, eyebrow splitting, highlight ordering, hidden items, and icon fallbacks.
- Verify flagship precedence, featured ordering, grid deduplication, malformed-project filtering, and complete static fallbacks.
- Verify project cover, category, platform, technology, store-link, and `data-categories` mappings.
- Verify dynamic cards make no per-project detail requests and render no incorrect static bullets.
- Verify delivery ordering, headings, visibility, colors, and fallbacks.
- Verify Projects CTA changes while global `shared_cta` remains unused.
- Verify SEO precedence and server-rendered metadata.
- Run formatting, website tests, static analysis, and the Jaspr production build.
- Compare `/projects` at mobile, tablet, and desktop widths for visual regressions.

## Assumptions

- “Featured and higher in order” means featured projects take priority and lower `sort_order` values appear first.
- Only website code changes; backend, dashboard, database, and shared API package remain unchanged.
- No project-detail route is added.
- Existing UI structure and static resilience content remain unchanged.
