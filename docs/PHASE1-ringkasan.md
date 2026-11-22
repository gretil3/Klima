# Ringkasan Phase 1: design system dan rangka navigasi

Periode: 17 sampai 22 November 2026. Rencana: [PHASE1.md](PHASE1.md).

**Hasil:** semua token, font, gambar, dan komponen dari halaman Components Figma
sudah ada di app dan cocok dengan Figma. 13 layar placeholder sudah bisa
dinavigasi lewat navbar dial, dan tes Firebase Phase 0 tetap hijau di rute dev.

## Hasil per langkah

| # | Langkah | Hasil utama | Commit |
|---|---|---|---|
| 0 | Rapikan repo | `design/`, `docs/`, `app/assets/`, gambar acuan | `0b1ea04` |
| 1 | Token | Warna 60/30/10, 7 palet spirit, tipografi, spasi, radius, bayangan keras (`lib/core/theme/`) | `26a6f31` |
| 2 | Tema + font | Nunito 700/800/900 dibundel, `KlimaTheme.light()`, spirit aktif lewat `KlimaSpiritTheme` | `431eb08` |
| 3 | Aset | 7 mascot (160/320/480 px, transparan) + hero, `KlimaAssets` | `3f5ee6c` |
| 4 | Tombol | 8 tombol di atas `KlimaPressable`; ikon Phosphor Bold dibundel; token label | `ce4c453` |
| 5 | Tag + elemen | Tag status/kategori/identitas, tile tanggal, strip tiket, emblem heksagon, tumpukan spirit | `7638666` |
| 6 | Header | Main, sub, onboarding, sparkle | `dab22e4` |
| 7 | Navbar dial | Tertutup/terbuka, animasi, scrim, fokus keyboard, pembaca layar | `f0ff156` |
| 8 | Router | `go_router`, 13 layar placeholder, shell dengan dial di 4 tab | `fbccdc0` |
| 9 | Galeri | `/gallery` (debug): komponen berdampingan dengan acuan Figma | `ffeb4bb` |
| 10 | Tes Firebase | `main.dart` menjalankan app; tes di `/dev/firebase-check` (debug), 4/4 hijau | `848a343` |
| 11 | Verifikasi | Analyze bersih, 111 tes lulus, build rilis web berhasil, ringkasan ini | (commit ini) |

## Angka akhir

- `flutter analyze`: tidak ada masalah. `dart format`: seluruh `lib/` dan `test/` rapi.
- **111 tes otomatis lulus** di 10 file tes: token, tema, aset, tombol, tag/elemen,
  header, dial, router, galeri, cek Firebase.
- Paket baru di Phase 1 hanya **`go_router`** (+ `logging`). Font Nunito dan ikon
  Phosphor dibundel sendiri, tanpa paket.
- **Build rilis web berhasil** (`flutter build web --release`, 66 detik):
  - font ikon Phosphor dipangkas otomatis dari 495 KB ke **3,7 KB** (99,2%);
  - rute dev (`/gallery`, `/dev/firebase-check`) **tidak ada** di kode rilis;
  - kode app 2,5 MB, aset 5,2 MB (font 0,4 MB, gambar 3,3 MB, acuan dev 0,16 MB);
    folder `canvaskit` 37 MB adalah salinan mesin gambar Flutter web untuk
    berbagai browser, bukan kode Klima.
- **Penelusuran 13 layar di Chrome**: semua tampil dengan nomor dan header yang
  benar, dial hanya di 4 tab utama, **tidak ada error dari app di console**
  (hanya pesan WebSocket alat debug setelah server dinyalakan ulang).

## Keputusan tim yang dicatat

| Topik | Keputusan |
|---|---|
| Warna spirit 10% | `spiritSample` hanya contoh; UI selalu memakai `SpiritPalette` pilihan pengguna |
| Radius di luar skala | 16 dan 22 dibulatkan ke 18 (card) |
| Bayangan kartu spirit | 4 px (ikuti komponen, bukan spesimen 3 px) |
| Warna on-colour | `inkOnOrange`, `textOnDark`, `trackOnDark` dijadikan token |
| Font | Nunito statis 700/800/900 saja (tanpa 400), dibundel |
| Ikon | Phosphor Bold dibundel sendiri karena `phosphor_flutter` rusak di Flutter 3.50 |
| Label tombol | Ikuti Figma persis: token `label16/15/14/13` (+ `label12ExtraBold`) |
| Efek tekan | Tombol bergeser ke arah bayangan; tanpa bayangan mengecil 96% |
| Nonaktif / loading | Pudar tanpa bayangan; indikator di dalam tombol |
| Haptic | Getaran ringan saat ditekan (HP) |
| Fitur belum ada | Tombolnya **nonaktif**, bukan tombol palsu |
| Rute dev | `/gallery` dan `/dev/firebase-check` hanya di mode debug |
| Jalur kerja | Jalur A: Phase 1 selesai rapi dulu, baru mockup Phase 2 |

