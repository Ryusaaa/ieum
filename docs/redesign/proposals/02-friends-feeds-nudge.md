# Proposal API & Migrasi: Friends, Feeds & Nudge

Status: `Proposed` (butuh persetujuan user sebelum implementasi di `ieum-backend`)

## Ringkasan
Tabel `friendships` dan `feed_posts` sudah tersedia di `00002_profile_stats_language_social.sql`, namun endpoint HTTP Go dan tabel `friend_nudges` belum dibuat.

## Migrasi `goose` Usulan (`00007_friend_nudges.sql`)

```sql
-- +goose Up
CREATE TABLE IF NOT EXISTS friend_nudges (
    id UUID PRIMARY KEY,
    sender_id UUID NOT NULL REFERENCES profiles(user_id) ON DELETE CASCADE,
    recipient_id UUID NOT NULL REFERENCES profiles(user_id) ON DELETE CASCADE,
    message_code TEXT NOT NULL CHECK (message_code IN ('cheer', 'study_ping', 'streak_highfive')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CHECK (sender_id <> recipient_id)
);

CREATE INDEX IF NOT EXISTS idx_friend_nudges_recipient_created
    ON friend_nudges (recipient_id, created_at DESC);

-- +goose Down
DROP INDEX IF EXISTS idx_friend_nudges_recipient_created;
DROP TABLE IF EXISTS friend_nudges;
```

## Kontrak Endpoint
- `GET /v1/friends` — daftar teman (`accepted`) + ringkasan `streak_days`, `level`, `avatar_config`.
- `POST /v1/friends/request` — `{"target_user_id": "..."}` -> `201 Created`.
- `POST /v1/friends/nudge` — `{"recipient_id": "...", "message_code": "cheer"}` -> dibatasi 1 nudge per pasang teman per 24 jam (`429 Too Many Requests` jika berulang).
- `GET /v1/feeds` — daftar `feed_posts` teman & diri sendiri (tanpa komentar publik untuk menjaga moderasi).
- `POST /v1/feeds` — `{"post_type": "milestone|streak|note", "body": "..."}` -> `201 Created`.
