# UI Feasibility Review — Product Catalog

> ประเมินว่า design ("Product Catalog UI") ทำได้จริงด้วย Flutter 3.44.4 + Bloc หรือไม่
> แต่ละหน้าใช้เทคนิค/widget อะไร และมีจุดไหนเสี่ยง/ต้องให้ design แก้
>
> ไฟล์ design ต้นฉบับ: [`Product-Catalog-UI-v2.pdf`](./Product-Catalog-UI-v2.pdf) (ล่าสุด) · [`v1`](./Product-Catalog-UI-v1.pdf)
> วันที่รีวิว: 2026-07-04 · Flutter 3.44.4 (FVM) · Bloc
>
> **อัปเดต v2:** เพิ่ม section 08 Copy & Interaction Spec — microcopy ทุก state ครบ (ดู §8)
> และสรุปพฤติกรรม wishlist/cart (ดู §9). ตัดสินใจ scope แล้ว: **Wishlist ทำจริง + Cart เบา**

---

## สรุปผล (TL;DR)

| ประเด็น | ผล |
|---|---|
| ทำได้จริงทั้งหมดหรือไม่ | ✅ **ทำได้ 100%** — ไม่มีหน้าไหนที่เป็นไปไม่ได้ |
| ต้อง custom icon ไหม | ❌ ไม่ต้อง — design ล็อก Material Icons ให้แล้ว (`Icons.*`) |
| ต้อง custom font ไหม | ⚠️ ต้องเพิ่ม 2 fonts (Plus Jakarta Sans, JetBrains Mono) เป็น asset |
| Package ที่ต้องใช้ | ✅ มีครบบน pub.dev เวอร์ชันปัจจุบัน (ดูตาราง §3) |
| จุดที่ต้องระวัง | Hero + PageView gallery, debounce/EventTransformer, shimmer layout (ดู §5) |

**ข้อสรุป:** design นี้ **implement ได้จริงทั้งหมด** และ mapping ไป Bloc มาให้เรียบร้อยดีมาก
ไม่มีจุดที่ต้องให้ design แก้เพราะ "ทำไม่ได้" — มีแค่จุด "ต้องเตรียมของเพิ่ม" (fonts) และจุดที่ต้องเขียน logic ระวัง (ดู §5)

---

## 1. Design System — ทำได้จริงไหม?

| องค์ประกอบ | design กำหนด | ทำใน Flutter | สถานะ |
|---|---|---|---|
| สี | Primary #2A6FDB, Ink #0F172A, Slate, Muted, Surface, In Stock/Low Stock/Sale/Rating | `ThemeData.colorScheme` + constants | ✅ |
| Spacing | 4pt grid (4/8/12/16/24/32) | constants (`AppSpacing`) | ✅ |
| Radius | 8/12/16/999 | `BorderRadius.circular()` | ✅ |
| Type scale | Display 34/800, Heading 22/800, Title 16/700, Body 14/400, Caption 12 mono | `TextTheme` | ✅ |
| Font: Plus Jakarta Sans | body/heading | ⚠️ ต้องเพิ่มเป็น asset หรือใช้ `google_fonts` |
| Font: JetBrains Mono | labels & numbers (ราคา/sku) | ⚠️ ต้องเพิ่มเป็น asset หรือใช้ `google_fonts` |

> **เทคนิค:** สร้าง `app_theme.dart` รวม ColorScheme + TextTheme + component themes ที่เดียว
> ทุกหน้าดึงจาก `Theme.of(context)` → เปลี่ยนที่เดียวมีผลทั้งแอป

---

## 2. Feasibility ต่อหน้าจอ + เทคนิคที่ใช้

### 2.1 Product List — 4 States ✅
| State | Widget / เทคนิค |
|---|---|
| **Loaded** | `CustomScrollView` + `SliverGrid` · `ProductCard` · `ChoiceChip` (category) · `CupertinoSearchTextField` (iOS) / `TextField` (Android) |
| **Loading** | `shimmer` package + skeleton grid (SliverGrid ของ placeholder) |
| **Error** | `ErrorView(message, onRetry)` → dispatch `FetchProducts()` ซ้ำ |
| **Empty** | search bar + chips คงอยู่ (persistent chrome), สลับเฉพาะ content area เป็น `EmptyView` เมื่อ `ProductLoaded && items.isEmpty` |

**เทคนิคหลัก:** `BlocBuilder` + `switch(state)` → เลือก widget ตาม state
Adaptive iOS/Android: ใช้ `Platform.isIOS` หรือ `Theme.of(context).platform` เลือก AppBar/search field

### 2.2 Search / Filter / Pagination ✅
สำคัญ: **ทั้งหมดคือ state ของหน้า List เดียวกัน ไม่ใช่ route ใหม่** — design เข้าใจถูกต้อง
| ฟีเจอร์ | เทคนิค |
|---|---|
| Search | `SearchProducts(q)` event + **debounce 400ms** ผ่าน `EventTransformer` (`restartable()` จาก `bloc_concurrency`) |
| Filter category | `ChoiceChip` → `FilterByCategory(slug)` → re-emit content |
| Infinite scroll | `ScrollController` โหลดที่ ~80% → `LoadMore()` · footer loader ต่อจาก grid |
| Pull to refresh | `RefreshIndicator` → `RefreshProducts()` |

