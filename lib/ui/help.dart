import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../state/providers.dart';

/// One explained feature inside a help sheet.
typedef HelpItem = ({IconData icon, String title, String body});

/// Help content for one screen.
typedef HelpTopic = ({String title, String intro, List<HelpItem> items});

/// All in-app help texts, one topic per screen.
abstract final class Help {
  static const HelpTopic home = (
    title: 'Cara pakai Beranda',
    intro:
        'Aplikasi ini memakai sistem "amplop": gaji dibagi ke pos-pos anggaran saat Gajian, '
        'lalu setiap pengeluaran dicatat dan memotong sisa pos tersebut.',
    items: [
      (
        icon: Icons.payments_outlined,
        title: 'Gajian',
        body:
            'Tekan saat gaji masuk. Kamu dipandu menutup siklus lama (rekap, minus, sisa dana), '
            'mengisi gaji, lalu membagi gaji ke pos. Siklus hanya berganti lewat tombol ini.',
      ),
      (
        icon: Icons.add,
        title: 'Catat',
        body:
            'Tombol bulat di kanan bawah untuk mencatat pengeluaran. '
            'Pos yang terakhir dipakai otomatis terpilih.',
      ),
      (
        icon: Icons.touch_app_outlined,
        title: 'Ketuk / tahan pos',
        body:
            'Ketuk pos untuk melihat detail & riwayatnya. '
            'Tahan lama (long press) pos untuk langsung mencatat pengeluaran di pos itu.',
      ),
      (
        icon: Icons.check_box_outlined,
        title: 'Pos centang',
        body:
            'Pos tagihan sekali bayar (Wifi, BPJS, tabungan). Centang kotaknya kalau sudah dibayar/dipindah. '
            'Nominalnya bisa diubah saat mencentang.',
      ),
      (
        icon: Icons.speed,
        title: 'Rata-rata & "cukup ±N hari"',
        body:
            'Rata-rata = total terpakai ÷ hari sejak gajian. '
            '"Cukup ±N hari" = sisa ÷ rata-rata itu. Hanya perkiraan dari kebiasaanmu sejauh ini.',
      ),
      (
        icon: Icons.swap_horiz,
        title: 'Talangi',
        body:
            'Pindahkan sisa dana dari satu pos ke pos lain, misalnya pos Makan minus ditalangi dari pos Bensin. '
            'Pos yang minus tampil merah dan punya tombol Talangi sendiri.',
      ),
      (
        icon: Icons.add_card,
        title: 'Dana masuk',
        body:
            'Uang tambahan di tengah bulan (bonus, THR, dikasih ortu) yang mau dipakai bulan ini. '
            'Bisa dibagi ke beberapa pos sekaligus.',
      ),
      (
        icon: Icons.account_balance_outlined,
        title: 'Kirim ke bank',
        body:
            'Keluarkan sisa dana pos ke tabungan/e-wallet di luar anggaran (Bank Jago, DANA, …). '
            'Daftar tujuannya diatur di Pengaturan › Tujuan transfer.',
      ),
      (
        icon: Icons.savings_outlined,
        title: 'Dana mengendap',
        body:
            'Sisa dana dari siklus lalu yang belum dimasukkan ke pos mana pun. '
            'Bisa dimasukkan ke pos atau dikirim ke bank kapan saja.',
      ),
    ],
  );

  static const HelpTopic expense = (
    title: 'Catat pengeluaran',
    intro: 'Isi pos, nominal, dan catatan. Tanggal otomatis hari ini, bisa diganti.',
    items: [
      (
        icon: Icons.lightbulb_outline,
        title: 'Saran catatan',
        body:
            'Saat mengetik catatan, muncul saran dari riwayatmu. '
            'Memilih saran sekaligus memilih pos yang biasa dipakai untuk catatan itu.',
      ),
      (
        icon: Icons.bolt,
        title: 'Nominal cepat',
        body: 'Chip nominal di bawah kolom nominal berasal dari nominal yang sering kamu pakai di pos itu. Tinggal ketuk.',
      ),
      (
        icon: Icons.playlist_add,
        title: 'Simpan & tambah lagi',
        body: 'Untuk mencatat beberapa pengeluaran berturut-turut tanpa menutup form.',
      ),
      (
        icon: Icons.undo,
        title: 'Salah catat?',
        body:
            'Tekan "Urungkan" di notifikasi bawah setelah menyimpan, '
            'atau ubah/hapus dari tab Riwayat atau halaman detail pos.',
      ),
      (
        icon: Icons.warning_amber,
        title: 'Boleh sampai minus',
        body: 'Kalau pos jadi minus, kartunya berubah merah. Tutup dengan Talangi dari pos lain yang masih ada sisa.',
      ),
    ],
  );

