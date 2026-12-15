# Proposal API: Emosi AI Tutor SSE `event: meta` & Persistensi Layer Avatar

Status: `Proposed` (butuh persetujuan user sebelum implementasi di `ieum-backend`)

## 1. Event SSE `event: meta` pada `/v1/tutor/stream`

Saat ini `POST /v1/tutor/stream` mengirim chunk `data: {"token":"..."}` dan diakhiri `data: [DONE]`. Untuk mendukung perubahan ekspresi `VoxelTutor` (`cheer`, `think`, `sadSoft`) dan koreksi kata secara deterministik:

### Format Tambahan (tepat sebelum `data: [DONE]`)
```text
event: meta
data: {"mood":"praise","corrections":[{"wrong":"가요요","right":"가요"}]}

data: [DONE]
```
- `mood` opsional bernilai `"praise" | "neutral" | "hint"`.
- Tidak mengubah migrasi DB `goose`.

## 2. Persistensi `avatar_config.layers` pada `PATCH /v1/profile`

Saat ini `domain.AvatarConfig` di Go hanya memetakan `base`, `preset`, dan `palette` (kolom DB bertipe `JSONB` sudah siap).

### Perubahan Go Usulan
- Tambahkan field opsional `Layers` (`hair`, `outfit`, `accessory`, `expression`) pada `domain.AvatarConfig` dan validasi whitelist ID item terhadap daftar aset resmi di `manifest.json`.
- Tidak butuh migrasi SQL baru karena kolom `profiles.avatar_config` sudah `JSONB`.
