# Ieum Design System (Tahap R1)

Status dokumen: `Proposed` (menunggu evaluasi visual & persetujuan pengguna pada **Checkpoint R1**).

---

## 1. Filosofi Visual

Identitas visual Ieum (이음) dibangun di atas estetika **tanah liat voxel matte dan kertas hangat** — tenang, hangat, dewasa, dan fokus untuk sesi belajar bahasa Korea serta persiapan ujian TOPIK I–II.

- **Kepribadian datang dari aset voxel, bukan dari efek UI.** Permukaan antarmuka menggunakan kertas hangat (`paper` `#E6DCC6`) dan panel terang lembut (`surface` `#EFE8D6`) yang dibatasi garis tipis `1px` (`sand` `#C8B38C`), sehingga karakter voxel, ubin Hangul, dan objek belajar menjadi pusat perhatian.
- **Hierarki permukaan datar vs komponen timbul.** Kartu konten biasa **tidak** memakai `BoxShadow` seragam; bibir bayangan (`2.5px` matte lip) hanya diberikan pada tombol aksi (`VoxelButton`) dan komponen mengambang (`IeumBottomNav`, `IeumSheet`, `CelebrationDialog`, panggung 3D).
- **Satu warna aksen utama per layar (`clay` `#8F4A33`).** Aksi utama (CTA) memakai warna tanah liat hangat (`clay`), sedangkan navigasi, filter, dan struktur memakai tinta indigo tua (`ink` `#2B3552`).

---

## 2. Sumber Tunggal Token (`Single Source of Truth`)

Seluruh nilai desain didefinisikan satu kali di [`assets/design_tokens.json`](../assets/design_tokens.json) (`version: 2`, status `Proposed`) dan disinkronkan ke dua sisi tanpa duplikasi manual:

1. **Mesin Aset Python (`source_assets/voxel_engine/`):** membaca `assets/design_tokens.json` untuk merender sprite 2D dan model 3D `.glb` dengan material warna yang identik dengan antarmuka aplikasi.
2. **Aplikasi Flutter (`app/lib/core/theme/`):**
   - `generated_tokens.dart` (`GeneratedDesignTokens`): konstanta Dart hasil pembangkitan langsung dari `assets/design_tokens.json`.
   - `ieum_tokens.dart` (`IeumColors`, `IeumRadius`, `IeumSpace`, `IeumTypography`, `IeumElevation`, `IeumMotionTokens`, `IeumShadows`): pembungkus semantik yang bersumber 100% dari `GeneratedDesignTokens` tanpa literal hex di luar alpha transparan/scrim.
   - `ieum_theme_tokens.dart` (`IeumThemeTokens extends ThemeExtension<IeumThemeTokens>`): ekstensi tema Material 3 untuk mode terang (`IeumThemeTokens.light()`) dan mode gelap (`IeumThemeTokens.dark()`), diakses melalui `context.ieumTokens`.
3. **Penjaga Paritas Otomatis (`app/test/design_tokens_contrast_test.dart`):** memverifikasi kesamaan 1:1 antara `assets/design_tokens.json`, `GeneratedDesignTokens`, dan `IeumTokens` pada setiap eksekusi `flutter test`.

---

## 3. Token Warna & Rasio Kontras WCAG 2.1

### 3.1 Tabel Token Warna

