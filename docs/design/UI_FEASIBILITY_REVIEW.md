# UI Feasibility Review — Product Catalog

> ประเมินว่า design ("Product Catalog UI") ทำได้จริงด้วย Flutter 3.44.4 + Bloc หรือไม่
> แต่ละหน้าใช้เทคนิค/widget อะไร และมีจุดไหนเสี่ยง/ต้องให้ design แก้
>
> ไฟล์ design ต้นฉบับ: [`Product-Catalog-UI.pdf`](./Product-Catalog-UI.pdf)
> วันที่รีวิว: 2026-07-04 · Flutter 3.44.4 (FVM) · Bloc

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

## 7. คำถาม/ข้อเสนอถึง Design (ถ้าต้องการความชัดขึ้น)

ไม่มีจุดที่ **ทำไม่ได้** จึงไม่มีสิ่งที่ต้องให้ design "แก้เพราะเป็นไปไม่ได้"
แต่ถ้าอยากให้ implement ตรงขึ้น อยากได้จาก design เพิ่ม (optional):

1. **Spec ตัวเลขของ ProductCard** — ระยะ padding, ขนาดรูป, อัตราส่วน (aspect ratio) ที่แน่นอน
2. **จำนวนคอลัมน์ grid** ตามขนาดจอ (มือถือ 2 / แท็บเล็ต 3-4?) เพื่อทำ responsive ให้ตรง
3. **สเปค empty/error text** — ข้อความจริงในแต่ละ state (ตอนนี้เห็นเป็นภาพ)
4. **ยืนยันว่า bonus (wishlist/cart icon)** เป็นแค่ decoration หรือมี logic — จาก design เห็น `favorite_border`, `shopping_cart` แต่ requirement ไม่ได้บังคับ

> สรุป: **เดินหน้า implement ได้เลย** — ข้อ 1-4 เป็นรายละเอียดปลีกย่อยที่ dev ตั้ง default เองได้ถ้า design ไม่ระบุ
```
