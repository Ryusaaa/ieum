# Avatar System

Status dokumen: Approved (Checkpoint C2 disetujui pengguna).

## Cakupan sprite per layer (Checkpoint C2)

- 1 layer badan dasar (`base/avatar_base_default.{png,webp}`, tinggi 16 voxel: kepala `6×6×6`, badan+lengan `6×4×6`, kaki `4×3×4` pada tapak `6×3×4`, tanpa rambut, pakaian, ekspresi, dan aksesori)
- 4 rambut (`short_01`, `bob_01`, `bun_01`, `parted_01`) di `assets/characters/avatar/hair/avatar_hair_<id>.{png,webp}`
- 4 pakaian (`casual_01`, `hoodie_01`, `cardigan_01`, `hanbok_01`) di `assets/characters/avatar/outfit/avatar_outfit_<id>.{png,webp}`
- 4 aksesori (`glasses_01`, `beanie_01`, `headphones_01`, `scarf_01`) + `none` di `assets/characters/avatar/accessory/avatar_accessory_<id>.{png,webp}`
- 5 ekspresi avatar (`neutral`, `happy`, `thinking`, `surprised`, `proud`) pada grid 1/2 unit (`y = -1` setengah-unit) di `assets/characters/avatar/expression/avatar_expression_<id>.{png,webp}`
- 5 ekspresi tutor Ieum (`neutral`, `happy`, `thinking`, `surprised`, `proud`) di `assets/characters/tutor/tutor_expression_<id>.{png,webp}`
- 3 preset komposit (`preset_01`, `preset_02`, `preset_03`) + 2 sprite legacy tutor (`tutor_ieum_happy`, `tutor_ieum_neutral`)

## Spesifikasi teknis & registrasi

- Kanvas: `512×512` RGBA (master PNG & runtime WebP `quality=90, method=6`), dirender pada kanvas kerja `1200×1200` dengan bounding box kanonik tetap `(-1, -1, 0)..(6, 6, 18)` lalu di-downsample dengan LANCZOS.
- Kamera: 3/4 depan ortografik (`yaw 18°`, `pitch 14°`). Semua layer menumpuk pada titik pivot `(0, 0)` tanpa offset.
- Urutan z (dari bawah ke atas):
  1. `base` (badan dasar + bayangan lantai)
  2. `outfit` (pakaian)
  3. `expression` (mata, alis, blush, mulut pada grid 1/2 unit)
  4. `hair` (rambut)
  5. `accessory` (kacamata, topi, headphone, syal)
- Aturan occlusion (dirender lewat `render_masked_voxels` terhadap `base` sebagai occluder):
  - `outfit`: menutup torso, lengan atas, dan kaki (`hanbok_01`); tudung `hoodie_01` di belakang kepala di-mask oleh kepala `base`.
  - `hair`: menutup puncak kepala, dahi (poni), dan cambang; rambut belakang di belakang kepala di-mask oleh kepala `base`.
  - `accessory`: `beanie_01` menutup puncak rambut & poni; `glasses_01` berada di atas `expression`; `scarf_01` melingkari leher di atas `outfit` (bagian belakang di-mask leher); `headphones_01` sisi kanan yang berada di balik kepala di-mask oleh `base`.

## Aturan kompatibilitas & skema konfigurasi

Sumber kebenaran data berada di `assets/characters/avatar/avatar_parts_schema.json` (`schema_version: 1`):

- Pasangan tidak kompatibel:
  - `bun_01` + `beanie_01` — sanggul atas (`bun_01`) menembus topi beanie (`beanie_01`).
  - `bun_01` + `headphones_01` — sanggul atas (`bun_01`) bertabrakan dengan bando headphone (`headphones_01`).
- Skema konfigurasi (`AvatarConfig`, kontrak untuk agent teknis, `schema_version: 1`):
  - `schema_version`: `1`
  - `skin`: `skin_warm | skin_light | skin_tan`
  - `hair`: `short_01 | bob_01 | bun_01 | parted_01`
  - `hair_color`: `hair_ink | hair_chestnut | hair_caramel`
  - `outfit`: `casual_01 | hoodie_01 | cardigan_01 | hanbok_01`
  - `accessory`: `none | glasses_01 | beanie_01 | headphones_01 | scarf_01`
  - `expression`: `neutral | happy | thinking | surprised | proud`
- Perubahan kontrak setelah dipublikasikan wajib menaikkan `schema_version` dan dicatat di `docs/DESIGN_DECISIONS.md`.

## Varian warna (menunggu keputusan pengguna)

Saat ini sprite layer dirender dengan palet default (`skin_warm`, `hair_ink`, warna pakaian bawaan). Dua opsi untuk mendukung variasi warna di klien:
1. **Berkas WebP per warna** (dirender dari palet voxel 3-nada: atas/kiri/kanan): menjaga shading 3-nada voxel dan garis tepi gelap antar-kubus secara akurat, mudah di Flutter (`Image.asset`), namun menambah ukuran bundel (~4,5 KB per varian rambut/pakaian × jumlah warna).
2. **Pewarnaan di klien** (1 sprite grayscale/mask + `ColorFiltered` / fragment shader): hemat ukuran berkas, tetapi `ColorFilter` sederhana meratakan kontras 3-nada & garis tepi gelap kecuali memakai shader khusus atau mask terpisah per bagian.