| Token | Hex | Peran Mode Terang | Peran Mode Gelap |
|---|---|---|---|
| `paper` | `#E6DCC6` | Latar halaman utama (`Scaffold`), cekungan dalam (`surfaceMuted`) | Teks utama di atas `night` / `night_surface` |
| `surface` | `#EFE8D6` | Latar kartu & panel, teks di atas CTA `clay` dan tombol `ink` | Teks kontras tinggi di atas CTA `clay` |
| `sand` | `#C8B38C` | Garis batas kartu (`1px`), pemisah | Teks sekunder di atas `night` / `night_surface` |
| `ink` | `#2B3552` | Teks utama, tombol sekunder, kartu banner header, teks badge di atas `ochre`/`moss` | Latar panggung 3D, teks di atas badge `ochre`/`moss` |
| `ink_soft` | `#4D5775` | Teks sekunder & keterangan di atas `paper`/`surface` | Garis batas kontrol sekunder di panggung gelap |
| `ink_deep` | `#222A42` | Bibir bawah (`lip`) tombol `ink` dan panggung 3D | Bibir bawah panggung 3D |
| `ink_muted` | `#3A4668` | Kontainer tombol ikon di dalam header `ink` | Tombol sekunder (`secondaryAction`) mode gelap |
| `clay` | `#8F4A33` | **Aksen utama (CTA)**, garis/teks peringatan atau salah | **Aksen utama (CTA)**, latar status salah |
| `clay_dark` | `#6E3725` | Bibir bawah CTA `clay`, snackbar error | Bibir bawah CTA `clay` |
| `ochre` | `#C7A25A` | Latar badge kecil/sorotan, teks aksen di atas banner `ink` | Latar badge kecil, teks aksen/peringatan di atas `night_surface` |
| `ochre_dark` | `#9A793B` | Garis batas badge `ochre` | Garis batas badge `ochre` |
| `moss` | `#94A890` | Latar pill sukses, isi bar progres (`BlockProgress`) | Latar pill sukses, teks sukses di atas `night_surface` |
| `moss_dark` | `#3D523B` | Teks sukses/EXP di atas `paper`/`surface`, garis batas pill `moss` | Garis batas pill `moss` |
| `night` | `#1F2535` | Dasar warna scrim modal (`alpha 32%`) | Latar halaman utama mode gelap (`Scaffold`) |
| `night_surface` | `#2A3248` | — | Latar kartu, panel, dan banner mode gelap |
| `night_border` | `#3B4561` | — | Garis batas kartu & pemisah mode gelap |

### 3.2 Matriks Kontras WCAG 2.1 (Dihitung dengan Luminansi Relatif Resmi)

Seluruh pasangan aktif diuji otomatis terhadap batas WCAG 2.1 Level AA (`>= 4,5:1` untuk teks normal, `>= 3,0:1` untuk teks besar & komponen UI):

| Pasangan Teks / Latar | Hex Depan -> Belakang | Rasio Nyata | Standar WCAG 2.1 | Lokasi Pemakaian |
|---|---|---|---|---|
| `ink` di atas `surface` | `#2B3552` -> `#EFE8D6` | **9,91 : 1** | Lulus AAA (>= 7,0:1) | Teks utama di dalam kartu & tombol `surface` |
| `ink` di atas `paper` | `#2B3552` -> `#E6DCC6` | **8,89 : 1** | Lulus AAA (>= 7,0:1) | Judul seksi & teks utama di latar halaman |
| `ink_soft` di atas `surface` | `#4D5775` -> `#EFE8D6` | **5,85 : 1** | Lulus AA (>= 4,5:1) | Subjudul & keterangan di dalam kartu |
| `ink_soft` di atas `paper` | `#4D5775` -> `#E6DCC6` | **5,25 : 1** | Lulus AA (>= 4,5:1) | Teks sekunder di latar halaman |
| `surface` di atas `clay` | `#EFE8D6` -> `#8F4A33` | **5,38 : 1** | Lulus AA (>= 4,5:1) | Tombol CTA utama (`VoxelButtonVariant.primary`) |
| `paper` di atas `clay` | `#E6DCC6` -> `#8F4A33` | **4,83 : 1** | Lulus AA (>= 4,5:1) | Alternatif teks terang di atas `clay` |
| `surface` di atas `ink` | `#EFE8D6` -> `#2B3552` | **9,91 : 1** | Lulus AAA (>= 7,0:1) | Tombol sekunder, AppBar, judul kartu banner |
| `ochre` di atas `ink` | `#C7A25A` -> `#2B3552` | **5,04 : 1** | Lulus AA (>= 4,5:1) | Subjudul level/target di dalam kartu header `ink` |
| `ink` di atas `ochre` | `#2B3552` -> `#C7A25A` | **5,04 : 1** | Lulus AA (>= 4,5:1) | Badge sorotan kecil & nomor soal terjawab |
| `ink` di atas `moss` | `#2B3552` -> `#94A890` | **4,77 : 1** | Lulus AA (>= 4,5:1) | Pill status selesai & tombol sukses (`VoxelButtonVariant.success`) |
| `moss_dark` di atas `surface` | `#3D523B` -> `#EFE8D6` | **6,96 : 1** | Lulus AA (>= 4,5:1) | Label `+EXP`, `Hadiah diklaim`, penjelasan jawaban benar |
| `moss_dark` di atas `paper` | `#3D523B` -> `#E6DCC6` | **6,25 : 1** | Lulus AA (>= 4,5:1) | Teks sukses di atas latar halaman / well |
| `clay` di atas `surface` | `#8F4A33` -> `#EFE8D6` | **5,38 : 1** | Lulus AA (>= 4,5:1) | Teks peringatan/error & penjelasan jawaban salah |
| `clay` di atas `paper` | `#8F4A33` -> `#E6DCC6` | **4,83 : 1** | Lulus AA (>= 4,5:1) | Pesan validasi error di halaman autentikasi |
| `ink` di atas `sand` | `#2B3552` -> `#C8B38C` | **5,93 : 1** | Lulus AA (>= 4,5:1) | Komponen kontrol sekunder |
| `paper` di atas `night` | `#E6DCC6` -> `#1F2535` | **11,22 : 1** | Lulus AAA (>= 7,0:1) | Teks utama mode gelap di latar halaman |
| `paper` di atas `night_surface` | `#E6DCC6` -> `#2A3248` | **9,35 : 1** | Lulus AAA (>= 7,0:1) | Teks utama mode gelap di dalam kartu |
| `sand` di atas `night` | `#C8B38C` -> `#1F2535` | **7,48 : 1** | Lulus AAA (>= 7,0:1) | Teks sekunder mode gelap di latar halaman |
| `sand` di atas `night_surface` | `#C8B38C` -> `#2A3248` | **6,24 : 1** | Lulus AA (>= 4,5:1) | Teks sekunder mode gelap di dalam kartu |
| `surface` di atas `ink_muted` | `#EFE8D6` -> `#3A4668` | **7,62 : 1** | Lulus AAA (>= 7,0:1) | Tombol sekunder mode gelap |
| `ochre` di atas `night_surface` | `#C7A25A` -> `#2A3248` | **5,31 : 1** | Lulus AA (>= 4,5:1) | Aksen/peringatan teks mode gelap |
| `moss` di atas `night_surface` | `#94A890` -> `#2A3248` | **5,01 : 1** | Lulus AA (>= 4,5:1) | Teks sukses mode gelap |
| `paper` di atas `night_border` | `#E6DCC6` -> `#3B4561` | **6,98 : 1** | Lulus AA (>= 3,0:1 UI) | Kontras elemen batas mode gelap |

