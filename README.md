# Project Suntopia — ST v0.2.2 Auto Connect hidup lagi (draf lokal, 13 Des 2026)

> **Jangan execute AmbaHub/Growtopian mentah di Suntopia** — anti-cheat
> mendeteksi `Hook:Keybind.isDown` karena script itu mengganti
> `WorldMenu.isDown` saat load. `suntopia.lua` ST v0.1.0 adalah port
> hook-free: gerak via VirtualInputManager (terbukti probe-3), tanpa
> mengganti fungsi game apa pun. Draf ini **belum di-push** dan
> **belum tes in-game**; bahas dulu, baru push (aturan user).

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
- [x] 13 Des 2026: anti-cheat `Hook:Keybind.isDown` terbukti dari wrapper
      `isDown` AmbaHub (`ANTICHEAT-HOOK-AUDIT.md`). Probe-2 memetakan
      WorldMenu/KEYS, probe-3 membuktikan gerak VirtualInputManager
      (delta +5,50 tile, mapping A/D/W/S/Q) — `PROBE2-FINDINGS.md`.
- [x] 13 Des 2026: **`suntopia.lua` ST v0.1.0 draf lokal siap** (basis
      AmbaHub k.lua, identitas AmbaSun/KzoyzSun, blacklist/whitelist
      kosong). Hook-free total: tanpa wrapper isDown, tanpa jammerOn,
      tanpa Mode Lite, tanpa animasi setupvalue; Speed/Fly field-write
      ditahan. Semua fitur ditahan menolak dengan pesan
      "tidak tersedia di Suntopia (anti-cheat hook)".
      Compile Luau lolos, audit grep bersih. **Belum push, belum tes.**
- [x] 13 Des 2026: ST v0.1.0 di-push + tes user: window/gerak VIM
      aman, place berhasil lalu kick `ForeignCall:Net.tile` —
      anti-cheat juga mendeteksi pemanggilan fungsi game dari thread
      executor. Config fitur aktif menyebabkan kick loop; user hapus
      config, window bisa muncul lagi.
- [x] 13 Des 2026: **ST v0.1.1 safe-boot draf lokal siap, belum push.**
      Fitur tidak auto-nyala saat execute (config toggle aksi tidak
      dipasang, start fitur digerbang selama boot, sapu bersih sebelum
      INIT, Penjaga/Rejoin-resume tidak auto). Semua jalur aksi yang
      memanggil fungsi game (place/break/punch/drop/splice/vending/
      Net.call/World.call/leave/enter) menolak anggun
      "ditahan di Suntopia (ForeignCall)"; spy Diagnosa Shop (wrapper
      Net.call/World.call) dibuang. Gerak VIM + diagnosa read-only +
      Growscan tetap jalan. Jalur place/punch via input = probe
      terpisah berikutnya.
- [x] 13 Des 2026: v0.1.1 di-push + tes user lolos (window muncul,
      Auto Farm manual RUNNING, aksi ditahan ForeignCall, tidak kick;
      refs OK). Probe-4 v3 membuktikan place klik mouse TANPA
      GuiInset (panel harus disembunyikan, window menelan klik).
- [x] 13 Des 2026: **ST v0.2.0 mesin aksi klik draf lokal siap,
      belum push.** sendSetTile fg id~=0 = klik tile tanpa inset,
      item dipilih via tombol slot One-Four/klik quickbar dan
      diverifikasi `Inv.selected`, hasil diverifikasi grid berubah;
      tryBreak fg = klik tangan kosong berulang, broke hanya kalau
      grid berubah, hit dibatasi. Klik tertutup window AmbaSun
      ditolak + minta minimize. bg/hapus + jalur ForeignCall lain
      tetap digerbang, safe-boot tetap. Compile + audit grep bersih.
