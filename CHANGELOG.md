# Changelog
All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]
### Added
- (placeholder) Add `alias_field :q` global DSL for cross-model quick search.
- (placeholder) `distinct_on_root` option to deduplicate root records when joining `has_many` paths.
- (placeholder) Date shortcuts: `created_at__date`, `__today`, `__last_7d`.

### Changed
- (placeholder) Improve type casting diagnostics and error messages.

### Fixed
- (placeholder) Guard against ambiguous column names in multi-join ordering.

---

## [0.1.0] - 2025-09-28
### Added
- **FilterSet DSL** with per-model classes inferred from names:
  - `UserFilter` → `User`, `Profiles::UserFilter` → `Profiles::User`.
  - `fields`, `related_fields`, `orderable_fields`, and custom `filter :name`.
- **Operators** (DjangoFilter-style):
  - Comparisons: `__eq`, `__ne`, `__gt`, `__gte`, `__lt`, `__lte`
  - String matchers: `__contains`, `__startswith`, `__endswith`
  - Case-insensitive (Postgres): `__icontains`, `__istartswith`, `__iendswith`
  - Membership: `__in`, `__nin`
  - Null check: `__isnull`
  - Ranges: `__range=from,to` or `from..to`
- **Nested association paths**: `profile__city__icontains`, `company__name__eq`, with `LEFT OUTER JOIN` traversal.
- **Ordering** with multi-field and association support: `?ordering=-created_at,name` and `user__name`.
- **Pagination**:
  - Page mode: `?page=2&page_size=50`
  - Offset mode: `?limit=50&offset=100`
  - DRF-style envelope: `{ count, next, previous, results }`
- **Controller helper**: `api_index(Model, params, serializer: ...)`.
- **Generators**:
  - `shiboru:install` (creates initializer; optional Postgres `pg_trgm` migration with adapter guard).
  - `shiboru:filter` (scaffolds filter classes, namespaced aware).
- **Postgres-friendly** `ILIKE` for case-insensitive matchers; docs for optional `pg_trgm` indexes.

### Fixed
- Railtie generator loading with robust `require_relative`.
- Model inference and error messages for misnamed filter classes.

### Security
- Whitelist-based filtering: only columns declared via `fields`/`related_fields`/`orderable_fields` are used (recommended to declare `related_fields` explicitly for strictness).

---

## Contributors
- Rishi Banerjee
