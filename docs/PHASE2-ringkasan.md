# Ringkasan Phase 2: mockup yang bisa dioperasikan

Periode: 3 Desember 2026. Rencana: [PHASE2.md](PHASE2.md).

**Hasil:** ke-13 layar Figma sudah dibangun dan bisa dipakai dari awal sampai
akhir dengan data palsu di memori: onboarding (peran + spirit + nama), Beranda,
Event + filter, detail event, gabung event, Agenda, check-in (simulasi) sampai
kartu check-in, Circle, Profil, Kartu bulanan, dan "Ganti peran". Tanpa login,
tanpa Firebase. Data kembali ke awal setiap app dimuat ulang (disengaja).

> **Penting:** layar 01-03 dibangun dari Figma langsung. Layar 04-13 dibangun dari
> **gambar acuan** (`design/reference/screens/`) karena batas Figma MCP habis lagi
> setelah sekitar 10 panggilan. Ukuran di dalam kartu adalah perkiraan dari gambar,
> jadi perlu dicek ulang terhadap Figma saat kuota pulih (utang nomor 1).

## Hasil per langkah

Semua langkah dikerjakan sekaligus atas permintaan pemilik repo ("kerjakan sampai
selesai"), jadi satu commit untuk seluruh Phase 2.

| # | Langkah | Hasil utama |
|---|---|---|
| 0 | Persiapan | Rencana [PHASE2.md](PHASE2.md) (`79b54a1`) |
| 1 | Data palsu + state | `lib/data/` (model, repository, data contoh), `lib/state/klima_session.dart` |
| 2 | Latar + kerangka | `KlimaBackground` (poligon dari Figma 29:7), `KlimaScreen` |
| 3 | Onboarding 01-03 | Hero bersobek, kartu peran, tile spirit, kolom nama; tema ikut spirit |
| 4 | Beranda 04 | Hero spirit, banner + QR, "Untuk kamu", tile Event mendatang, kebiasaan Hari ini |
| 5 | Event 09 | Chip filter kategori, banner event yang diikuti, Untuk kamu / Peran lain |
| 6 | Detail 10/11 | Event biasa dan event relawan; tombol bawah sesuai keadaan (gabung, terdaftar, hadir, penuh, selesai) |
| 7 | Agenda 05 | Kalender: hadir, terdaftar, hari ini; ganti bulan |
| 8 | Check-in 12/13 | QR asli (paket `qr`), tombol simulasi panitia, kartu check-in |
| 9 | Circle 06 | Event terdekat dengan peserta, tanpa peringkat |
| 10 | Profil 07 + Kartu bulanan 08 | Angka dihitung dari check-in; Ganti peran; Kartu bulanan |
| 11 | Verifikasi | Tes, analyze, browser, build rilis, ringkasan ini |

## Angka akhir

- `flutter analyze`: tidak ada masalah. `dart format`: `lib/` dan `test/` rapi.
- **138 tes otomatis lulus** di 12 file tes (Phase 1: 111):
  - `test/state/klima_session_test.dart`: aturan gabung, check-in, angka profil;
  - `test/app/router_test.dart`: 13 layar terbuka dengan isi aslinya, dial hanya di
    4 tab, onboarding mengubah peran/spirit/tema, gabung event, alur check-in sampai
    kartu, filter, ganti bulan, Ganti peran, tombol nonaktif, alamat salah;
  - `test/core/widgets/cards_test.dart`: banner, tag, tiket, kartu peran, QR.
- Tes sekarang memuat **font asli** (`test/flutter_test_config.dart`). Sebelumnya tes
  memakai font uji yang tiap hurufnya selebar ukuran font, sehingga muncul
  "overflow" yang tidak ada di layar sebenarnya.
- Paket baru: **`qr` 4.0.1** (pembuat QR, Dart murni, lisensi BSD-3, sekitar 90 KB,
  pemelihara: kevmoo). Dipilih menggantikan usulan
  `qr_flutter` karena lebih kecil; QR digambar sendiri dengan warna Klima.
- **Build rilis web berhasil** (85 detik): kode app 2,8 MB (Phase 1: 2,5 MB),
  aset 5,2 MB, font ikon Phosphor dipangkas ke 16 KB.
- **Penelusuran di Chrome 390 x 844:** semua layar 04-13 tampil, alur check-in
  sampai kartu berjalan, tidak ada error dari app di console (hanya pesan WebSocket
  alat debug).

## Bug yang ditemukan dan diperbaiki saat verifikasi

1. **Tombol QR di banner Beranda tidak terjangkau pembaca layar.** Kartu yang bisa
   ditekan menyembunyikan isinya dari pembaca layar, termasuk tombol di dalamnya.
   Sekarang tombol ditumpuk di atas kartu, bukan di dalamnya.
2. **Label "Raka & Kiki check-in" terpotong** jadi sekitar 82 px walau masih ada
   tempat: `Spacer` + `Flexible` membagi ruang 50:50. Diganti `spaceBetween`; tag
   juga memotong nama yang terlalu panjang dengan "...".
3. **Event di banner muncul dua kali** di layar Event (banner + "Untuk kamu").
   Figma tidak mengulangnya.

Ketiganya diberi tes supaya tidak terulang.

## Keputusan yang diambil (tanpa ditanya, karena diminta kerjakan sampai selesai)

Mohon dicek; semua mudah diubah.

| Topik | Keputusan |
|---|---|
| State | `ChangeNotifier` bawaan Flutter (`KlimaSession`) + `KlimaScope`, tanpa paket |
| Lapisan data | `EventRepository` + versi memori; Phase 4 tinggal membuat versi Firestore |
| Tanggal contoh | Relatif ke hari ini, jadi "Mulai 2 hari lagi" selalu benar. Akibatnya tanggal dan angka berbeda dari Figma (mis. Profil "4 bulan", bukan 3) |
| Ikon peran | Recycler = `recycle`, Gardener = `plant` |
| Gambar QR | Paket `qr` (bukan `qr_flutter`), lihat di atas |
| Isi QR | Alamat demo `klima://check-in/<id>?u=raka&demo=1`, **tanpa tanda tangan**. QR aman (ditandatangani server, sekali pakai) dibangun di Phase 4 |
| Check-in | Tombol "Simulasi: panitia memindai QR" menggantikan pemindai panitia |
| "Aku sudah punya akun" | Langsung masuk akun demo (belum ada login) |
| Akun demo | Tetap punya riwayat 4 event walau onboarding diulang |
| Ganti peran | Rute `/profil/peran`, membuka layar Pilih peran dengan tombol "Selesai" |
| Fitur belum ada | Bagikan, Simpan, Salin tautan, foto profil, pengaturan, pemilih area, ekspor: **nonaktif** |
| Kebiasaan harian | Bisa dicentang, per hari, hanya di memori; tidak dihitung sebagai poin |

## Yang masih terbuka (utang teknis)

1. **Cek ulang layar 04-13 terhadap Figma** saat kuota MCP pulih: jarak, ukuran
   ikon, dan bayangan di dalam kartu masih perkiraan dari gambar acuan.
2. **Komponen baru belum masuk `/gallery`** (aturan PHASE2.md). Acuan Figma per
   komponen belum bisa diambil karena batas MCP. Kerjakan bersama nomor 1.
3. **Teks besar (pengaturan ukuran huruf HP)** belum dites; beberapa tile berukuran
   tetap (tile kebiasaan, tile Event mendatang) bisa terpotong.
4. **Foto profil** di Kartu bulanan masih kotak "segera hadir".
5. Semua utang Phase 1 yang belum selesai tetap berlaku (Android, Berang, hero 3x,
   warna galat, `assets/dev/figma/` sebelum rilis, URL pagar, CanvasKit).

## Cara menjalankan

Dari folder `app/`: `flutter run -d chrome`, lalu atur Chrome ke ukuran HP
390 x 844 (lihat [PHASE1-ringkasan.md](PHASE1-ringkasan.md#cara-menjalankan)).
Alamat langsung, mis. `#/beranda`, `#/event/tanam-100-mangrove`,
`#/check-in/relawan-tanggap-banjir`.

Alur demo lengkap: Mulai -> pilih peran -> pilih spirit + nama -> Masuk ke Beranda ->
tombol QR di banner -> "Simulasi: panitia memindai QR" -> kartu check-in -> tutup ->
angka event di Beranda bertambah.

## Mini-pelajaran Phase 2

1. **State = satu sumber kebenaran.** Semua layar membaca `KlimaSession`. Saat
   kamu gabung event di detail, slot, Agenda, Beranda, dan Circle ikut berubah
   karena semuanya membaca data yang sama, bukan salinan masing-masing.
2. **Repository memisahkan "dari mana data" dan "bagaimana ditampilkan".** Layar
   tidak tahu data datang dari daftar di memori. Di Phase 4 kita ganti sumbernya
   ke Firestore tanpa menyentuh layar.
3. **Tanggal relatif membuat demo tidak basi.** Kalau data memakai tanggal tetap
   (31 Okt), bulan depan semua event sudah "selesai".
4. **Tes harus memakai kondisi asli.** Font uji Flutter membuat teks jauh lebih
   lebar, sehingga muncul error palsu. Setelah font asli dimuat, yang tersisa justru
   bug sungguhan (label terpotong).
5. **Aksesibilitas bisa rusak tanpa terlihat.** Tombol QR tampak normal dan bisa
   diklik, tapi pembaca layar tidak bisa menemukannya. Hanya tes semantik yang
   menangkapnya.
6. **Jangan berpura-pura.** Fitur yang belum ada dibuat nonaktif, dan simulasi
   check-in diberi label "Simulasi" dengan jelas, supaya penguji tidak mengira
   fiturnya sudah jadi.

## Berikutnya

Sebelum Phase berikut: cek manual (lihat [PHASE2.md](PHASE2.md#yang-dicek-manual-oleh-tim)),
lalu cek ulang layar 04-13 terhadap Figma saat kuota pulih.
