---
name: ieum-check
description: Gerbang kualitas sebelum commit untuk repo ieum (Flutter & Python assets).
---

# Ieum Quality Check

Jalankan seluruh pemeriksaan berikut dari root repo `D:\ngoding\ieum` sebelum commit atau push:

1. `cd app; dart format --output=none --set-exit-if-changed .`
2. `cd app; flutter analyze`
3. `cd app; flutter test`
4. `python -m pytest source_assets/tests/ -v`
5. Laporkan hasil nyata (lulus/gagal dan jumlah tes). Jangan commit atau push secara otomatis dari skill ini.
