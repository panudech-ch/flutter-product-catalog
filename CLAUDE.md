# CLAUDE.md

คู่มือ context สำหรับ Claude Code — อ่านก่อนเริ่มงานทุกครั้ง เพื่อให้เข้าใจโปรเจกต์ตรงกันแม้ session ใหม่

> ภาษาสื่อสารกับเจ้าของโปรเจกต์: **ภาษาไทย** · โค้ด/commit/UI copy: **ภาษาอังกฤษ**

---

## 1. โปรเจกต์นี้คืออะไร

**Flutter Coding Assignment — Product Catalog Application**

Mobile app แสดงรายการสินค้า ดึงข้อมูลจาก DummyJSON API รองรับค้นหา, กรองหมวดหมู่,
ดูรายละเอียด, pagination พร้อม loading/error/empty states ครบ

- โจทย์ต้นฉบับ: assignment PDF (ดู requirement ด้านล่าง)
- Design ล่าสุด: [`docs/design/Product-Catalog-UI-v2.pdf`](docs/design/Product-Catalog-UI-v2.pdf)
- เอกสารประเมิน design: [`docs/design/UI_FEASIBILITY_REVIEW.md`](docs/design/UI_FEASIBILITY_REVIEW.md)
- Postman: [`postman/DummyJSON_Products.postman_collection.json`](postman/DummyJSON_Products.postman_collection.json)

### เกณฑ์ให้คะแนน (รวม 100)
UI/UX 20 · API Integration 20 · State Management 15 · Logic & Data Flow 15 ·
Code Structure 15 · Error/Loading/Empty State 10 · README/Git History 5

---

## 2. Tech Stack & การตัดสินใจสำคัญ (LOCKED — อย่าเปลี่ยนโดยไม่ถาม)

| เรื่อง | ค่าที่ตัดสินแล้ว | หมายเหตุ |
|---|---|---|
| Flutter | **3.44.4** ผ่าน **FVM** (pin ใน `.fvmrc`) | ใช้ `fvm flutter ...` เสมอ |
| State Management | **Bloc** (flutter_bloc) | เจ้าของเลือก Bloc (ไม่ใช่ Riverpod) |
| Networking | **Dio** | |
| Model | **freezed** + json_serializable | |
| Locale | **English only** | โจทย์ไม่ได้ขอภาษาไทย · API เป็น eng · **อย่าทำ i18n ไทย** |
| Wishlist | **ทำจริง** — `FavoritesCubit<Set<int>>` + persist `shared_preferences` | bonus ไม่ใช่ core FR |
| Cart | **เบา** — SnackBar + badge, `CartCubit`, **ไม่ persist**, ไม่มี checkout | bonus ไม่ใช่ core FR |
| Loading UI | shimmer (skeleton) | |
| Images | cached_network_image | |

### Package ที่จะใช้ (ตรวจแล้วมีบน pub.dev)
`flutter_bloc` `bloc_concurrency` `dio` `freezed`/`freezed_annotation`
`json_serializable`/`json_annotation` `cached_network_image` `shimmer` `equatable`
`get_it`(optional) `shared_preferences` · dev: `bloc_test` `mocktail`

### Layout defaults (dev เลือกเอง — design ไม่ได้ระบุตัวเลข)
ProductCard: รูป 1:1, padding 12, radius 16, gap 12 ·
Grid columns: มือถือ 2 · >600dp 3 · >900dp 4

### Fonts (ต้อง bundle เป็น asset)
Plus Jakarta Sans (body/heading) · JetBrains Mono (ราคา/sku/labels)

### Splash / Logo / App Icon (design ไม่มีให้)
- **Splash screen: ทำเอง** (ไม่รอ design) — `flutter_native_splash`, พื้น Primary #2A6FDB + logo กลางจอ, ทำใน Phase 1
- **App Icon (launcher) + In-app Logo: PENDING** — เจ้าของยังไม่ตัดสิน ("เอาไว้ก่อน"). อย่าเพิ่งทำ. ถ้าจะทำภายหลัง: ขอจาก design (1024×1024 PNG) หรือ dev ทำ text-based monogram บนสี Primary

---

## 3. API (DummyJSON)

Base URL: `https://dummyjson.com` · Docs: https://dummyjson.com/docs/products

