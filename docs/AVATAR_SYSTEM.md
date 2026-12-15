# Avatar System

Status dokumen: In Progress (Tahap C dirender, menunggu persetujuan Checkpoint C).

## Cakupan tahap pertama

- 1 model dasar (`default`, tinggi 16 voxel: kepala `6×6×6`, badan+lengan `6×4×6`, kaki `4×3×4` pada tapak `6×3×4`)
- 3 preset karakter (`preset_01`, `preset_02`, `preset_03`)
- 4 rambut (`short_01`, `bob_01`, `bun_01`, `parted_01`)
- 4 pakaian (`casual_01`, `hoodie_01`, `cardigan_01`, `hanbok_01`)
- 4 aksesori (`glasses_01`, `beanie_01`, `headphones_01`, `scarf_01`) + `none`
- 5 ekspresi (`neutral`, `happy`, `thinking`, `surprised`, `proud`) pada grid 1/2 unit di wajah (`y = -1` setengah-unit)
- 1 karakter tutor Ieum (`tutor_ieum`, pakaian `tutor_01`)

Tambah variasi hanya setelah karakter dasar disetujui (Checkpoint C).

## Prinsip teknis

- Runtime Flutter memakai sprite 2D hasil render (`512×512` PNG transparan), bukan scene 3D penuh (D-006, Proposed).
- Konfigurasi disimpan sebagai ID bagian dan warna/palet (`AvatarConfig`), bukan gambar per pengguna. Contoh hasil serialisasi ada di `assets/characters/avatar/avatar_presets_preview.json`.
- Kamera karakter: 3/4 depan ortografik (`yaw 18°`, `pitch 14°`) dengan bounding box kanonik tetap agar skala dan garis dasar semua karakter identik.
- Urutan render: bayangan lantai → badan/pakaian/rambut (1 unit) → detail ekspresi & kacamata (1/2 unit).
- Aturan kompatibilitas: `bun_01` tidak kompatibel dengan `beanie_01` maupun `headphones_01` (ditolak oleh `validate_avatar_config`).
