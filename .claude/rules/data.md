---
paths:
  - "lib/features/**/data/**"
  - "lib/core/network/**"
  - "lib/core/storage/**"
  - "lib/core/error/**"
  - "lib/core/session/**"
---
# Data layer

## Models (`data/models/<name>_model.dart`)

- Freezed + `json_serializable`; field names mirror the JSON exactly (use
  `@JsonKey(name:)` only when the JSON name is not a valid Dart name).
- `toEntity()` maps to the domain entity (needs `const XModel._();`). Add
  `XModel.fromEntity` only when sending the entity back.
- Nested objects get their own model file (`product_rating_model.dart`).
- Image paths go through `resolveAssetUrl` in `toEntity()`: a relative
  path (`/uploads/a.png`) joins `Env.assetBaseUrl` (`ASSET_BASE_URL`, the
  API host when unset), so widgets always receive full URLs.

## Remote data sources (`<feature>_remote_data_source.dart`)

```dart
abstract interface class OrdersRemoteDataSource {
  Future<List<OrderModel>> fetchOrders();
}

class OrdersRemoteDataSourceImpl implements OrdersRemoteDataSource {
  const OrdersRemoteDataSourceImpl(this._api);
  final ApiClient _api;

  static const String _ordersPath = '/orders'; // endpoints stay private here

  @override
  Future<List<OrderModel>> fetchOrders() async {
    final json = await _api.get<List<dynamic>>(_ordersPath);
    return json.cast<Map<String, dynamic>>().map(OrderModel.fromJson).toList();
  }
}
```
Depend on `ApiClient`, never Dio. Return models. No try/catch: exceptions
travel to the repository's `guard`.

- Calls that must not carry the session (sign-in, sign-up, password reset,
  token refresh) use `PublicApiClient`.
- Uploads: `_api.upload(path, files: {'field': [await MultipartFile.fromFile(path)]},
  onSendProgress: ...)`; downloads: `_api.download(path, savePath)`.
- Latest-wins requests (search as you type): keep a `CancelToken` in the
  data source and cancel the previous one; `guard` maps the cancellation
  to `CancelledFailure`, which cubits ignore.
- Paginated endpoints return a page model whose `toEntity()` builds
  `PageResult<T>` (`items`, `hasMore`, `total`).

## Local data sources (`<feature>_local_data_source.dart`)

- `CacheStore`: offline copies of server data as JSON; keys prefixed with
  the feature (`'orders.list'`); wiped on sign-out.
- `PreferencesStore`: non-sensitive settings that survive sign-out.
- `SecureStore`: secrets only (tokens are owned by `SessionManager`).

## Repository implementations (`<feature>_repository_impl.dart`)

Every method body runs inside `guard(() async { ... })`, which maps
`DioException`, `CacheException` and anything else to a `Failure` and logs
unexpected ones. Pick a strategy per method and document it:
- network only;
- network first, cache fallback (see `ProductsRepositoryImpl`): save on
  success; on `DioException` serve the cache, or `rethrow` when empty;
- cache first, then refresh (stale-while-revalidate): the cubit shows the
  cached result from one use case, then the fresh one from another.

Cache invalidation: sign-out wipes `CacheStore` automatically. When a
model's JSON shape changes, bump its cache key (`products.list.v2`) so old
entries are never parsed with the new model.

## Network (`core/network/`)

Two Dio instances: `createDio` (session token, refresh, retry, locale,
debug network log) behind `ApiClient`, and `createPublicDio` (no token) behind
`PublicApiClient`.

- **401**: `AuthInterceptor` renews the token once for all concurrent
  requests (`TokenRefresher`, implemented by the auth feature) and resends
  them. Only a rejected refresh token ends the session (expired); the
  router then shows sign-in. Never handle 401 in features.
- **Retry**: `RetryInterceptor` repeats GET/HEAD after network errors and
  502-504, with backoff. Other methods are never repeated.
- **Logs**: `NetworkLogInterceptor`, debug builds only, colored, one
  number per call (retries and token re-sends keep it). `LOG_HTTP` in
  env/dev.json: `none`, `basic` (a line per request and response),
  `headers` or `body` (headers, pretty JSON bodies, form fields and files).
  Tokens, passwords, codes and cookies are masked everywhere, URLs too.

### Calls (`ApiClient`)

| Need | Call |
|---|---|
| JSON | `get`, `post`, `put`, `patch`, `delete` (decoded body back) |
| Files with fields, progress, cancel | `upload(path, files: {'docs': [LocalFile]}, fields: {...}, onProgress:, cancel:)` |
| A form without files | `sendForm(path, fields: {...})`; `urlEncoded: true` for `x-www-form-urlencoded` |
| Save to a file | `download(path, savePath, onProgress:)` |

- `LocalFile` (core/domain): a file path or bytes, with name and type.
  Pickers produce it, use cases pass it on, `upload` builds the multipart.
- `TransferProgress` (`fraction`, `percent`) for progress; keep it in the
  state and show `AppUploadProgress`.
- `CancelSignal` stops a call: the cubit creates it for an upload the user
  may abandon (through the use case), or the data source keeps one to
  cancel the previous search. The result is `CancelledFailure`, never
  shown.
- A file over the limit: return `FileTooLargeFailure(maxBytes:)` from the
  use case before uploading (a server 413 maps to it too).
- Lists in `fields` are sent as `name[]` once per item.