  static const HelpTopic envelopeDetail = (
    title: 'Detail pos',
    intro: 'Rincian sisa dana satu pos di siklus berjalan, beserta riwayatnya.',
    items: [
      (
        icon: Icons.calculate_outlined,
        title: 'Cara hitung sisa',
        body:
            'Sisa = Alokasi awal + Dana masuk − Dana keluar − Terpakai. '
            '"Anggaran setelah pindahan" adalah alokasi setelah ditambah/dikurangi talangan.',
      ),
      (icon: Icons.call_received, title: 'Talangi pos ini', body: 'Ambil dana dari pos lain untuk menambah pos ini.'),
      (icon: Icons.call_made, title: 'Pindahkan sisa', body: 'Pindahkan sisa dana pos ini ke pos lain.'),
      (
        icon: Icons.tune,
        title: 'Sesuaikan saldo',
        body:
            'Kalau angka di aplikasi beda dengan uang sebenarnya (lupa catat), isi sisa aktualnya. '
            'Aplikasi membuat transaksi selisih otomatis.',
      ),
      (
        icon: Icons.account_balance_outlined,
        title: 'Kirim ke bank',
        body: 'Keluarkan sisa pos ini ke tabungan/e-wallet di luar anggaran.',
      ),
      (
        icon: Icons.edit_outlined,
        title: 'Ubah transaksi',
        body: 'Ketuk transaksi di daftar riwayat untuk mengubah nominal, memindah pos, atau menghapusnya.',
      ),
    ],
  );

  static const HelpTopic history = (
    title: 'Riwayat',
    intro: 'Semua catatan per siklus. Pilih siklus dan pos untuk menyaring.',
    items: [
      (icon: Icons.search, title: 'Cari', body: 'Ketik kata dari catatan, misalnya "ngopi", untuk mencari transaksi.'),
      (
        icon: Icons.edit_outlined,
        title: 'Ubah / hapus pengeluaran',
        body: 'Ketuk transaksi di tab Pengeluaran. Siklus yang sudah ditutup terkunci dan tidak bisa diubah.',
      ),
      (
        icon: Icons.swap_horiz,
        title: 'Pindahan dana',
        body:
            'Tab kedua berisi talangan, dana masuk, dan kiriman ke bank. '
            'Tahan lama (long press) satu baris untuk menghapusnya (hanya di siklus berjalan, '
            'kecuali yang dibuat saat Gajian).',
      ),
      (
        icon: Icons.check_box_outlined,
        title: 'Pos centang',
        body: 'Tanda "sudah dibayar" diubah dari Beranda, bukan dari sini.',
      ),
    ],
  );

  static const HelpTopic reports = (
    title: 'Laporan',
    intro: 'Rekap dan grafik pengeluaranmu per siklus.',
    items: [
      (
        icon: Icons.bar_chart,
        title: 'Rekap per pos',
        body: 'Pilih siklus untuk melihat alokasi, terpakai, dan sisa setiap pos di siklus itu.',
      ),
      (
        icon: Icons.trending_up,
        title: 'Tren pengeluaran harian',
        body: 'Grafik rata-rata pengeluaran per hari di tiap siklus, untuk membandingkan bulan ini dengan bulan lalu.',
      ),
      (
        icon: Icons.remove_circle_outline,
        title: 'Potongan gaji per tahun',
        body: 'Total potongan (mis. denda telat) yang tercatat saat Gajian, dijumlah per tahun.',
      ),
      (
        icon: Icons.file_download_outlined,
        title: 'Export CSV',
        body: 'Ikon unduh di kanan atas: simpan transaksi siklus ini atau semua siklus sebagai CSV (bisa dibuka di Excel/Sheets).',
      ),
    ],
  );

