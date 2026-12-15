# Proposal API & Migrasi: Streak Freeze

Status: `Proposed` (butuh persetujuan user sebelum implementasi di `ieum-backend`)

## Ringkasan
Memungkinkan pengguna membeli dan mengaktifkan *Streak Freeze* menggunakan EXP untuk menjaga `streak_days` tetap utuh saat melewatkan satu hari belajar.

## Migrasi `goose` Usulan (`00006_streak_freezes.sql`)

```sql
-- +goose Up
ALTER TABLE profile_stats
    ADD COLUMN IF NOT EXISTS streak_freezes INTEGER NOT NULL DEFAULT 0 CHECK (streak_freezes >= 0),
    ADD COLUMN IF NOT EXISTS last_freeze_used_date DATE;

-- +goose Down
ALTER TABLE IF EXISTS profile_stats
    DROP COLUMN IF EXISTS last_freeze_used_date,
    DROP COLUMN IF EXISTS streak_freezes;
```

## Kontrak Endpoint

### `POST /v1/stats/streak-freeze/purchase`
- Auth: `Bearer <access_token>`
- Request: `{"cost_exp": 100}`
- Validasi server: cek `profile_stats.exp >= 100`, kurangi `exp`, tambah `streak_freezes + 1` dalam satu transaksi.
- Response `200 OK`:
```json
{
  "streak_freezes": 1,
  "remaining_exp": 320
}
```
- Error: `400 Bad Request` (`insufficient_exp`).