| Endpoint | ใช้ทำ |
|---|---|
| `GET /products?limit=20&skip=0` | list + pagination |
| `GET /products/{id}` | รายละเอียด |
| `GET /products/search?q=` | ค้นหา |
| `GET /products/categories` | หมวดหมู่ (`{slug,name,url}`) |
| `GET /products/category/{slug}` | สินค้าตามหมวด |

**ข้อมูลจริง:** 194 products, 24 categories · list/search/category คืน wrapper `{products[], total, skip, limit}` เหมือนกัน (reuse parser ได้)
**Pagination:** `hasReachedMax` เมื่อ `items.length >= total` (อ่าน total จาก response โหมดปัจจุบัน อย่า hardcode 194)

---

## 4. สถาปัตยกรรม Bloc (ตาม design)

```
ProductListBloc
  events : FetchProducts · LoadMore · RefreshProducts · SearchProducts(q) · FilterByCategory(slug)
  states : ProductLoading · ProductLoaded(items, hasReachedMax) · ProductError(msg) · ProductEmpty
ProductDetailBloc
  events : FetchProductDetail(id)
  states : DetailLoading · DetailLoaded(product) · DetailError(msg)
FavoritesCubit<Set<int>>  · CartCubit<List<CartItem>>
ProductRepository → Dio → dummyjson → map JSON → Product (freezed)
```
Search/Filter/Pagination = **state ของหน้า List เดียวกัน** ไม่ใช่ route ใหม่ ·
Search ใช้ debounce 400ms + `EventTransformer(restartable)`

---

## 5. Git Flow (บังคับ — มาตรฐานของเจ้าของ)

repo ใช้ **gitflow CLI มาตรฐานของเจ้าของ** — รัน `gitflow guide` / `gitflow help` เพื่ออ่านกฎสด, `gitflow check` ตรวจชื่อ branch

- `main` = production · `develop` = integration (ปัจจุบันอยู่บน **develop**)
- branch types ที่ใช้ได้: **feature, bugfix, defect, docs, spike, release, hotfix** — **`chore/*` ใช้ไม่ได้** (gitflow check reject)
  - งาน config/tooling/เอกสารที่ไม่มีโค้ดแอป → ใช้ `docs/*`
  - โค้ด feature จริง → `feature/*`
- ทุกงาน: cut branch จาก develop → `gitflow check` → commit (**English, `type: subject`**) → `git merge <branch> --no-ff` กลับ develop → ลบ branch
- Commit message ปิดท้ายด้วย: `Co-Authored-By: Claude Opus 4.8 (1M context) <noreply@anthropic.com>`

---

## 6. สถานะปัจจุบัน (อัปเดต 2026-07-04 — ระหว่าง Phase A)

> **วิธีทำงานที่ตกลงกัน (สำคัญ):**
> - **ไม่ทำ TDD** — เขียนโค้ดก่อน แล้ว test ตาม (test-after). test เฉพาะ layer ที่มีค่า
>   (usecase/bloc/mapper/UI states) ไม่ test config (theme/สี)
> - **บนลงล่าง (top-down):** ทำ foundation ระดับ global ให้เสร็จก่อน แล้วไล่ลง feature
> - **1 branch = 1 เรื่อง** ชื่อสื่อความ, commit atomic เล่าเรื่องบนลงล่าง, merge `--no-ff`
> - **อธิบาย why ของทุก pattern ก่อนลงมือ** (นี่คือ interview prep — เจ้าของต้องเข้าใจ ไม่ใช่แค่มีโค้ด)

### แผนงาน (Phase A → F)
```
PHASE A — Core foundation (global)
  ✅ A1  Error handling      (failures/exceptions/mapper)  — merged
  ✅ A2  Network             (ApiConstants + DioClient)     — merged
  ✅ A3  DI setup            (get_it, register Dio)         — merged
  ✅ A4  Shared widgets      (ErrorView/EmptyView/ShimmerBox) — merged (Phase A ครบ)
PHASE B — Products core (data flow)
  ✅ B1  Domain   (Product entity, ProductRepository interface, GetProducts usecase) — merged
  ⏭️ B2  Data     (ProductModel, RemoteDataSource, RepositoryImpl)
PHASE C — Product List (เห็นบนจอครั้งแรก)
  ⏭️ C1  ProductListBloc (states/events)     — bloc_test
  ⏭️ C2  ProductListPage + ProductCard + grid + 3 states  — widget test
  ⏭️ C3  Pagination (LoadMore + infinite scroll)
PHASE D — Features:  Search (debounce) · Category filter · Product Detail (+Hero)
PHASE E — Bonus:     Wishlist (persist) · Cart (เบา) · Pull-refresh + Animation · Splash
PHASE F — Finalize:  README (+screenshots, design link) · cleanup (ลบ theme_preview) · git review
```