## Yang masih terbuka (utang teknis)

1. **Batas Figma MCP (paket Starter) habis** pada 22 Nov. Phase 2 butuh banyak
   membaca Figma: tunggu kuota pulih atau upgrade.
2. **Berang** hanya 210 px di Figma (diperbesar ke 480). Ganti bila ada ekspor asli.
3. **Hero** baru setajam sekitar 2x; 3x penuh butuh sumber sekitar 1400 px.
4. **Warna galat** sementara (`#BA1A1A`); Figma belum punya.
5. **Belum dites di Android** (belum ada kabel USB): area aman bawah, tombol
   kembali, haptic.
6. **Ikon peran** Recycler dan Gardener belum ditetapkan (Figma hanya Commuter).
7. **Sebelum rilis:** hapus `assets/dev/figma/` dari `pubspec.yaml`.
8. URL web memakai tanda pagar (`#/beranda`); `push` tidak mengubah URL
   (perilaku bawaan `go_router`). Bisa diatur ulang menjelang rilis.
9. CanvasKit (mesin gambar Flutter web) dimuat dari `www.gstatic.com`; bisa
   di-host sendiri saat rilis bila app harus jalan tanpa layanan Google.

## Cara menjalankan

Dari folder `app/`:

| Tujuan | Perintah |
|---|---|
| App Klima (Chrome) | `flutter run -d chrome` |
| Pratinjau token | `flutter run -d chrome -t lib/dev/token_preview.dart` |
| Galeri komponen | jalankan app, lalu Profil -> "Galeri komponen (dev)" atau alamat `#/gallery` |
| Cek Firebase | Profil -> "Cek Firebase (dev)" atau alamat `#/dev/firebase-check` |
| Semua tes | `flutter test` |
| Pemeriksaan kode | `flutter analyze` |

## Mini-pelajaran Phase 1

1. **Token, tema, komponen: tiga lapis.** Token = nilai mentah dari Figma
   (`#043C20`, 24/900). Tema = kamus yang memberi tahu widget Flutter token mana
   untuk peran apa. Komponen = widget siap pakai yang hanya memakai token. Kalau
   warna berubah di Figma, cukup ubah satu token.
2. **Satu dasar bersama mencegah perbedaan kecil.** Semua tombol memakai
   `KlimaPressable`, jadi efek tekan, nonaktif, loading, fokus keyboard, dan area
   sentuh 44 px pasti sama di semua tombol.
3. **Tes menangkap bug yang tidak terlihat mata.** Contoh nyata Phase 1: tombol
   aksi header tidak rapat kanan (meleset 25 px), fokus keyboard tidak kembali
   setelah dial ditutup, label dial bergaris bawah kuning di luar Scaffold, tag
   placeholder melebar selebar layar. Semuanya ketahuan lewat tes atau
   pemeriksaan di browser, lalu diberi tes supaya tidak terulang.
4. **Bundel aset sendiri.** Font dan ikon yang dibundel tidak bergantung pada
   internet atau paket pihak ketiga yang bisa rusak (seperti `phosphor_flutter`).
   Build rilis tetap kecil karena ikon dipangkas otomatis.
5. **Aksesibilitas sejak awal lebih murah daripada belakangan.** Label pembaca
   layar, tanda "terpilih", urutan fokus, cincin fokus yang terlihat di latar
   terang dan gelap, dan opsi kurangi gerakan dipasang saat komponen dibuat.
6. **Jujur soal yang belum terbukti.** Setiap langkah mencatat apa yang sudah
   terverifikasi (tes, browser) dan apa yang belum (HP, resolusi gambar), supaya
   tim tahu risikonya.

## Berikutnya: Phase 2

Mockup yang bisa dioperasikan: semua 13 layar dibangun sesuai Figma dengan data
palsu di memori (tanpa login, tanpa membaca/menyimpan ke Firebase). Router,
komponen, dan placeholder Phase 1 tinggal diisi. Prasyarat: akses Figma MCP
pulih (lihat utang nomor 1).
