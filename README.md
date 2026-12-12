# Project Suntopia

Script automation untuk game **Suntopia** (sistem mirip Growlock/Growtopia).
Dimulai 12 Des 2026 atas permintaan user ("lagi nyoba map baru namanya suntopia,
mirip sama growlock juga, gas porting SC nya").

Project ini TERPISAH penuh dari AmbaHub/Growlock (`~/workspace/ambafix/`) dan
GrowCity (`~/workspace/growcity/`) supaya ketiganya tidak saling nabrak.

## Aturan pemisahan (wajib diikuti setiap sesi)

1. **Folder sendiri:** semua file Suntopia hidup di `~/workspace/suntopia/`.
2. **Nama file deliverable beda:** file kerja/deliverable bernama `suntopia.lua`,
   BUKAN `k.lua` / `growcity.lua` — supaya tidak ketukar file versi lain.
3. **Seri versi sendiri:** label versi mulai dari seri sendiri (`ST v0.1.0`),
   tidak melanjutkan seri AmbaHub/GrowCity.
4. **Folder config di dalam game beda:** `KzoyzSun` (AmbaHub `KzoyzOpus`,
   GrowCity `KzoyzCity`) supaya setting tidak saling menimpa di executor yang sama.
5. **Snapshot tiap versi terkirim** ke `versions/suntopia-v<versi>.lua` sebelum
   mengedit untuk versi berikutnya (pelajaran rollback AmbaHub).
6. **Jangan tambah local lepas di level chunk** — batas 200 live local executor;
   kelompokkan state baru ke satu tabel adapter (mis. `St`).

## Kenapa probe dulu, bukan langsung salin AmbaHub

AmbaHub `k.lua` di baris awal menunggu `Shared`, `WorldRemotes`, dan `GameGui`
pakai `WaitForChild` tanpa timeout. Kalau struktur Suntopia beda sedikit saja,
salinan mentah akan menggantung diam-diam: tidak ada window, tidak ada error
(pelajaran GrowCity: WorldRemotes tidak ada = hang). Jadi porting dimulai dari
probe read-only untuk membuktikan struktur Suntopia, baru adapter ditulis dari
hasil probe — mesin Pabrik/Farmer/A* disalin, lapisan sentuh game diganti.

## Status

- [x] 12 Des 2026: project dibuat, `probe-suntopia-1.lua` disiapkan
      (struktur + tanda tangan getgc + teks GUI; read-only, tanpa remote/gerak).
- [ ] User menjalankan probe di dalam world Suntopia, tempel laporannya.
- [ ] Dari laporan: tentukan basis porting (AmbaHub penuh vs inti v7.4 ala
      GrowCity) + tulis adapter `St`, lalu `suntopia.lua` ST v0.1.0.
- [x] Repo GitHub: **CielHub/Ambatopia** (publik, `main`) — dibuat manual oleh
      user 12 Des 2026 19:06 sesudah pembuatan via connector gagal 403
      (GitHub App tidak punya izin bikin repo). Sync record:
      `~/workspace/suntopia.muse-github-snapshot-sync.json`.
- Loadstring probe:

  ```lua
  loadstring(game:HttpGet("https://raw.githubusercontent.com/CielHub/Ambatopia/main/probe-suntopia-1.lua"))()
  ```