### 2.3 Product Detail — 3 States ✅
| State | Widget / เทคนิค |
|---|---|
| **Loaded** | `CustomScrollView` + Sliver header · `PageView` gallery + dots · `Hero(tag: 'product-{id}')` · sticky bottom CTA (`bottomNavigationBar` หรือ `Stack`) |
| **Loading** | `DetailSkeleton` (shimmer) · thumbnail จาก Hero โชว์ทันที |
| **Error** | `ErrorView(onRetry)` → `FetchProductDetail(id)` |

### 2.4 Android (Material) adaptive ✅
- Material `AppBar` (elevation) / `SliverAppBar` collapsing
- `FilledButton` (Material 3), ripple, square-ish chips
- **ใช้ Bloc ตัวเดียวกัน** — เปลี่ยนแค่ presentation widget ✅ (แนวคิดถูก)

---

## 3. Packages ที่ต้องใช้ (ตรวจแล้วมีจริงบน pub.dev)

| Package | เวอร์ชันปัจจุบัน | ใช้ทำ |
|---|---|---|
| `flutter_bloc` | 9.1.1 | state management (ตาม design) |
| `bloc` | 9.2.1 | core |
| `bloc_concurrency` | (คู่กับ bloc) | `restartable()` สำหรับ debounce search |
| `dio` | 5.10.0 | networking |
| `freezed` + `freezed_annotation` | 3.2.5 | immutable model (design ระบุ "Product model (freezed)") |
| `json_serializable` + `json_annotation` | 6.14.0 | JSON parsing (fromJson) |
| `cached_network_image` | 3.4.1 | รูปสินค้า (bonus + design ใช้) |
| `shimmer` | 3.0.0 | loading skeleton |
| `equatable` | 2.0.8 | เทียบ state/event |
| `get_it` | 9.2.1 | DI (repository → bloc) *optional* |
| **dev:** `bloc_test` | 10.0.0 | unit test bloc |
| **dev:** `mocktail` | 1.0.5 | mock repository/dio |

> ทุกตัว null-safe และรองรับ Flutter 3.44.4 / Dart 3.12 ✅

---

## 4. Mapping ไป Bloc (จาก design — ตรวจแล้วสมเหตุสมผล)

```
ProductListBloc
  events : FetchProducts · LoadMore · RefreshProducts · SearchProducts(q) · FilterByCategory(slug)
  states : ProductLoading · ProductLoaded(items, hasReachedMax) · ProductError(msg) · ProductEmpty

ProductDetailBloc
  events : FetchProductDetail(id)
  states : DetailLoading · DetailLoaded(product) · DetailError(msg)

ProductRepository → Dio → dummyjson → map JSON → Product (freezed)
Pagination: limit=20, skip += 20 · hasReachedMax เมื่อ items.length >= total (194)
Search: debounce + EventTransformer(restartable) กัน request ซ้ำ
```

✅ โครง Bloc นี้ครบ ใช้งานได้จริง สอดคล้องกับ requirement (list/search/filter/pagination/detail + 3 states)

---

## 5. ⚠️ จุดที่ต้องระวัง / ซับซ้อน (ไม่ใช่ "ทำไม่ได้" แต่ต้องเขียนดี ๆ)

| # | จุด | ความเสี่ยง | วิธีรับมือ |
|---|---|---|---|
| 1 | **Hero transition** thumbnail (list → detail) | tag ต้อง unique + widget ต้องตรงกัน 2 ฝั่ง ไม่งั้น animation กระตุก | ใช้ `Hero(tag: 'product-$id')` เหมือนกันเป๊ะทั้ง card และ detail header |
| 2 | **PageView gallery + dots** ในหน้า detail | จัดการ index/controller + บาง product มีรูปเดียว | ซ่อน dots ถ้า `images.length <= 1` |
| 3 | **Debounce search** | ถ้าไม่ debounce จะยิง API ทุกตัวอักษร | `EventTransformer` + `restartable()` (bloc_concurrency) 400ms |
| 4 | **Shimmer layout ต้องตรงกับ card จริง** | ถ้า skeleton คนละขนาดกับ card จะกระโดดตอนโหลดเสร็จ | ทำ skeleton ให้มี layout เดียวกับ `ProductCard` |
| 5 | **Persistent chrome ตอน Empty/Search** | search bar + chips ต้องไม่หายตอน content ว่าง | ให้ search/chips อยู่นอก content area ที่ swap ตาม state |
| 6 | **hasReachedMax = items.length >= total** | search/category มี total ต่างจาก /products (194) | อ่าน `total` จาก response ของ "โหมดปัจจุบัน" ไม่ hardcode 194 |
| 7 | **Adaptive iOS/Android** | design แยก Cupertino vs Material widget | คุมด้วย `Theme.of(context).platform` — แต่คุมขอบเขตให้พอดี ไม่ over-engineer |
| 8 | **Fonts (Plus Jakarta Sans, JetBrains Mono)** | ต้องมี asset หรือ google_fonts (โหลด network ครั้งแรก) | แนะนำ bundle เป็น asset ใน `fonts/` เพื่อให้ทำงาน offline |

