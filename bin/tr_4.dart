
import 'dart:async';

// ==================================================
// 1. ABSTRACT CLASS KENDARAAN
// ==================================================

abstract class Kendaraan {
  final String plat;
  final DateTime waktuMasuk;

  Kendaraan(this.plat, this.waktuMasuk);

  String get jenis;
  int get tarifPerJam;

  // Menghitung biaya parkir per jam
  // Pembulatan ke atas, minimal 1 jam
  int biaya(DateTime waktuKeluar) {
    final durasi = waktuKeluar.difference(waktuMasuk).inMinutes;

    final jam = durasi <= 0 ? 1 : (durasi / 60).ceil();

    return jam * tarifPerJam;
  }
}

// ==================================================
// 2. MIXIN BERLANGGANAN
// ==================================================

mixin Berlangganan {
  int diskon50(int biayaNormal) {
    return (biayaNormal * 0.5).round();
  }
}

// ==================================================
// 3. SUBCLASS KENDARAAN
// ==================================================

class Motor extends Kendaraan {
  Motor(super.plat, super.waktuMasuk);

  @override
  String get jenis => 'Motor';

  @override
  int get tarifPerJam => 3000;
}

class Mobil extends Kendaraan {
  Mobil(super.plat, super.waktuMasuk);

  @override
  String get jenis => 'Mobil';

  @override
  int get tarifPerJam => 5000;
}

class Truk extends Kendaraan {
  Truk(super.plat, super.waktuMasuk);

  @override
  String get jenis => 'Truk';

  @override
  int get tarifPerJam => 10000;
}

// Mobil member mendapatkan diskon 50%
class MobilMember extends Kendaraan with Berlangganan {
  MobilMember(super.plat, super.waktuMasuk);

  @override
  String get jenis => 'Mobil (member)';

  @override
  int get tarifPerJam => 5000;

  @override
  int biaya(DateTime waktuKeluar) {
    final biayaNormal = super.biaya(waktuKeluar);
    return diskon50(biayaNormal);
  }
}

// ==================================================
// 4. EXCEPTION KUSTOM
// ==================================================

class ParkirPenuh implements Exception {
  final int kapasitas;

  ParkirPenuh(this.kapasitas);

  @override
  String toString() {
    return 'Parkiran penuh (kapasitas $kapasitas)';
  }
}

// ==================================================
// 5. CLASS PARKIRAN
// ==================================================

class Parkiran {
  final int kapasitas;

  // Enkapsulasi data kendaraan
  final List<Kendaraan> _kendaraanAktif = [];

  // Enkapsulasi pendapatan
  int _pendapatan = 0;

  // Stream untuk mencatat aktivitas parkir
  final StreamController<String> _log =
      StreamController<String>.broadcast();

  Parkiran(this.kapasitas);

  // Getter aktivitas
  Stream<String> get log => _log.stream;

  // Getter sisa kapasitas
  int get sisa => kapasitas - _kendaraanAktif.length;

  // Getter pendapatan
  int get pendapatan => _pendapatan;

  // Method kendaraan masuk
  Future<void> masuk(Kendaraan kendaraan) async {
    // Simulasi palang otomatis
    await Future.delayed(
      const Duration(milliseconds: 500),
    );

    if (_kendaraanAktif.length >= kapasitas) {
      throw ParkirPenuh(kapasitas);
    }

    _kendaraanAktif.add(kendaraan);

    _log.add(
      'MASUK ${kendaraan.jenis} ${kendaraan.plat} (sisa $sisa)',
    );
  }

  // Method kendaraan keluar
  Future<int> keluar(
    String plat, {
    required DateTime waktuKeluar,
  }) async {
    // Simulasi palang otomatis
    await Future.delayed(
      const Duration(milliseconds: 500),
    );

    final index = _kendaraanAktif.indexWhere(
      (k) => k.plat == plat,
    );

    if (index == -1) {
      throw StateError('Kendaraan $plat tidak ditemukan');
    }

    final kendaraan = _kendaraanAktif.removeAt(index);

    final totalBiaya = kendaraan.biaya(waktuKeluar);

    _pendapatan += totalBiaya;

    _log.add(
      'KELUAR ${kendaraan.jenis} ${kendaraan.plat} bayar Rp$totalBiaya',
    );

    return totalBiaya;
  }

  // Menutup StreamController
  Future<void> tutup() async {
    await _log.close();
  }
}

// ==================================================
// 6. PROGRAM UTAMA
// ==================================================

Future<void> main() async {
  print('======================================');
  print('       SISTEM PARKIR KAMPUS FMIPA');
  print('======================================');

  // Kapasitas parkiran sebanyak 3 kendaraan
  final parkiran = Parkiran(3);

  // Listener untuk menampilkan log aktivitas
  parkiran.log.listen((pesan) {
    print(pesan);
  });

  // Polimorfisme: satu List berisi berbagai jenis kendaraan
  final List<Kendaraan> kendaraan = [
    Motor('BK 1234 AB', DateTime(2026, 12, 7, 8)),
    Mobil('BK 88 UN', DateTime(2026, 12, 7, 8)),
    MobilMember('BK 7 MIPA', DateTime(2026, 12, 7, 8)),
  ];

  // Proses kendaraan masuk
  for (final k in kendaraan) {
    try {
      await parkiran.masuk(k);
    } on ParkirPenuh catch (e) {
      print('Ditolak: $e');
    }
  }

  // Percobaan masuk saat parkiran penuh
  try {
    await parkiran.masuk(
      Truk('BK 9999 XX', DateTime(2026, 12, 7, 8)),
    );
  } on ParkirPenuh catch (e) {
    print('Ditolak: $e');
  }

  // Proses kendaraan keluar
  await parkiran.keluar(
    'BK 1234 AB',
    waktuKeluar: DateTime(2026, 12, 7, 10),
  );

  await parkiran.keluar(
    'BK 88 UN',
    waktuKeluar: DateTime(2026, 12, 7, 11),
  );

  await parkiran.keluar(
    'BK 7 MIPA',
    waktuKeluar: DateTime(2026, 12, 7, 11),
  );

  // Menampilkan total pendapatan
  print('--------------------------------------');
  print('Pendapatan: Rp${parkiran.pendapatan}');
  print('Sisa kapasitas: ${parkiran.sisa}');
  print('======================================');

  // Menutup Stream
  await parkiran.tutup();
}
