---
name: new-feature
description: Build a complete feature in this Flutter starter (domain, data, presentation, DI, typed route, l10n, tests) from the project scaffold, then finish every TODO(scaffold) until `make check` passes. Use when asked to add a feature, module or API-backed area such as orders, invoices or a profile.
argument-hint: <feature_snake_case> <EntityPascalCase> [API notes]
---

# New feature: $ARGUMENTS

## 1. Intake (one message, then wait)

Ask whether the user wants **quick** (a small feature, five answers) or
**detailed** (full API contracts) when the request does not say. Never
guess an API shape.

Quick:
1. Feature name (snake_case, plural for collections: `orders`) and entity
   (PascalCase singular: `Order`).
2. Scope in one sentence, and the main user flow.
3. Backend operations, or "none yet" (then build against a fake remote data
   source with the real interface, and say so).
4. Caching: which reads fall back to the cache when offline.
5. Navigation: where the feature is entered from, public or private
   (private by default), and what happens after success.

Detailed adds, for each endpoint: `METHOD /path`; extra headers; query
parameters with types; the request body; a real response sample (wrapped
in `data`? paginated with `meta`? nested objects?); the error body shape.

If a response holds tokens, passwords or personal data, ask whether it may
be cached at all (see `.claude/rules/security.md`).

## 1b. State your assumptions

Before generating, list what you derived: entity fields with types and
nullability, models for nested objects, use cases, routes and parameters,
ARB keys. Mark every guess with ⚠️ so the user can correct it.

## 2. Generate the skeleton

```
make feature name=<feature> entity=<Entity>
make gen
```
This creates a compiling list feature wired into DI, the router (`/<feature>`
under home) and both ARB files. `make structure` lists its `TODO(scaffold)`
markers: they are the checklist for step 3.

## 3. Finish it, inside out

1. **Domain**: real entity fields, typed for the app (`DateTime`, enums,
   `imageUrl`). One use case per operation, each with its repository
   method. Business rules go in use cases.
2. **Data**: the model mirrors the JSON sample exactly; `toEntity()` maps it.
   Set the endpoint constants. Paginated endpoint: a page model whose
   `toEntity()` returns `PageResult<T>` (`hasMore`, `total`, `nextCursor`),
   a use case taking offset/limit (or page, or cursor), and a cubit built
   on `PaginationController` like `ProductsCubit` (`load`, `loadMore`,
   `retry`; `AppInfiniteScroll`, `AppLoadMoreFooter`). Search: a cubit like
   `ProductsSearchCubit` (a `Debouncer`; a new query resets the controller
   and the data source cancels the previous request).
   For offline support add
   `<feature>_local_data_source.dart` and the cache-fallback strategy (copy
   the pattern of `ProductsRepositoryImpl`).
3. **DI**: register every new data source, repository, use case and cubit
   in `di/<feature>_dependencies.dart`.
4. **Presentation**: follow `.claude/rules/presentation.md` exactly. Give
   the item widget the entity's real content. More screens: `/new-screen`.
5. **Entry point**: link the feature from where users reach it (an app-bar
   action, a tile) with its typed route.
6. **L10n**: final English text in `app_en.arb`; translate every new key in
   `app_ar.arb` and delete its `@key` TODO metadata.

## 4. Tests (mirror the lib/ paths)

Repository (mapping, fallback, failures), cubit (`blocTest`: success,
failure, re-entry), body widget (each state). Use-case tests when the use
case holds logic. See `.claude/rules/testing.md`.

## 5. Done

- [ ] `make check` passes; `make structure` reports nothing.
- [ ] Five states handled: empty, loading, content, error, stale
      (`.claude/rules/ux.md`).
- [ ] Every string in English and Arabic; checked in both languages and
      both themes.
- [ ] Nothing sensitive cached or logged; external parameters validated.

Report the files added (by layer), the endpoints used, the ARB keys, every
⚠️ assumption still open, and how to reach the feature.
