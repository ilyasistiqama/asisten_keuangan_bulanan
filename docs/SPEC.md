# Asisten Keuangan Bulanan — Spesifikasi

Aplikasi Android (Flutter versi terbaru) untuk satu pengguna. Pengganti chat Gemini "Asisten Keuangan Bulanan".
Data disimpan lokal (SQLite via drift). Semua nominal disimpan sebagai `int` rupiah.
Sisa dana tidak pernah disimpan — selalu dihitung dari alokasi, transaksi, transfer, dan dana masuk.

## 1. Kelompok & Pos (dinamis)
- Kelompok: tambah / ganti nama / urutkan / arsipkan. Awal: Kebutuhan Hidup, Pengeluaran Tetap, Tabungan & Investasi.
- Pos: tambah / ganti nama / pindah kelompok / arsipkan (riwayat tetap ada).
- Mode pos:
  - **Transaksi** (dipotong per pengeluaran) — mis. Bensin, Makan.
  - **Centang** (sekali bayar: "sudah dibayar/dipindah", nominal bisa diubah) — mis. Wifi, BPJS, Dana Darurat.

## 2. Tujuan Transfer (dinamis)
Daftar tujuan luar (Bank Jago, DANA, ShopeePay, …): tambah / ganti nama / arsipkan. Dipakai untuk memindahkan sisa dana keluar.

## 3. Catat Pengeluaran (form)
Field: pos, tanggal (default hari ini), nominal, catatan.
- Saran catatan dari riwayat; memilih saran sekaligus mengisi pos terakhir yang dipakai untuk catatan itu.
- Pos terakhir dipakai otomatis terpilih.
- Nominal cepat per pos (dari nominal yang sering dipakai).
- Tombol "Simpan & tambah lagi".
- Boleh minus: kartu pos merah + saran "talangi dari pos X yang masih ada sisa".

## 4. Aksi selama siklus berjalan
- Talangi / pindah dana antar pos.
- + Dana masuk (uang kaget) → dibagi ke satu atau lebih pos.
- Sesuaikan saldo pos (isi sisa aktual → transaksi selisih otomatis).
- Edit / hapus / pindah pos transaksi; undo transaksi terakhir.
- **Alokasi siklus berjalan tidak bisa diubah langsung.** Mengubah alokasi di tengah siklus = mengubah **rencana alokasi** yang dipakai di gajian berikutnya.

## 5. Rencana Alokasi
- Daftar nominal per pos (zero-based).
- Info gaji ditampilkan; tidak bisa disimpan jika total alokasi > gaji.

## 6. Gajian (wizard bertahap, siklus tertutup hanya saat Gajian dikonfirmasi)
Tombol Gajian membuka popup informasi dulu; tidak ada perubahan data sampai konfirmasi akhir.
1. **Rekap siklus lama**: alokasi, terpakai, sisa/minus per pos.
2. **Minus**: per pos minus, pilih: potong dari total gaji baru, atau potong dari alokasi pos yang sama di siklus baru.
3. **Sisa**: dibagi bebas (nominal diisi): ke pos siklus baru, transfer ke tujuan (dinamis), sisanya mengendap (tercatat di rekap).
4. **Gaji**: gaji pokok (tersimpan) + daftar potongan (mis. "Denda telat", bisa >1, jenis diingat) + daftar tambahan (bonus/lembur) → gaji diterima.
5. **Alokasi baru**: terisi dari rencana alokasi; indikator "belum dialokasikan"; tidak bisa lanjut jika alokasi > dana tersedia.
6. **Konfirmasi akhir** → siklus lama dikunci (read-only), siklus baru dibuka.
- **Batalkan gajian** tersedia selama siklus baru belum ada transaksi → siklus lama terbuka kembali seperti semula.

## 7. Laju Pengeluaran (pengganti "jatah per hari")
Siklus hanya berakhir saat Gajian diklik, jadi tidak ada tanggal akhir yang bisa diperkirakan.
- Per pos & total: rata-rata pengeluaran per hari sejak gajian = terpakai ÷ hari berjalan.
- "Sisa cukup untuk ±N hari lagi" = sisa ÷ rata-rata per hari.
- Hanya untuk pos mode Transaksi.

## 8. Laporan
Rekap per siklus, grafik per pos & tren antar siklus, cari & filter transaksi, export CSV, total potongan/denda.

## 9. Pengaman, Notifikasi, Backup, Retensi
- Kunci sidik jari / PIN.
- Notifikasi harian di jam yang diatur di aplikasi — **hanya jika hari itu belum ada catatan**.
- Pengingat backup tiap gajian.
- Backup: export/import file `.json` manual (share ke Drive/WA).
- Retensi: siklus (beserta seluruh isinya) yang berumur > 1 tahun dihapus **hanya setelah pengguna setuju**: aplikasi memberi tahu → tombol Backup → tombol Hapus. Tidak pernah menghapus diam-diam.

## 10. Data Awal
- **Install pertama**: tiga kelompok (Kebutuhan Hidup, Pengeluaran Tetap, Tabungan & Investasi) dengan pos umum
  (Makan & Minum, Bensin, Belanja Bulanan, Listrik, Internet Rumah, BPJS Kesehatan, Dana Darurat, …), semua nominal 0,
  tanpa siklus berjalan — pengguna mulai dari tombol Gajian.
- **Data demo** (`seedDemo`, fiktif, hanya untuk test/screenshot): siklus berjalan dengan beberapa transaksi; test
  memastikan replay transaksi menghasilkan angka yang sama persis.