### ✅ เสร็จแล้ว (merged เข้า develop)
- **Setup/docs:** FVM 3.44.4, git (main/develop), VS Code, Postman, design review (v1+v2)
- **Foundation (design system):** `lib/core/theme/` — colors/spacing/typography/theme + fonts
  (Plus Jakarta Sans + JetBrains Mono, bundled) + app shell (`app.dart`, `main.dart`) +
  `theme_preview_page.dart` (ชั่วคราว — **ต้องลบตอน Phase F**)
- **A1 Error handling:** `lib/core/error/` — sealed `Failure`, `Exception`, `ExceptionMapper`
- **A2 Network:** `lib/core/constants/api_constants.dart`, `lib/core/network/dio_client.dart`
- **A3 DI:** `lib/core/di/injection.dart` (get_it, register Dio; `_registerCore()` + hook สำหรับ feature)
- **A4 Shared widgets:** `lib/core/widgets/` — `ErrorView` (retry), `EmptyView` (action ปุ่ม optional),
  `ShimmerBox` (อิฐ skeleton, ห่อ package `shimmer`) · copy default ตาม copy spec §8 ·
  skeleton grid/detail จริงประกอบตอน Phase C · เพิ่ม dep `shimmer: ^3.0.0`
- **B1 Domain:** `lib/features/products/domain/` — `Product` entity (+rules discountedPrice/hasDiscount),
  `ProductsPage` (hasReachedMax จาก total จริง), `ProductRepository` (abstract, คืน `Either<Failure,_>`),
  `GetProducts` usecase + `lib/core/usecase/usecase.dart` (UseCase base) · reuse โค้ดดีจาก POC (domain เท่านั้น) ·
  เพิ่ม dev dep `mocktail`
- **Tests:** 27 ผ่าน (+ get_products: success/failure/param-passing)
- lint บังคับ `always_use_package_imports` (ใช้ `package:` import ทั้งโปรเจกต์)

### ⏭️ กำลังจะทำต่อ — **B2 Data** (ตัวถัดไป)
- `ProductModel`/`ProductsPageModel` (parse JSON เอง — defensive, ไม่ใช้ freezed), `RemoteDataSource` (Dio),
  `RepositoryImpl` (map exception → Failure) → register ใน DI (`_registerProducts`)
- โค้ด data มีใน POC `feature/get-products-vertical-slice` แล้ว — เอามาจัดต่อแบบเดียวกับ B1

### 🌿 Branch ที่เก็บไว้ (ยังไม่ลบ)
- `feature/get-products-vertical-slice` — **POC เดิม** มีโค้ด products domain/data + test
  ที่ดี (freezed ไม่ใช้ — parse JSON เอง, defensive). **domain เอาไปใช้ใน B1 แล้ว** ✅ ·
  เหลือ **data layer** (`ProductModel`/datasource/repo impl + model test) รอเอาไปใช้ใน **B2** ·
  ไม่ merge ทั้งก้อน (POC ตัดจากก่อน foundation)
- `feature/app-foundation`, `feature/core-*` — เก็บไว้เฉย ๆ (merged แล้ว ลบได้ทีหลัง)

---

## 7. คำสั่งที่ใช้บ่อย

```bash
fvm flutter pub get          # ติดตั้ง deps
fvm flutter run              # รันแอป
fvm flutter analyze          # ตรวจ lint/error
fvm flutter test             # รัน test
fvm dart run build_runner build --delete-conflicting-outputs   # gen freezed/json
gitflow check                # ตรวจชื่อ branch ปัจจุบัน
```

---

## 8. หลักการทำงานกับเจ้าของ

- เจ้าของเป็นคนตัดสินใจทุก scope — **ถามก่อนขยายงาน** อย่าเดาเอง
- อธิบายเป็นภาษาไทย กระชับ ตรงประเด็น
- ก่อน implement feature ใหญ่ ให้ยืนยัน approach ก่อน
