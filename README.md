# Product Catalog

A Flutter mobile application for browsing a product catalog, backed by the
[DummyJSON](https://dummyjson.com/docs/products) API. It supports browsing by
category, full-catalog search, product detail, infinite-scroll pagination, and
pull-to-refresh — each with dedicated loading, error, and empty states, and a
responsive layout that adapts from phone to tablet.

## Features

- **Product list** — paginated grid of products with a responsive column count
  (2 / 3 / 4 by available width).
- **Category filter** — filter the list by category via a horizontal chip row.
- **Search** — a dedicated search flow (input screen → results screen) running a
  catalog-wide search, with its own pagination and pull-to-refresh.
- **Product detail** — image gallery, full specifications, and a two-column
  layout on wider screens, with a Hero transition from the tapped card.
- **State handling** — every screen renders explicit loading (shimmer skeleton),
  error (with retry), and empty states.
- **Responsive** — width-driven layouts, with the app-bar chrome collapsing in
  landscape to reclaim vertical space.

## Screenshots

<!-- Capture from a running device and drop the files into docs/screenshots/. -->

| List | Search | Detail |
| --- | --- | --- |
| ![Product list](docs/screenshots/list.png) | ![Search results](docs/screenshots/search.png) | ![Product detail](docs/screenshots/detail.png) |

## Tech Stack

| Concern | Choice | Why |
| --- | --- | --- |
| State management | flutter_bloc + bloc_concurrency | Explicit, testable state; the `droppable` event transformer models pagination precisely (in-flight page loads are ignored, not queued). |
| Networking | Dio | Interceptors, typed options, and structured error handling. |
| Dependency injection | get_it | A single service locator wires the dependency graph; any layer is swappable for a mock in tests. |
| Functional error handling | dartz (`Either`) | Failures are values, not exceptions — the domain returns `Either<Failure, T>` so callers handle both paths at compile time. |
| Value equality | equatable | Concise, correct `==`/`hashCode` for entities, events, and states. |
| Images | cached_network_image | Disk/memory caching with placeholder and error widgets. |
| Loading UI | shimmer | Skeleton placeholders that match the real layout. |
| Grid | flutter_staggered_grid_view | Masonry grid so cards size to their own content. |
| Testing | bloc_test + mocktail | State-transition assertions for blocs; mocked use cases with no network. |

Models are parsed manually with defensive coercion (rather than generated with
freezed), so a missing or mistyped field from the API degrades gracefully
instead of throwing.

## Architecture

The app follows Clean Architecture, split into three layers per feature so that
dependencies point inward (presentation depends on domain, data implements
domain) and each layer is independently testable.

```
lib/
├── core/                       Cross-cutting infrastructure
│   ├── constants/              API endpoints and query keys
│   ├── di/                     get_it service locator
│   ├── error/                  Failure / Exception types + mapper
│   ├── network/                Dio client
│   ├── theme/                  Colors, spacing, typography, theme
│   ├── usecase/                UseCase base contract
│   └── widgets/                Shared ErrorView / EmptyView / ShimmerBox
└── features/
    └── products/
        ├── domain/             Entities, repository contracts, use cases
        ├── data/               Models, remote data source, repository impl
        └── presentation/       Blocs, pages, widgets
```

### Data flow

```
UI (Page/Widget)
  → Bloc (event → state)
    → UseCase (single business action)
      → Repository (contract in domain, impl in data)
        → RemoteDataSource → Dio → DummyJSON API
```

The bloc depends only on use cases (domain abstractions), never on Dio, so it is
unaware of how data is fetched and testable with mocked use cases.

### Bloc design

Three blocs, each with one responsibility, mirroring how the API exposes its
endpoints:

- **`ProductListBloc`** — browse and category filter, plus pagination. Browse
  and category are mutually-exclusive modes; the active mode lives on the state
  so `LoadMore` and refresh always continue the right one.
- **`SearchBloc`** — the dedicated search route. Search is catalog-wide
  (`/products/search?q=` ignores any category), so it is its own concern rather
  than a mode of the list. Submit-then-run, with its own pagination and refresh.
- **`ProductDetailBloc`** — fetches a single product by id for the detail screen.

## API

Base URL: `https://dummyjson.com`

| Endpoint | Purpose |
| --- | --- |
| `GET /products?limit=&skip=` | List with pagination |
| `GET /products/{id}` | Product detail |
| `GET /products/search?q=` | Catalog-wide search |
| `GET /products/categories` | Category list |
| `GET /products/category/{slug}` | Products in a category |

List, search, and category endpoints share the same paginated wrapper
(`{ products, total, skip, limit }`), so pagination logic is shared. The
`hasReachedMax` cursor is computed from the response `total`, never hardcoded.

## Getting Started

### Prerequisites

- [FVM](https://fvm.app/) with Flutter **3.44.4** (pinned in `.fvmrc`).

### Setup

```bash
fvm install            # install the pinned Flutter version (first time)
fvm flutter pub get    # fetch dependencies
fvm flutter run        # run on a connected device or emulator
```

## Testing

```bash
fvm flutter test       # run the full suite
fvm flutter analyze    # static analysis / lints
```

The suite covers the layers that carry logic — use cases, blocs (state
transitions via `bloc_test`), model parsing, and UI state mapping — while
skipping configuration such as theme and colors. Network images and infinite
shimmer are kept out of page tests (they never settle under the test clock); the
corresponding states are proven through the blocs and dedicated widget tests.

## Design Decisions

- **Bloc over Riverpod** — the pagination, search, and filter flows are naturally
  event-driven; bloc's explicit events and the `droppable` transformer for
  paging model them directly.
- **Search as its own route** — the API has no search-within-category endpoint,
  so keeping search a mode of the list caused "search resets the category"
  confusion. A separate route and bloc mirror the API and remove the conflict by
  construction.
- **Manual, defensive model parsing** — parsing is written by hand so unexpected
  or missing API fields degrade gracefully; the entity is decoupled from the
  wire format.
- **Failures as values (`Either`)** — the domain returns `Either<Failure, T>`, so
  error handling is explicit at every call site instead of relying on thrown
  exceptions.
- **Cart is presentational** — "Add to Cart" is rendered as designed but is a
  deliberate no-op; a cart is outside the assignment's core requirements.

## Assignment Criteria

How each evaluation criterion is addressed:

| Criterion | Where it is addressed |
| --- | --- |
| UI / UX | Responsive layouts (2/3/4-column grid, two-column detail, collapsing landscape chrome), Hero transitions, shimmer skeletons, and a design-token theme (`core/theme/`). |
| API Integration | Dio client (`core/network/`) against five DummyJSON endpoints; a shared paginated-wrapper parser; centralized failure mapping (`core/error/`). |
| State Management | Three single-responsibility blocs with sealed event/state types; event transformers for pagination; the active mode kept on the state as the single source of truth. |
| Logic & Data Flow | Clean Architecture: UI → Bloc → UseCase → Repository → DataSource; `Either<Failure, T>` threads success and failure explicitly through every layer. |
| Code Structure | Feature-first foldering with a clear domain / data / presentation split; shared infrastructure isolated under `core/`. |
| Error / Loading / Empty States | Every screen maps its sealed state to an explicit widget — `ErrorView` (retry), shimmer skeleton, and `EmptyView` (with search-specific copy). |
| README / Git History | This document; atomic, conventionally-typed commits with a gitflow branch model (feature / docs, merged `--no-ff`). |

## Documentation

The full UI specification (all screens and states) lives in
[`docs/design/`](docs/design/). The API collection is in
[`postman/`](postman/).