- [x] 13 Des 2026: **ST v0.2.1 draf lokal siap, belum push.**
      Tes v0.2.0 user: window sudah minimize tapi place tetap
      ditolak "tertutup window" (false positive: scan menghitung
      semua GuiObject Visible sendiri, termasuk anak window
      minimize/ScreenGui Enabled=false/frame Active=false/toast).
      v0.2.1 hanya menghitung GuiButton/TextBox/Active=true dengan
      rantai Visible+Enabled penuh, bukan toast, cache 0,5 dtk,
      dan penolakan menyebut nama GUI penutupnya. Window tidak
      disembunyikan otomatis (root WindUI tidak dipegang; risiko
      mengunci user + flicker).
- [x] 13 Des 2026: `probe-suntopia-5.lua` read-only disiapkan lokal (dump kandidat celah CELAH-MAP: Hud range/power, fungsi tangan, World/State/outfit/drops/ItemDB; nol mutasi/klik/input, belum push/tes).
- [x] 13 Des 2026: `probe-suntopia-6.lua` disiapkan lokal (tabel adminRangeOff/isStaffCached/reachBonus, World finder longgar, dig/hits/reach ItemDB, Hud+pegangan, satu klik tile +5,0 di luar range 2,5; nol mutasi field, belum push/tes).
- [x] 13 Des 2026: `probe-suntopia-7.lua` disiapkan lokal (satu variabel reachBonus=6 ke semua salinan edItemStats, ukur punchRange/buildRange, satu klik tile +5,0, reachBonus dikembalikan selalu termasuk saat error; belum push/tes).
- [x] 13 Des 2026: `probe-suntopia-8.lua` read-only disiapkan lokal (cari tabel live reachBonus: fungsi berkonstanta edItemStats + upvalue dalam, Hud mentah, pemilik adminRangeOff/isStaffCached, identitas salinan antar panggilan + sesudah ganti pegangan hitung mundur 8 dtk; nol mutasi/klik, belum push/tes).
- [x] 13 Des 2026: **ST v0.2.2 draf lokal siap, belum push.**
      Satu perbaikan: sapuan safe-boot tidak lagi mematikan
      Auto Connect (baris `UI.AutoConn.On = false` dihapus +
      komentar; AutoConn hanya scan read-only findRefs, bukan
      fitur aksi). Label header + Author v0.2.2. Safe-boot fitur
      aksi, gerbang ForeignCall, mesin klik v0.2.1 utuh.
      Compile + audit hook bersih, diff vs v0.2.1 hanya 3 titik.
      Tes: execute -> refs OK tanpa Connect manual; pindah
      world -> Auto Connect menyambung sendiri; lanjut fase
      break Auto Farm.
- [ ] Urutan tes user v0.2.1 (sesudah bahas + gas push):
      1. taruh Dirt di quickbar slot 1-4, minimize window;
      2. Auto Farm Dirt kecil (grid kecil, Place+Break): block
         terpasang beneran, lalu pecah, hitungan Place/Break sesuai
         tile yang berubah, tidak kick;
      3. kalau gagal: catat pesan status (quickbar/window/klik tidak
         terbukti) + screenshot.
- [x] Repo GitHub: **CielHub/Ambatopia** (publik, `main`) — dibuat manual oleh
      user 12 Des 2026 19:06 sesudah pembuatan via connector gagal 403
      (GitHub App tidak punya izin bikin repo). Sync record:
      `~/workspace/suntopia.muse-github-snapshot-sync.json`.
- Loadstring probe:

  ```lua
  loadstring(game:HttpGet("https://raw.githubusercontent.com/CielHub/Ambatopia/main/probe-suntopia-1.lua"))()
  ```
- [ ] 14 Des 2026: probe-8 v2 lokal (scan getgc diulang maks 6x sampai Hud+Inv ketemu, semua dump dari scan berhasil yang sama; laporan v1 membuktikan getgc berubah/terpotong antar panggilan; belum push/tes).
- [ ] ST v0.2.3 lokal (satu pemetaan koordinat: Calib hanya titik klik, tile logika tanpa Calib; verifikasi tetangga + anti ulang place; Fist id 18; status break jujur; compile OK, belum push/tes).
