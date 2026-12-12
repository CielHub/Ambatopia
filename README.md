# Project Growtopian (Ambatopia)

Script automation untuk game **Growtopian** (sistem mirip Growlock/Growtopia),
porting dari AmbaHub. Target diganti dari Suntopia ke Growtopian oleh user
12 Des 2026 20:20 WIB karena **Suntopia baru rilis besok (13 Des 2026)** —
project Suntopia (`~/workspace/suntopia/`) diparkir, probe-nya tetap ada di
repo ini (`probe-suntopia-1.lua`) dan siap dipakai sesudah rilis.

Repo **CielHub/Ambatopia** (publik, `main`) dipakai untuk Growtopian —
namanya memang pas: Amba + Growtopian.

## Aturan pemisahan

1. Folder sendiri `~/workspace/growtopian/`, terpisah dari AmbaHub/Growlock
   (`ambafix/`), GrowCity (`growcity/`), dan Suntopia (`suntopia/`).
2. Deliverable bernama `growtopian.lua`, seri versi sendiri (`Topian v0.x`),
   folder config in-game `KzoyzTopian`.
3. Snapshot tiap versi terkirim ke `versions/growtopian-v<versi>.lua`.
4. Jangan tambah local lepas di level chunk (batas 200 live local executor);
   state adapter dikelompokkan ke satu tabel (mis. `Tp`).
5. Probe dulu, bukan salin mentah AmbaHub: `k.lua` menunggu `Shared`,
   `WorldRemotes`, `GameGui` pakai `WaitForChild` tanpa timeout — struktur
   beda sedikit = hang diam tanpa window/error (pelajaran GrowCity).

## Status

- [x] 12 Des 2026: `probe-growtopian-1.lua` disiapkan (struktur + tanda
      tangan getgc + teks GUI + tipe id ItemDB; read-only, compile Luau OK).
- [x] Probe-1 dijalankan user 12 Des 21:31 WIB (PlaceVersion 51, laporan
      parsial terpotong di bagian F): Growtopian saudara dekat Growlock —
      Shared/WorldRemotes/GameGui ada, ItemDB 11.793 entri id angka,
      World Lock=242, Net call/ask/buy/drop/leave, WorldMenu di
      Client.UI. Temuan: `PROBE1-FINDINGS.md`.
- [x] **Topian v0.1.0**: salinan AmbaHub v8.2.6, hanya identitas diganti
      (Ambatopia/KzoyzTopian) + default blacklist/whitelist Penjaga
      dikosongkan. Compile Luau OK. Menunggu tes in-game bertahap:
      window → gerak → 1 aksi place/break → Farmer kecil → Pabrik.

## Loadstring

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/CielHub/Ambatopia/main/growtopian.lua"))()
```

Probe:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/CielHub/Ambatopia/main/probe-growtopian-1.lua"))()
loadstring(game:HttpGet("https://raw.githubusercontent.com/CielHub/Ambatopia/main/probe-growtopian-2.lua"))()
```

Probe-2 membedah Trees + Animation yang NO di tes pertama Topian v0.1.0
(window muncul, refs inti OK semua; user 12 Des 20:50: gerak + aksi aman,
minta kejar animasi tangan).
