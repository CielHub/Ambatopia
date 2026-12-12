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
- [ ] User menjalankan probe di dalam world Growtopian, tempel laporannya.
- [ ] Dari laporan: tentukan basis porting (AmbaHub penuh vs inti v7.4 ala
      GrowCity) + tulis adapter, lalu `growtopian.lua` Topian v0.1.0.

## Loadstring probe

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/CielHub/Ambatopia/main/probe-growtopian-1.lua"))()
```