---

## 4. Aturan Pemakaian Aksen & Status Aksesibilitas

1. **Maksimal satu aksen utama per layar (`clay` `#8F4A33`):**
   - Gunakan `VoxelButtonVariant.primary` (`clay` dengan teks `surface`) hanya untuk aksi utama layar (mis. *Lanjutkan Belajar*, *Mulai Ujian*, *Masuk*).
   - Aksi pendukung memakai `VoxelButtonVariant.secondary` (`ink`) atau `VoxelButtonVariant.surface` (`surface` + garis `sand`).
2. **Larangan kombinasi kontras rendah:**
   - **Dilarang** memakai `ochre` (`#C7A25A`) sebagai warna teks di atas `paper` atau `surface`. `ochre` hanya boleh dipakai sebagai latar badge kecil dengan teks `ink` (`5,04:1`) atau sebagai subjudul di atas kartu gelap `ink`/`night_surface` (`>= 5,04:1`).
   - **Dilarang** memakai `moss` (`#94A890`) sebagai warna teks di atas `paper` atau `surface` (rasio hanya `1,86:1`). Untuk teks hijau/sukses di latar terang, wajib gunakan `mossDark` (`#3D523B`, `6,96:1`). Bila `moss` dipakai sebagai latar pill/tombol, teks di atasnya wajib `ink` (`4,77:1`).
3. **Status benar/salah tidak boleh hanya dibedakan warna:**
   - Setiap pilihan kuis/ujian yang telah dinilai wajib menyertakan indikator bentuk eksplisit selain warna latar dan garis batas:
     - **Jawaban benar:** ikon `Icons.check_circle_outline_rounded` + warna garis `mossDark` / teks `mossDark`.
     - **Jawaban salah yang dipilih:** ikon `Icons.cancel_outlined` + warna garis `clay` / teks `clay`.
     - **Pilihan sebelum dinilai:** indikator radio (`Icons.radio_button_checked_rounded` vs `Icons.radio_button_unchecked_rounded`).

---

## 5. Tipografi, Radius, Spasi, Elevasi, & Gerak