---

## 6. สิ่งที่ต้อง "เตรียมเพิ่ม" (ไม่ใช่ให้ design แก้ — เป็นงาน dev)

- [ ] ดาวน์โหลด 2 fonts มาใส่ `fonts/` + ประกาศใน `pubspec.yaml` (หรือใช้ `google_fonts`)
- [ ] เพิ่ม packages ใน §3
- [ ] ตั้ง `app_theme.dart` ให้ตรงกับ design system §1

---

## 7. คำถามถึง Design — สถานะหลัง v2

| # | คำถามเดิม | สถานะใน v2 |
|---|---|---|
| 1 | Spec ProductCard (padding, aspect ratio) | ⏩ dev ตั้ง default: รูป 1:1, padding 12, radius 16, gap 12 |
| 2 | จำนวนคอลัมน์ grid ตามจอ | ⏩ dev ตั้ง default: มือถือ 2 · >600dp 3 · >900dp 4 |
| 3 | Copy empty/error จริง | ✅ **v2 ตอบครบ** (ดู §8) |
| 4 | Wishlist/cart decoration หรือ logic | ✅ **v2 ตอบชัด** (ดู §9) |

> ข้อ 1-2 ไม่รอ design แล้ว — ใช้ default ข้างต้น (สอดคล้อง 4pt grid ของ design system §1)

---

## 8. Copy Spec (จาก v2 §08) — ใช้เป็น i18n keys ได้เลย ✅

Locale = **English** (ตรงกับโจทย์ที่ไม่ได้ระบุภาษาไทย) · `{query}` = runtime placeholder

| Key | Title | Subtitle | Button |
|---|---|---|---|
| `productList.error.*` | Couldn't load products | We can't reach the server. Check your connection and try again. | Try again |
| `productList.empty.*` | No products found | There are no items in this category yet. Try a different category. | Browse all products |
| `search.empty.*` | No results | Nothing matches "{query}". Try another keyword or check the spelling. | Clear search |
| `productDetail.error.*` | Couldn't open product | We couldn't load this product's details. Please try again. | Try again |
| `productList.loadMore.error` | — | Couldn't load more. Tap to retry. (footer, tap to retry) | — |
| `pullToRefresh.done` | — | Updated (SnackBar, optional) | — |
| Loading | *(ไม่มี copy — shimmer/skeleton อย่างเดียว)* | | |

> **เทคนิค:** ทำ `AppStrings` (หรือ ARB ถ้าใช้ `flutter_localizations`) ตาม key เหล่านี้ — reuse `ErrorView`/`EmptyView` ที่รับ title/subtitle/buttonLabel/onAction

---

## 9. Wishlist & Cart — Scope ที่ตัดสินแล้ว ✅

design v2 ยืนยันว่าเป็น **logic จริงแบบเบา** (ไม่ใช่ปุ่มตาย), *ไม่ใช่ core FR*
**การตัดสินใจของทีม: Wishlist ทำจริง + Cart เบา**

| Feature | พฤติกรรม | เทคนิค | persist |
|---|---|---|---|
| **Wishlist** ❤️ | tap → toggle `favorite(id)` → icon เปลี่ยน `favorite_border` ↔ `favorite` (แดงทึบ) | `FavoritesCubit<Set<int>>` | ✅ `shared_preferences` (เก็บ productId) — ไม่มี API |
| **Cart** 🛒 | tap "Add to Cart" → SnackBar "Added to cart" + badge เพิ่ม | `CartCubit<List<CartItem>>` (local) | ❌ ไม่ persist (dummyjson `POST /carts/add` = simulated, no checkout) |

**ผลต่อ scope/dependency:**
- ต้องเพิ่ม `shared_preferences` (สำหรับ wishlist persist)
- ใช้ Cubit (bloc ตัวย่อ) — เข้ากับ flutter_bloc ที่ใช้อยู่แล้ว ไม่เพิ่ม dependency ใหม่
- Cart ไม่มี checkout/API — จบที่ badge + SnackBar (out of scope ตาม design)

---

## 10. สรุปสุดท้าย

✅ **Design v2 ครบถ้วน พร้อม implement 100%** — ไม่มีจุดที่ต้องให้ design แก้อีก
- Copy: ครบทุก state (§8)
- Wishlist/Cart: scope ชัด (§9)
- Layout ตัวเลข: dev ตั้ง default ได้ (§7 ข้อ 1-2)

**Next step:** เริ่ม Phase 1 — packages (+`shared_preferences`), theme, fonts, models (freezed), Dio client, repository
```
