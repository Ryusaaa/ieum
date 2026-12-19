# Setup Kustomisasi Antigravity — Ieum

Dibuat pada tahap **O0** sesuai `IEUM_OVERHAUL_PROMPT.md` §10.2.

## Berkas yang Dibuat & Ukurannya

| Jenis | Path | Trigger / Penemuan | Ukuran |
|---|---|---|---|
| Rule | `.agents/rules/ieum-design-motion.md` | `trigger: glob` (`app/lib/**/*.dart`) | ~870 byte (< 4.000 byte batas) |
| Skill | `.agents/skills/ieum-motion-system/SKILL.md` | On-demand lewat deskripsi / nama | ~1.050 byte |
| Skill | `.agents/skills/ieum-check/SKILL.md` | Gerbang kualitas baca-saja (tanpa `// turbo` push/hapus) | ~450 byte |
| Skill | `.agents/skills/ieum-device-test/SKILL.md` | Langkah manual uji perangkat fisik | ~780 byte |

## Catatan Penemuan & Anggaran Rule
- `AGENTS.md` (selalu aktif): **5.020 byte** (jauh di bawah batas 24.000 byte per berkas; tidak menambah rule `always_on` baru).
- Jalur penemuan terverifikasi dari skill bawaan `agy-customizations`: `.agents/rules/*.md` dan `.agents/skills/*/SKILL.md` di root repositori.
- Untuk pemanggilan workflow dengan garis miring (`/ieum-check`), panel Customizations Antigravity dapat menautkan skill/workflow sesuai UI IDE lokal.