  static const HelpTopic settings = (
    title: 'Pengaturan',
    intro: 'Atur struktur anggaran, pengingat, keamanan, dan data.',
    items: [
      (
        icon: Icons.category_outlined,
        title: 'Kelompok & pos',
        body: 'Daftar "amplop" anggaranmu. Tambah pos baru atau arsipkan pos yang tidak dipakai lagi.',
      ),
      (
        icon: Icons.edit_note,
        title: 'Rencana alokasi',
        body:
            'Berapa yang ingin kamu masukkan ke tiap pos setiap gajian. '
            'Mengubahnya tidak mengubah bulan ini — dipakai di Gajian berikutnya.',
      ),
      (
        icon: Icons.account_balance_outlined,
        title: 'Tujuan transfer',
        body: 'Rekening/e-wallet tujuan saat memakai "Kirim ke bank".',
      ),
      (
        icon: Icons.notifications_outlined,
        title: 'Pengingat',
        body: 'Notifikasi harian di jam pilihanmu, hanya muncul kalau hari itu belum ada catatan.',
      ),
      (
        icon: Icons.backup_outlined,
        title: 'Backup',
        body: 'Data hanya ada di HP ini. Backup rutin (minimal tiap gajian) dan simpan filenya di Drive/WA.',
      ),
    ],
  );

  static const HelpTopic envelopes = (
    title: 'Kelompok & pos',
    intro:
        'Pos = satu "amplop" anggaran (mis. Makan, Bensin, Wifi). '
        'Kelompok = wadah beberapa pos (mis. Kebutuhan Hidup).',
    items: [
      (
        icon: Icons.receipt_long_outlined,
        title: 'Mode Transaksi',
        body: 'Untuk pos yang dipakai sedikit-sedikit (Makan, Bensin). Setiap pengeluaran dicatat dan memotong sisa.',
      ),
      (
        icon: Icons.check_box_outlined,
        title: 'Mode Centang',
        body: 'Untuk tagihan sekali bayar (Wifi, BPJS, Dana Darurat). Cukup dicentang saat sudah dibayar.',
      ),
      (
        icon: Icons.more_vert,
        title: 'Atur kelompok',
        body: 'Ikon titik tiga di samping nama kelompok: ganti nama, naikkan/turunkan urutan, atau arsipkan.',
      ),
      (
        icon: Icons.inventory_2_outlined,
        title: 'Arsip',
        body:
            'Pos/kelompok yang diarsipkan disembunyikan tapi riwayatnya tetap ada. '
            'Ikon kotak di kanan atas untuk menampilkan arsip dan mengaktifkannya lagi.',
      ),
    ],
  );

  static const HelpTopic plan = (
    title: 'Rencana alokasi',
    intro:
        'Isi berapa rupiah untuk setiap pos tiap kali gajian. '
        'Usahakan semua gaji terbagi habis ke pos (zero-based), termasuk tabungan.',
    items: [
      (
        icon: Icons.event_repeat,
        title: 'Berlaku gajian berikutnya',
        body:
            'Alokasi bulan berjalan tidak berubah. Kalau perlu dana tambahan sekarang, '
            'pakai Talangi atau Dana masuk dari Beranda.',
      ),
      (
        icon: Icons.block,
        title: 'Tidak boleh lebih dari gaji',
        body: 'Rencana tidak bisa disimpan jika total alokasi melebihi gaji pokok.',
      ),
    ],
  );

  static const HelpTopic destinations = (
    title: 'Tujuan transfer',
    intro: 'Daftar tempat menyimpan uang di luar anggaran bulanan.',
    items: [
      (
        icon: Icons.account_balance_outlined,
        title: 'Dipakai di mana?',
        body: 'Saat "Kirim ke bank" dan saat membagi sisa dana di langkah Gajian.',
      ),
      (icon: Icons.edit_outlined, title: 'Ubah', body: 'Ketuk tujuan untuk ganti nama atau arsipkan.'),
    ],
  );

