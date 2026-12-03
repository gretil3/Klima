# Phase 2: mockup yang bisa dioperasikan

> **Status: SELESAI (3 Desember 2026).** Hasil, keputusan, dan utang: [PHASE2-ringkasan.md](PHASE2-ringkasan.md).

Tujuan: semua 13 layar Figma dibangun sesuai desain dan bisa dipakai dari awal
sampai akhir (onboarding -> gabung event -> check-in -> kartu), memakai **data palsu
di memori**. Tanpa login, tanpa membaca atau menyimpan ke Firebase. Data hilang saat
app dimuat ulang; itu disengaja.

Cara tes: Chrome 390 x 844 (belum ada kabel USB ke HP). Bandingkan dengan Figma dan
`design/reference/screens/`.

Kerjakan **satu langkah per giliran**. Setiap langkah selesai hanya jika kriterianya
terbukti (tes + cek di Chrome), bukan diasumsikan. Pemilik repo commit setelah tiap
langkah, lalu bilang "lanjut".

| # | Langkah | Layar dan komponen (node Figma) | Selesai bila |
|---|---|---|---|
| 0 | Persiapan | Cek akses Figma MCP, rencana ini | Figma bisa dibaca, rencana disetujui |
| 1 | Data palsu + state | Model event, peran, spirit, pendaftaran, check-in, peserta; data contoh Jabodetabek; state app (nama, peran, spirit, event yang diikuti) | Tes model dan state lulus; data bisa diganti ke Firestore di Phase 4 tanpa mengubah layar |
| 2 | Latar dan kerangka layar | Latar poligon (Assets 42:151), kerangka layar bersama (area aman, header, isi yang bisa digulir, tombol bawah) | Semua placeholder memakai latar yang sama seperti Figma |
| 3 | Onboarding 01-03 | 29:6, 29:36, 29:160 + Role card (39:244), Spirit tile (39:312), Text field (39:328) | Pilih peran dan spirit tersimpan; warna app ikut spirit; selesai -> Beranda |
| 4 | Beranda 04 | 31:36 + Spirit hero (38:211), Event banner (38:239), Event card compact (38:324), Upcoming tile (38:333), Daily habit (38:351); dial terbuka (45:151) | Isi dari state (nama, jumlah event, spirit); kartu membuka detail |
| 5 | Event 09 | 33:91 + Event row (38:286), filter chip | Filter kategori bekerja; baris membuka detail |
| 6 | Detail event 10/11 | 33:223, 33:328 + Event hero (38:257), Description (38:394), Bring tile (38:404), Requirement tile (38:441); state komponen (50:217) dan "sudah gabung" (56:517) | Gabung / daftar mengubah tampilan dan slot; tercatat di Agenda |
| 7 | Agenda 05 | 31:159 + Calendar (38:493) | Tanggal hadir, terdaftar, dan hari ini sesuai state; ganti bulan bekerja |
| 8 | Check-in 12 + Kartu check-in 13 | 34:132, 34:190 + QR card (39:339), Kartu check-in (39:369) | QR tampil; check-in disimulasikan; kartu memakai spirit dan event yang benar |
| 9 | Circle 06 | 31:254 + Circle card (38:370) | Event terdekat dengan peserta (tanpa peringkat) |
| 10 | Profil 07 + Kartu bulanan 08 | 32:65, 32:152 + Stat card (38:455), List (38:468), Kartu bulanan (39:418) | Angka dihitung dari check-in di state; "Ganti peran" bekerja |
| 11 | Verifikasi dan pelajaran | Semua layar | Analyze bersih, semua tes lulus, alur penuh berjalan di Chrome tanpa error, ringkasan + mini-pelajaran ditulis |

## Aturan
- Tidak ada gamifikasi: tanpa poin, level, atau peringkat. Circle tidak mengurutkan orang.
- Fitur yang belum ada (share, simpan, salin tautan, foto profil, pengaturan, pemilih
  area) tetap **nonaktif**, bukan pura-pura berhasil.
- Layar hanya membaca data lewat lapisan data (repository), tidak langsung dari daftar
  data palsu. Di Phase 4 lapisan itu diganti Firestore.
- Paket baru diajukan dulu dengan nama, sumber, ukuran, dan lisensi.
- Komponen baru juga masuk galeri `/gallery` beserta acuan Figma-nya.
- Nama dan orang di data contoh fiktif.

## Hemat panggilan Figma
Paket Figma kita Starter dengan seat Full. Dokumentasi Figma tidak menyebut batas
untuk kombinasi ini, dan pada 22 November batasnya sempat habis. Karena itu:
- baca setiap layar dan grup komponen **sekali**, lalu simpan gambarnya di
  `design/reference/` supaya tidak perlu dibaca ulang;
- untuk perbandingan cepat, pakai gambar acuan lokal dulu.

## Keputusan yang dibutuhkan (diminta saat langkahnya tiba)

| Langkah | Topik | Usulan |
|---|---|---|
| 1 | Cara menyimpan state | Bawaan Flutter (`ChangeNotifier`), tanpa paket baru. Alternatif: Riverpod |
| 1 | Tanggal data contoh | Relatif ke hari ini (supaya "Mulai 2 hari lagi" selalu benar), bukan tanggal persis Figma (Okt 2026) |
| 3 | Ikon peran Recycler dan Gardener | Phosphor `recycle` dan `plant` (sudah dibundel) |
| 3 | Warna galat | Tetap sementara `#BA1A1A`; hanya dipakai bila nama kosong |
| 8 | Gambar QR | Paket `qr_flutter` (diajukan saat langkah 8). **Dipakai: `qr`** (lebih kecil), lihat ringkasan |
| 10 | "Ganti peran" | Membuka ulang layar Pilih peran, tersimpan di memori |

## Yang dicek manual oleh tim
1. Tampilan tiap layar dibandingkan dengan Figma, terutama "rasa" desain.
2. Teks Bahasa Indonesia: nada dan istilah.
3. Data contoh: realistis dan sesuai proposal.
4. Commit dan push setelah tiap langkah.
5. Opsional, bila kabel USB ada: tes di HP (area aman bawah, tombol kembali, getaran).

## Menjalankan
Sama seperti Phase 1, lihat [PHASE1.md](PHASE1.md#menjalankan-di-chrome).