### 5.1 Skala Tipografi (`IeumTypography`)
- **Font Judul & Wordmark (`displayFontFamily`):** `Do Hyeon` — dipakai untuk wordmark `이음`, judul seksi utama, kartu kosakata utama, dan panduan goresan Hangul.
- **Font Antarmuka (`uiFontFamily`):** `Noto Sans KR` — dipakai untuk seluruh teks isi, tombol, label, soal bacaan Korea, dan penjelasan.

| Token Dart | Kunci JSON | Ukuran (dp/sp) | Pemakaian |
|---|---|---|---|
| `microSize` | `micro` | `10.0` | Persentase kecil penguasaan ubin Hangul |
| `labelSize` | `label` | `11.0` | Label bilah navigasi bawah & chip kontrol panggung 3D |
| `captionSize` | `caption` | `12.0` | Keterangan sekunder, badge status, metadata |
| `bodySize` | `body` | `15.0` | Teks isi utama, soal ujian, label tombol `VoxelButton` |
| `headingSize` | `heading` | `18.0` | Judul kartu & sub-seksi (`titleMedium`) |
| `titleSize` | `title` | `24.0` | Judul layar (`headlineMedium`) |
| `flashcardSize` | `flashcard` | `34.0` | Kata utama Hangul pada kartu SRS |
| `displayHeroSize` | `display_hero` | `40.0` | Wordmark utama `이음` di halaman pembuka |
| `hangulGlyphSize` | `hangul_glyph` | `116.0` | Siluet panduan goresan di kanvas Studio Hangul |

### 5.2 Skala Radius (`IeumRadius`) & Spasi (`IeumSpace`)

| Kelompok | Token | Nilai | Pemakaian Utama |
|---|---|---|---|
| **Radius** | `xs`, `s`, `m`, `l`, `pill` | `4`, `10`, `16`, `20`, `999` | Segmen blok (`xs`), kontrol/pilihan (`s`), kartu standar & tombol (`m`), banner/sheet/panggung 3D (`l`), chip/badge (`pill`) |
| **Spasi** | `xxs`, `xs`, `xsPlus`, `s`, `sPlus`, `mMinus`, `m`, `l`, `xl`, `xxl`, `stageInset` | `2`, `4`, `6`, `8`, `10`, `12`, `16`, `24`, `32`, `44`, `54` | Jarak mikro (`xxs`–`xsPlus`), jarak elemen sekelompok (`s`–`mMinus`), padding kartu & halaman (`m`), pemisah seksi (`l`–`xl`), target sentuh/ikon (`xxl`), ruang aman kontrol panggung 3D (`stageInset`) |
| **Elevasi** | `none`, `subtle`, `raised` | `0.0`, `1.0`, `2.5` | Kartu biasa (`none` + border `1px`), tombol `surface`/chip aktif (`subtle`), CTA utama & sekunder (`raised`) |
| **Gerak** | `fastMs`, `normalMs` | `150 ms`, `220 ms` | Respons mikro (`fast`), perpindahan tab & transisi komponen (`normal`), selalu menghormati `MediaQuery.disableAnimations` |

---

## 6. Anti-Pola Visual ("Menghindari Tampilan Generik Buatan AI")

Daftar hal yang **dilarang** di seluruh layar Ieum dan dijaga oleh tes statis `design_tokens_contrast_test.dart`:

1. **Tanpa literal visual di widget:** dilarang menulis `Color(0x...)`, `Colors.*`, `fontSize: <angka>`, `BorderRadius.circular(<angka>)`, atau `BoxShadow(...)` langsung di dalam `lib/features/` maupun `lib/core/widgets/`.
2. **Tanpa gradien jenuh, efek neon, glow, atau `BackdropFilter` blur:** semua permukaan memakai bidang matte solid sesuai karakter tanah liat voxel.
3. **Tanpa tumpukan kartu bershadow berat yang seragam:** kartu konten menggunakan bidang `surface` dengan border `1px sand` (`shadowDepth: 0`), bukan bayangan blok tebal di setiap kontainer.
4. **Tanpa warna pelangi dalam satu layar:** jangan memasang 3–4 badge berwarna cerah berbeda sekaligus; gunakan satu aksen utama (`clay`) dan sisanya permukaan netral (`paper`/`surface`/`ink`).
5. **Tanpa emoji Unicode sebagai ikon UI:** gunakan sprite voxel dari `AssetCatalog` atau ikon vektor monokrom yang konsisten.
6. **Tanpa konfeti atau animasi perayaan di tengah pengerjaan soal:** umpan balik perayaan hanya boleh muncul setelah sesi selesai atau saat membuka hadiah di luar sesi fokus.