  static const HelpTopic backup = (
    title: 'Backup & pulihkan',
    intro: 'Semua data tersimpan hanya di HP ini. Kalau HP hilang/rusak tanpa backup, data ikut hilang.',
    items: [
      (
        icon: Icons.upload_file,
        title: 'Backup',
        body: 'Membuat file .json lalu membuka menu bagikan. Simpan ke Google Drive atau kirim ke WA sendiri.',
      ),
      (
        icon: Icons.restore,
        title: 'Pulihkan',
        body: 'Pilih file backup .json. Data di HP ini akan diganti seluruhnya dengan isi file tersebut.',
      ),
    ],
  );

  static const HelpTopic retention = (
    title: 'Data lebih dari 1 tahun',
    intro:
        'Siklus yang berumur lebih dari 1 tahun bisa dihapus supaya aplikasi tetap ringan. '
        'Aplikasi tidak pernah menghapus diam-diam.',
    items: [
      (
        icon: Icons.backup_outlined,
        title: 'Backup dulu',
        body: 'Simpan file backup sebelum menghapus, supaya data lama masih bisa dipulihkan.',
      ),
    ],
  );

  /// Help per payday wizard step, in step order.
  static const List<HelpTopic> paydaySteps = [
    (
      title: 'Gajian · Rekap',
      intro: 'Ringkasan siklus yang akan ditutup: alokasi, terpakai, dan sisa/minus tiap pos.',
      items: [
        (
          icon: Icons.visibility_outlined,
          title: 'Cuma dilihat',
          body: 'Belum ada yang berubah. Cek apakah ada pengeluaran yang lupa dicatat sebelum lanjut.',
        ),
      ],
    ),
    (
      title: 'Gajian · Pos minus',
      intro: 'Pos yang terpakai melebihi anggaran harus ditutup dari gaji baru.',
      items: [
        (
          icon: Icons.account_balance_wallet_outlined,
          title: 'Potong dari gaji baru',
          body: 'Minus dibayar dulu dari gaji baru sebelum dibagi ke pos. Semua pos tetap dapat alokasi penuh.',
        ),
        (
          icon: Icons.content_cut,
          title: 'Potong pos ini bulan depan',
          body: 'Alokasi pos itu di siklus baru dikurangi sebesar minusnya. Pos lain tidak terpengaruh.',
        ),
        (
          icon: Icons.savings_outlined,
          title: 'Tutup dari sisa',
          body: 'Minus ditutup memakai sisa dana pos lain di siklus yang sedang ditutup.',
        ),
      ],
    ),
    (
      title: 'Gajian · Sisa dana',
      intro: 'Pos yang masih ada sisanya: tentukan mau dikemanakan.',
      items: [
        (
          icon: Icons.move_down,
          title: 'Ke pos siklus baru',
          body: 'Sisa ditambahkan ke pos di siklus baru (mis. sisa Makan jadi tambahan Makan bulan depan).',
        ),
        (
          icon: Icons.account_balance_outlined,
          title: 'Transfer ke tujuan',
          body: 'Sisa dikirim ke tabungan/e-wallet di luar anggaran.',
        ),
        (
          icon: Icons.savings_outlined,
          title: 'Mengendap',
          body: 'Yang tidak dibagi akan menjadi "Dana mengendap" di Beranda, bisa diatur belakangan.',
        ),
      ],
    ),
    (
      title: 'Gajian · Gaji',
      intro: 'Gaji diterima = gaji pokok − potongan + tambahan.',
      items: [
        (
          icon: Icons.remove_circle_outline,
          title: 'Potongan',
          body: 'Misalnya denda telat. Boleh lebih dari satu; nama potongan diingat untuk bulan berikutnya.',
        ),
        (icon: Icons.add_circle_outline, title: 'Tambahan', body: 'Misalnya bonus atau lembur.'),
      ],
    ),
    (
      title: 'Gajian · Alokasi baru',
      intro: 'Bagi dana yang tersedia ke setiap pos. Isian awal diambil dari Rencana alokasi.',
      items: [
        (
          icon: Icons.pie_chart_outline,
          title: 'Belum dialokasikan',
          body: 'Menunjukkan dana yang belum dibagi. Sisa yang tidak dibagi akan mengendap.',
        ),
        (
          icon: Icons.block,
          title: 'Tidak bisa lanjut?',
          body: 'Total alokasi melebihi dana tersedia. Kurangi nominal beberapa pos.',
        ),
      ],
    ),
    (
      title: 'Gajian · Konfirmasi',
      intro: 'Cek ringkasan, centang "Saya sudah cek semuanya", lalu tekan tombol di bawah.',
      items: [
        (
          icon: Icons.lock_outline,
          title: 'Siklus lama dikunci',
          body: 'Setelah konfirmasi, siklus lama jadi baca-saja dan siklus baru dimulai.',
        ),
        (
          icon: Icons.undo,
          title: 'Masih bisa dibatalkan',
          body: 'Selama belum ada catatan di siklus baru, gajian bisa dibatalkan dari banner di Beranda.',
        ),
      ],
    ),
  ];
}

/// Opens a bottom sheet explaining [topic].
Future<void> showHelp(BuildContext context, HelpTopic topic) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (c) {
    final theme = Theme.of(c);
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (c, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          Row(
            children: [
              Icon(Icons.help_outline, color: theme.colorScheme.primary),
              const SizedBox(width: 12),
              Expanded(child: Text(topic.title, style: theme.textTheme.titleLarge)),
            ],
          ),
          const SizedBox(height: 8),
          Text(topic.intro, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 8),
          for (final item in topic.items)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: theme.colorScheme.secondaryContainer,
                foregroundColor: theme.colorScheme.onSecondaryContainer,
                child: Icon(item.icon, size: 20),
              ),
              title: Text(item.title, style: theme.textTheme.titleSmall),
              subtitle: Text(item.body),
            ),
          const SizedBox(height: 8),
          FilledButton.tonal(onPressed: () => Navigator.pop(c), child: const Text('Mengerti')),
        ],
      ),
    );
  },
);

/// App bar "?" button that opens the help sheet for [topic].
class HelpButton extends StatelessWidget {
  const HelpButton(this.topic, {super.key});
  final HelpTopic topic;

  @override
  Widget build(BuildContext context) =>
      IconButton(tooltip: 'Bantuan', icon: const Icon(Icons.help_outline), onPressed: () => showHelp(context, topic));
}

/// Small inline "what is this?" icon for use next to labels.
class InfoIcon extends StatelessWidget {
  const InfoIcon(this.title, this.message, {super.key});
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Apa ini?',
    iconSize: 18,
    padding: const EdgeInsets.symmetric(horizontal: 6),
    constraints: const BoxConstraints(minWidth: 30, minHeight: 20),
    style: const ButtonStyle(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
    icon: Icon(Icons.info_outline, color: Theme.of(context).colorScheme.outline),
    onPressed: () => showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('Oke'))],
      ),
    ),
  );
}

/// A tip card shown until the user dismisses it; dismissal is remembered.
class TipCard extends ConsumerWidget {
  const TipCard({super.key, required this.id, required this.text, this.topic});

  /// Unique id used to remember dismissal.
  final String id;
  final String text;

  /// Optional help topic opened by the "Selengkapnya" button.
  final HelpTopic? topic;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final key = 'tip_dismissed_$id';
    final dismissed = ref.watch(settingProvider(key));
    if (!dismissed.hasValue || dismissed.value == 'true') return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      color: theme.colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 4, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.lightbulb_outline, color: theme.colorScheme.onSecondaryContainer),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(text, style: TextStyle(color: theme.colorScheme.onSecondaryContainer)),
                ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (topic != null)
                  TextButton(onPressed: () => showHelp(context, topic!), child: const Text('Selengkapnya')),
                TextButton(
                  onPressed: () => ref.read(repositoryProvider).setSetting(key, 'true'),
                  child: const Text('Tutup'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
